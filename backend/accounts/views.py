
import hashlib
import secrets
from datetime import timedelta

from django.utils import timezone
from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework_simplejwt.tokens import RefreshToken

from .models import OTPCode, User
from .sms import send_sms


def hash_code(code):
    return hashlib.sha256(code.encode()).hexdigest()


@api_view(["POST"])
def request_otp(request):
    mobile = request.data.get("mobile", "").strip()

    if not (mobile.isdigit() and len(mobile) == 11):
        return Response(
            {"error": "Invalid mobile number"},
            status=400,
        )

    code = f"{secrets.randbelow(1000000):06d}"

    otp = OTPCode.objects.create(
        mobile=mobile,
        code_hash=hash_code(code),
        expires_at=timezone.now() + timedelta(minutes=5),
    )

    try:
        send_sms(
            mobile,
            f"Your ReliefBridge OTP is {code}. It expires in 5 minutes."
        )
    except Exception:
        otp.delete()
        return Response(
            {"error": "Unable to send OTP right now. Please try again."},
            status=502,
        )

    return Response({"message": "OTP sent"})


@api_view(["POST"])
def verify_otp(request):
    mobile = request.data.get("mobile", "").strip()
    code = request.data.get("otp", "").strip()

    otp = (
        OTPCode.objects.filter(mobile=mobile, is_used=False)
        .order_by("-created_at")
        .first()
    )

    if not otp or otp.expires_at < timezone.now():
        return Response(
            {"error": "OTP expired or not found"},
            status=400,
        )

    if otp.attempts >= 3:
        return Response(
            {"error": "Too many attempts. Request a new OTP"},
            status=400,
        )

    if otp.code_hash != hash_code(code):
        otp.attempts += 1
        otp.save()
        return Response(
            {"error": "Incorrect OTP"},
            status=400,
        )

    otp.is_used = True
    otp.save()

    if User.objects.filter(mobile=mobile, ngo__status="PENDING").exists():
        return Response(
            {"error": "NGO is awaiting admin approval"},
            status=403,
        )

    user, created = User.objects.get_or_create(
        mobile=mobile,
        defaults={"username": mobile},
    )

    refresh = RefreshToken.for_user(user)
    refresh["role"] = user.role

    return Response(
        {
            "access": str(refresh.access_token),
            "role": user.role,
            "new_account": created,
        }
    )
from rest_framework.decorators import permission_classes
from rest_framework.permissions import IsAuthenticated


@api_view(["GET"])
@permission_classes([IsAuthenticated])
def me(request):
    u = request.user
    return Response({"id": u.id, "mobile": u.mobile, "role": u.role})
