from django.contrib.auth.models import AbstractUser
from django.db import models


class User(AbstractUser):
    ROLES = [
        ("ADMIN", "System Administrator"),
        ("AUTHORITY", "Disaster Authority Officer"),
        ("NGO", "NGO Manager"),
        ("FIELD", "Field Officer"),
        ("VOLUNTEER", "Volunteer"),
        ("VICTIM", "Flood Victim"),
        ("DONOR", "Donor"),
    ]
    mobile = models.CharField(max_length=15, unique=True)
    role = models.CharField(max_length=12, choices=ROLES, default="VICTIM")
    REQUIRED_FIELDS = ["mobile"]


class OTPCode(models.Model):
    mobile = models.CharField(max_length=15)
    code_hash = models.CharField(max_length=64)
    expires_at = models.DateTimeField()
    attempts = models.PositiveSmallIntegerField(default=0)
    is_used = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)