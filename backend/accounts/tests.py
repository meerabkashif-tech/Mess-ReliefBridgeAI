from unittest.mock import patch

from django.test import TestCase
from rest_framework.test import APIClient


class OTPTests(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.mobile = "03001344567"
        with patch("accounts.views.secrets.randbelow", return_value=482915):
            self.client.post(
                "/api/auth/request-otp/", {"mobile": self.mobile}, format="json"
            )

    def verify(self, otp):
        return self.client.post(
            "/api/auth/verify-otp/",
            {"mobile": self.mobile, "otp": otp},
            format="json",
        )

    def test_valid_otp_creates_account(self):
        r = self.verify("482915")
        self.assertEqual(r.status_code, 200)
        self.assertTrue(r.data["new_account"])

    def test_three_wrong_attempts_block(self):
        for _ in range(3):
            self.assertEqual(self.verify("000000").status_code, 400)
        self.assertEqual(self.verify("482915").status_code, 400)

    def test_invalid_mobile_rejected(self):
        r = self.client.post(
            "/api/auth/request-otp/", {"mobile": "123"}, format="json"
        )
        self.assertEqual(r.status_code, 400)