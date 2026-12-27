from django.db import models


class District(models.Model):
    name = models.CharField(max_length=80)

    def __str__(self):
        return self.name


class UnionCouncil(models.Model):
    district = models.ForeignKey(District, on_delete=models.CASCADE)
    name = models.CharField(max_length=80)

    def __str__(self):
        return f"{self.name} ({self.district.name})"


class DisasterEvent(models.Model):
    name = models.CharField(max_length=120)
    start_date = models.DateField()
    end_date = models.DateField(null=True, blank=True)
    status = models.CharField(max_length=10, default="ACTIVE")  # ACTIVE ya CLOSED

    def __str__(self):
        return self.name


class AffectedArea(models.Model):
    event = models.ForeignKey(
        DisasterEvent, related_name="areas", on_delete=models.CASCADE
    )
    union_council = models.ForeignKey(UnionCouncil, on_delete=models.CASCADE)
    severity = models.CharField(max_length=10)  # LOW, MEDIUM ya HIGH