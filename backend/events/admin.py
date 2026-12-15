from django.contrib import admin

from .models import AffectedArea, DisasterEvent, District, UnionCouncil

admin.site.register(District)
admin.site.register(UnionCouncil)
admin.site.register(DisasterEvent)
admin.site.register(AffectedArea)