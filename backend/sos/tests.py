import uuid

from django.test import TestCase
from rest_framework.test import APIClient

from accounts.models import User

from .models import SOSRequest


class SOSTests(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.user = User.objects.create_user(
            username="03211234567", mobile="03211234567", role="VICTIM"
        )
        self.client.force_authenticate(self.user)

    def send(self, **changes):
        data = {"latitude": 30.07, "longitude": 71.19, "need_text": "Need food and boat"}
        data.update(changes)
        return self.client.post("/api/sos/", data, format="json")

    def test_sos_with_location_is_saved_and_acknowledged(self):
        r = self.send()
        self.assertEqual(r.status_code, 201)
        self.assertEqual(r.data["status"], "NEW")
        self.assertIn("SOS received", r.data["message"])
        sos = SOSRequest.objects.get(id=r.data["id"])
        self.assertEqual(sos.source, "APP")
        self.assertEqual(sos.phone, "03211234567")

    def test_sos_without_location_is_rejected(self):
        r = self.client.post("/api/sos/", {"need_text": "Help"}, format="json")
        self.assertEqual(r.status_code, 400)
        self.assertEqual(SOSRequest.objects.count(), 0)

    def test_invalid_coordinates_are_rejected(self):
        r = self.send(latitude=500)
        self.assertEqual(r.status_code, 400)

    def test_same_client_uuid_does_not_create_a_second_sos(self):
        key = str(uuid.uuid4())
        self.assertEqual(self.send(client_uuid=key).status_code, 201)
        self.assertEqual(self.send(client_uuid=key).status_code, 200)
        self.assertEqual(SOSRequest.objects.count(), 1)

    def test_anonymous_request_is_rejected(self):
        r = APIClient().post("/api/sos/", {"latitude": 30, "longitude": 71}, format="json")
        self.assertEqual(r.status_code, 401)

    def test_user_can_check_own_sos_status(self):
        sos_id = self.send().data["id"]
        r = self.client.get("/api/sos/%d/" % sos_id)
        self.assertEqual(r.status_code, 200)
        self.assertEqual(r.data["status"], "NEW")