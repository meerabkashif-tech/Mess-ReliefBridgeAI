import uuid

from django.conf import settings
from django.db import models


class SOSRequest(models.Model):
    SOURCES = [
        ("APP", "Mobile app"),
        ("SMS", "SMS"),
        ("HELPLINE", "Helpline"),
    ]
    STATUSES = [
        ("NEW", "New"),
        ("ACKNOWLEDGED", "Acknowledged"),
        ("ASSIGNED", "Assigned"),
        ("RESOLVED", "Resolved"),
    ]

    source = models.CharField(max_length=10, choices=SOURCES, default="APP")
    phone = models.CharField(max_length=15)
    need_text = models.CharField(max_length=300, blank=True)
    latitude = models.FloatField(null=True, blank=True)
    longitude = models.FloatField(null=True, blank=True)
    status = models.CharField(max_length=15, choices=STATUSES, default="NEW")
    reported_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
    )
    client_uuid = models.UUIDField(default=uuid.uuid4, unique=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"SOS {self.id} ({self.source}) {self.phone}"