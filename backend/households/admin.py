from django.contrib import admin

from .models import ConsentRecord, Household, HouseholdMember

admin.site.register(Household)
admin.site.register(HouseholdMember)
admin.site.register(ConsentRecord)