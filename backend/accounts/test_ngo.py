from datetime import timedelta

from django.utils import timezone
from rest_framework.test import APITestCase
from rest_framework_simplejwt.tokens import RefreshToken

from .models import NGO, AuditLog, OTPCode, User
from .views import hash_code


class NGOApprovalTests(APITestCase):
    def login_ngo(self):
        OTPCode.objects.create(
            mobile="03001112222",
            code_hash=hash_code("123456"),
            expires_at=timezone.now() + timedelta(minutes=5),
        )
        data = {"mobile": "03001112222", "otp": "123456"}
        return self.client.post("/api/auth/verify-otp/", data, format="json")

    def use_token(self, user):
        token = RefreshToken.for_user(user).access_token
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {token}")

    def register(self):
        data = {"name": "Relief Aid Welfare Trust", "mobile": "03001112222"}
        return self.client.post("/api/auth/ngo/register/", data, format="json")

    def test_register_and_approve(self):
        self.assertEqual(self.register().status_code, 201)
        self.assertEqual(self.login_ngo().status_code, 403)

        admin = User.objects.create(username="admin", mobile="03009998888", role="ADMIN")
        self.use_token(admin)
        self.assertEqual(len(self.client.get("/api/auth/ngo/pending/").data), 1)

        ngo = NGO.objects.get()
        response = self.client.post(f"/api/auth/ngo/{ngo.id}/approve/")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(AuditLog.objects.count(), 1)

        self.client.credentials()
        self.assertEqual(self.login_ngo().status_code, 200)

    def test_non_admin_cannot_see_pending_list(self):
        user = User.objects.create(username="field", mobile="03007776666", role="FIELD")
        self.use_token(user)
        self.assertEqual(self.client.get("/api/auth/ngo/pending/").status_code, 403)