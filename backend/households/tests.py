from django.test import TestCase
from rest_framework.test import APIClient

from accounts.models import User
from events.models import AffectedArea, DisasterEvent, District, UnionCouncil

from .models import ConsentRecord, Household, HouseholdMember


class HouseholdRegistrationTests(TestCase):
    def setUp(self):
        self.client = APIClient()
        district = District.objects.create(name="Muzaffargarh")
        self.uc = UnionCouncil.objects.create(district=district, name="UC-12")
        self.event = DisasterEvent.objects.create(
            name="Flood 2026", start_date="2026-12-01", status="ACTIVE"
        )
        AffectedArea.objects.create(
            event=self.event, union_council=self.uc, severity="HIGH"
        )
        self.officer = User.objects.create_user(
            username="03111234567", mobile="03111234567", role="FIELD"
        )
        self.victim = User.objects.create_user(
            username="03211234567", mobile="03211234567", role="VICTIM"
        )
        self.client.force_authenticate(self.officer)

    def payload(self, **changes):
        data = {
            "union_council": self.uc.id,
            "head_name": "Ali Raza",
            "cnic": "35202-1234567-1",
            "contact": "03001234567",
            "monthly_income": 25000,
            "consent_given": True,
            "members": [{"name": "Fatima Bibi", "age": 68, "is_elderly": True}],
        }
        data.update(changes)
        return data

    def register(self, **changes):
        return self.client.post(
            "/api/households/register/", self.payload(**changes), format="json"
        )

    def test_valid_registration_saves_household_members_and_consent(self):
        r = self.register()
        self.assertEqual(r.status_code, 201)
        hh = Household.objects.get(id=r.data["household_id"])
        self.assertEqual(HouseholdMember.objects.filter(household=hh).count(), 1)
        self.assertTrue(ConsentRecord.objects.filter(household=hh).exists())

    def test_cnic_is_stored_encrypted(self):
        r = self.register()
        hh = Household.objects.get(id=r.data["household_id"])
        stored = bytes(hh.cnic_encrypted)
        self.assertNotIn(b"3520212345671", stored)
        self.assertNotIn(b"35202-1234567-1", stored)

    def test_registration_without_consent_is_rejected(self):
        r = self.register(consent_given=False)
        self.assertEqual(r.status_code, 400)
        self.assertEqual(Household.objects.count(), 0)

    def test_invalid_cnic_is_rejected(self):
        r = self.register(cnic="35202-12345-1")
        self.assertEqual(r.status_code, 400)
        self.assertEqual(Household.objects.count(), 0)

    def test_duplicate_cnic_in_same_event_is_rejected(self):
        self.assertEqual(self.register().status_code, 201)
        r = self.register()
        self.assertEqual(r.status_code, 409)
        self.assertEqual(Household.objects.count(), 1)

    def test_non_field_officer_is_denied(self):
        self.client.force_authenticate(self.victim)
        r = self.register()
        self.assertEqual(r.status_code, 403)
        self.assertEqual(Household.objects.count(), 0)

    def test_registration_without_active_event_is_rejected(self):
        self.event.status = "CLOSED"
        self.event.save()
        r = self.register()
        self.assertEqual(r.status_code, 400)
        self.assertEqual(Household.objects.count(), 0)