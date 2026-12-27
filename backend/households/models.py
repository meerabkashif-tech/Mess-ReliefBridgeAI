import uuid

from django.conf import settings
from django.db import models


class Household(models.Model):
    event = models.ForeignKey("events.DisasterEvent", on_delete=models.PROTECT)
    union_council = models.ForeignKey("events.UnionCouncil", on_delete=models.PROTECT)
    head_name = models.CharField(max_length=120)
    cnic_encrypted = models.BinaryField()
    cnic_hash = models.CharField(max_length=64)
    contact = models.CharField(max_length=15, blank=True)
    monthly_income = models.PositiveIntegerField(default=0)
    registered_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.PROTECT
    )
    client_uuid = models.UUIDField(default=uuid.uuid4, unique=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(
                fields=["event", "cnic_hash"], name="unique_cnic_per_event"
            )
        ]

    def __str__(self):
        return self.head_name


class HouseholdMember(models.Model):
    household = models.ForeignKey(
        Household, related_name="members", on_delete=models.CASCADE
    )
    name = models.CharField(max_length=120)
    age = models.PositiveSmallIntegerField()
    is_elderly = models.BooleanField(default=False)
    is_disabled = models.BooleanField(default=False)
    is_pregnant = models.BooleanField(default=False)


class ConsentRecord(models.Model):
    household = models.OneToOneField(Household, on_delete=models.CASCADE)
    given_at = models.DateTimeField(auto_now_add=True)
    language = models.CharField(max_length=5, default="ur")