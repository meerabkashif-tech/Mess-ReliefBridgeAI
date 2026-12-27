from django.db import transaction
from rest_framework.decorators import api_view, authentication_classes, permission_classes
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from rest_framework_simplejwt.authentication import JWTAuthentication

from .models import NGO, AuditLog, User


@api_view(["POST"])
@permission_classes([AllowAny])
def register_ngo(request):
    name = request.data.get("name", "").strip()
    mobile = request.data.get("mobile", "").strip()
    if not name or not (mobile.isdigit() and len(mobile) == 11):
        return Response({"error": "Name and 11-digit mobile are required"}, status=400)
    if User.objects.filter(mobile=mobile).exists():
        return Response({"error": "Mobile already registered"}, status=400)
    with transaction.atomic():
        user = User.objects.create(username=mobile, mobile=mobile, role="NGO")
        ngo = NGO.objects.create(name=name, manager=user)
    return Response({"id": ngo.id, "status": ngo.status}, status=201)


@api_view(["GET"])
@authentication_classes([JWTAuthentication])
@permission_classes([IsAuthenticated])
def pending_ngos(request):
    if request.user.role != "ADMIN":
        return Response({"error": "Access denied"}, status=403)
    ngos = NGO.objects.filter(status="PENDING").values("id", "name", "manager__mobile")
    return Response(list(ngos))


@api_view(["POST"])
@authentication_classes([JWTAuthentication])
@permission_classes([IsAuthenticated])
def approve_ngo(request, pk):
    if request.user.role != "ADMIN":
        return Response({"error": "Access denied"}, status=403)
    ngo = NGO.objects.filter(pk=pk, status="PENDING").first()
    if not ngo:
        return Response({"error": "Pending NGO not found"}, status=404)
    with transaction.atomic():
        ngo.status = "APPROVED"
        ngo.save()
        AuditLog.objects.create(ngo=ngo, action="NGO_APPROVED", done_by=request.user)
    return Response({"id": ngo.id, "status": ngo.status})