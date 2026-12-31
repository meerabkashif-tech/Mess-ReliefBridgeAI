from django.conf import settings
from django.db import models


class Donation(models.Model):
    TYPES = [
        ("MONEY", "Money"),
        ("FOOD", "Food"),
        ("WATER", "Water"),
        ("MEDICINE", "Medicine"),
        ("CLOTHES", "Clothes"),
        ("OTHER", "Other"),
    ]

    donor = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="donations",
    )
    donation_type = models.CharField(max_length=12, choices=TYPES)
    amount = models.DecimalField(
        max_digits=12, decimal_places=2, null=True, blank=True
    )
    quantity = models.PositiveIntegerField(null=True, blank=True)
    description = models.CharField(max_length=250, blank=True)
    status = models.CharField(max_length=12, default="PENDING")
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self):
        return f"{self.donation_type} donation by {self.donor.mobile}"
