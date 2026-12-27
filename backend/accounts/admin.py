from django.contrib import admin
from django.contrib.auth.admin import UserAdmin

from .models import OTPCode, User


@admin.register(User)
class CustomUserAdmin(UserAdmin):
    fieldsets = UserAdmin.fieldsets + (
        ("ReliefBridge", {"fields": ("mobile", "role")}),
    )
    list_display = ("username", "mobile", "role", "is_staff")


admin.site.register(OTPCode)