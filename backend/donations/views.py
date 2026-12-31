from rest_framework import mixins, viewsets
from accounts.permissions import has_role
from .models import Donation
from .serializers import DonationSerializer


class DonationViewSet(
    mixins.ListModelMixin,
    mixins.CreateModelMixin,
    viewsets.GenericViewSet,
):
    serializer_class = DonationSerializer
    permission_classes = [has_role("DONOR")]

    def get_queryset(self):
        return Donation.objects.filter(
            donor=self.request.user
        ).order_by("-created_at")

    def perform_create(self, serializer):
        serializer.save(donor=self.request.user)
