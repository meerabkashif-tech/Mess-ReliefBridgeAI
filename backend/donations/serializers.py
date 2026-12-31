from rest_framework import serializers
from .models import Donation


class DonationSerializer(serializers.ModelSerializer):
    class Meta:
        model = Donation
        fields = [
            "id", "donation_type", "amount", "quantity",
            "description", "status", "created_at",
        ]
        read_only_fields = ["id", "status", "created_at"]

    def validate(self, data):
        donation_type = data.get("donation_type")
        amount = data.get("amount")
        quantity = data.get("quantity")
        description = (data.get("description") or "").strip()

        if donation_type == "MONEY":
            if amount is None or amount <= 0:
                raise serializers.ValidationError(
                    {"amount": "Enter a valid donation amount greater than zero."}
                )
        else:
            if not quantity or quantity <= 0:
                raise serializers.ValidationError(
                    {"quantity": "Enter a quantity greater than zero."}
                )
            if not description:
                raise serializers.ValidationError(
                    {"description": "Describe the items you want to donate."}
                )

        return data
