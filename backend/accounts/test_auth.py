from datetime import timedelta
from unittest.mock import patch

from django.utils import timezone
from rest_framework.test import APITestCase
from rest_framework_simplejwt.tokens import RefreshToken

from .models import OTPCode, User
from .views import hash_code

MOBILE = "03001344567"


class OTPAndRoleTests(APITestCase):
    def make_otp(self, minutes=5):
        return OTPCode.objects.create(
            mobile=MOBILE,
            code_hash=hash_code("482915"),
            expires_at=timezone.now() + timedelta(minutes=minutes),
        )

    def verify(self, otp="482915", mobile=MOBILE):
        data = {"mobile": mobile, "otp": otp}
        return self.client.post("/api/auth/verify-otp/", data, format="json")

    # TID1: register with a valid OTP
    def test_register_with_valid_otp(self):
        with patch("accounts.views.secrets.randbelow", return_value=482915):
            self.client.post("/api/auth/request-otp/", {"mobile": MOBILE}, format="json")
        response = self.verify()
        self.assertEqual(response.status_code, 200)
        self.assertTrue(response.data["new_account"])
        self.assertTrue(OTPCode.objects.get().is_used)

    # TID2: wrong, too many and expired OTPs
    def test_wrong_otp(self):
        self.make_otp()
        self.assertEqual(self.verify("000000").status_code, 400)
        self.assertFalse(User.objects.filter(mobile=MOBILE).exists())

    def test_blocked_after_three_wrong_attempts(self):
        self.make_otp()
        for _ in range(3):
            self.verify("000000")
        self.assertEqual(self.verify().status_code, 400)

    def test_expired_otp(self):
        self.make_otp(minutes=-1)
        self.assertEqual(self.verify().status_code, 400)

    # TID3: role based login and access
    def test_role_access(self):
        officer = User.objects.create(username="f", mobile=MOBILE, role="FIELD")
        self.make_otp()
        self.assertEqual(self.verify().data["role"], "FIELD")
        token = RefreshToken.for_user(officer).access_token
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {token}")
        self.assertEqual(self.client.get("/api/auth/ngo/pending/").status_code, 403)

    def test_unknown_mobile_cannot_login(self):
        self.assertEqual(self.verify(mobile="03110000000").status_code, 400)
    