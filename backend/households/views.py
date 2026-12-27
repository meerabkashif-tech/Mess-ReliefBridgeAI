import hashlib
import hmac
import os

from cryptography.fernet import Fernet
from django.db import transaction
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response

from events.models import DisasterEvent

from .models import ConsentRecord, Household, HouseholdMember

# Consent text shown to the household in Urdu (required by BR-02).
CONSENT_TEXT_UR = (
    "آپ کی معلومات صرف سیلاب سے متاثرہ خاندانوں تک امداد پہنچانے کے لیے "
    "لی جا رہی ہیں۔ کیا آپ اجازت دیتے ہیں؟"
)


@api_view(["GET"])
@permission_classes([IsAuthenticated])
def consent_text(request):
    return Response({"text": CONSENT_TEXT_UR, "language": "ur"})


@api_view(["POST"])
@permission_classes([IsAuthenticated])
def register_household(request):
    d = request.data

    # R1: only a field officer can register households
    if request.user.role != "FIELD":
        return Response({"error": "Access denied"}, status=403)

    # R2: there must be an active flood event for this union council
    event = DisasterEvent.objects.filter(
        status="ACTIVE", areas__union_council_id=d.get("union_council")
    ).first()
    if not event:
        return Response({"error": "No active flood event for this area"}, status=400)

    # R3: the household must have given consent
    if d.get("consent_given") is not True:
        return Response({"error": "Consent required"}, status=400)

    if not d.get("head_name"):
        return Response({"error": "Head name required"}, status=400)

    # R4: CNIC must be exactly 13 digits
    cnic = str(d.get("cnic", "")).replace("-", "").strip()
    if not (cnic.isdigit() and len(cnic) == 13):
        return Response({"error": "CNIC must be 13 digits"}, status=400)

    # R5: the CNIC must not already be registered in this event
    cnic_hash = hmac.new(
        os.environ["CNIC_HASH_KEY"].encode(), cnic.encode(), hashlib.sha256
    ).hexdigest()
    if Household.objects.filter(event=event, cnic_hash=cnic_hash).exists():
        return Response(
            {"error": "This CNIC is already registered in this event"}, status=409
        )

    # R6: save the household with the CNIC encrypted
    cnic_encrypted = Fernet(os.environ["CNIC_KEY"].encode()).encrypt(cnic.encode())
    with transaction.atomic():
        hh = Household.objects.create(
            event=event,
            union_council_id=d["union_council"],
            head_name=d["head_name"],
            cnic_encrypted=cnic_encrypted,
            cnic_hash=cnic_hash,
            contact=d.get("contact", ""),
            monthly_income=d.get("monthly_income", 0),
            registered_by=request.user,
        )
        for m in d.get("members", []):
            HouseholdMember.objects.create(
                household=hh,
                name=m["name"],
                age=m["age"],
                is_elderly=m.get("is_elderly", False),
                is_disabled=m.get("is_disabled", False),
                is_pregnant=m.get("is_pregnant", False),
            )
        ConsentRecord.objects.create(household=hh)
    return Response({"household_id": hh.id}, status=201)