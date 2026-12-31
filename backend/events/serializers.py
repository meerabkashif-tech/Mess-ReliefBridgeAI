from django.db import transaction
from django.utils import timezone
from rest_framework import serializers

from .models import AffectedArea, DisasterEvent, District, UnionCouncil


class DistrictSerializer(serializers.ModelSerializer):
    class Meta:
        model = District
        fields = "__all__"


class UnionCouncilSerializer(serializers.ModelSerializer):
    class Meta:
        model = UnionCouncil
        fields = "__all__"


class AreaSerializer(serializers.ModelSerializer):
    severity = serializers.ChoiceField(choices=["LOW", "MEDIUM", "HIGH"])

    class Meta:
        model = AffectedArea
        fields = ["union_council", "severity"]


class EventSerializer(serializers.ModelSerializer):
    areas = AreaSerializer(many=True, allow_empty=False)
    start_date = serializers.DateField(default=timezone.localdate)
    status = serializers.ChoiceField(choices=["ACTIVE", "CLOSED"], default="ACTIVE")

    class Meta:
        model = DisasterEvent
        fields = ["id", "name", "start_date", "end_date", "status", "areas"]

    @transaction.atomic
    def create(self, data):
        areas = data.pop("areas")
        event = DisasterEvent.objects.create(**data)
        for area in areas:
            AffectedArea.objects.create(event=event, **area)
        return event

    @transaction.atomic
    def update(self, event, data):
        areas = data.pop("areas", None)
        event = super().update(event, data)
        if areas is not None:
            event.areas.all().delete()
            for area in areas:
                AffectedArea.objects.create(event=event, **area)
        return event