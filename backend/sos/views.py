import uuid

from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response

from .models import SOSRequest


def sos_payload(sos):
    return {
        "id": sos.id,
        "status": sos.status,
        "client_uuid": str(sos.client_uuid),
        "message": "SOS received. Help is being arranged.",
    }


def parse_coordinate(value, low, high):
    """Return a float inside [low, high], or None if the value is missing or invalid."""
    try:
        number = float(value)
    except (TypeError, ValueError):
        return None
    return number if low <= number <= high else None


@api_view(["POST"])
@permission_classes([IsAuthenticated])
def create_sos(request):
    d = request.data

    # Optional client_uuid: lets the offline app resend the same SOS safely.
    client_uuid = d.get("client_uuid")
    if client_uuid:
        try:
            client_uuid = uuid.UUID(str(client_uuid))
        except ValueError:
            return Response({"error": "Invalid client_uuid"}, status=400)
        existing = SOSRequest.objects.filter(client_uuid=client_uuid).first()
        if existing:
            return Response(sos_payload(existing), status=200)
    else:
        client_uuid = uuid.uuid4()

    # The SOS must carry the current location (SO-01).
    latitude = parse_coordinate(d.get("latitude"), -90, 90)
    longitude = parse_coordinate(d.get("longitude"), -180, 180)
    if latitude is None or longitude is None:
        return Response({"error": "Valid latitude and longitude are required"}, status=400)

    sos = SOSRequest.objects.create(
        source="APP",
        phone=str(d.get("phone") or request.user.mobile),
        need_text=str(d.get("need_text", ""))[:300],
        latitude=latitude,
        longitude=longitude,
        reported_by=request.user,
        client_uuid=client_uuid,
    )
    return Response(sos_payload(sos), status=201)


@api_view(["GET"])
@permission_classes([IsAuthenticated])
def sos_status(request, sos_id):
    sos = SOSRequest.objects.filter(id=sos_id, reported_by=request.user).first()
    if not sos:
        return Response({"error": "SOS not found"}, status=404)
    return Response(sos_payload(sos))