from rest_framework.test import APITestCase

from accounts.models import User

from .models import District, UnionCouncil


class EventTests(APITestCase):
    def test_roles_and_active_event(self):
        district = District.objects.create(name="D1")
        uc = UnionCouncil.objects.create(district=district, name="UC1")
        data = {"name": "Flood",
                "areas": [{"union_council": uc.id, "severity": "HIGH"}]}
        victim = User.objects.create_user("v", mobile="03000000001")
        boss = User.objects.create_user("a", mobile="03000000002", role="AUTHORITY")

        self.client.force_authenticate(victim)
        res = self.client.post("/api/events/", data, format="json")
        self.assertEqual(res.status_code, 403)

        self.client.force_authenticate(boss)
        res = self.client.post("/api/events/", data, format="json")
        self.assertEqual(res.status_code, 201)

        res = self.client.get(f"/api/events/active/?union_council={uc.id}")
        self.assertEqual(len(res.data), 1)
        