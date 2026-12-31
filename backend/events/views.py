from rest_framework import viewsets
from rest_framework.decorators import action
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response

from accounts.permissions import has_role

from . import serializers as s
from .models import DisasterEvent, District, UnionCouncil


class StaffWriteViewSet(viewsets.ModelViewSet):
    http_method_names = ["get", "post", "patch"]

    def get_permissions(self):
        if self.request.method == "GET":
            return [IsAuthenticated()]
        return [has_role("ADMIN", "AUTHORITY")()]


class DistrictViewSet(StaffWriteViewSet):
    queryset = District.objects.order_by("name")
    serializer_class = s.DistrictSerializer


class UnionCouncilViewSet(StaffWriteViewSet):
    queryset = UnionCouncil.objects.order_by("name")
    serializer_class = s.UnionCouncilSerializer

    def get_queryset(self):
        qs = super().get_queryset()
        district = self.request.query_params.get("district", "")
        return qs.filter(district_id=district) if district.isdigit() else qs


class EventViewSet(StaffWriteViewSet):
    queryset = DisasterEvent.objects.order_by("-start_date")
    serializer_class = s.EventSerializer

    @action(detail=False)
    def active(self, request):
        qs = self.get_queryset().filter(status="ACTIVE")
        uc = request.query_params.get("union_council", "")
        if uc.isdigit():
            qs = qs.filter(areas__union_council_id=uc).distinct()
        return Response(self.get_serializer(qs, many=True).data)
