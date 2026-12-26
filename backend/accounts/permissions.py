from rest_framework.permissions import BasePermission


def has_role(*roles):
    class HasRole(BasePermission):
        def has_permission(self, request, view):
            user = request.user
            return user.is_authenticated and user.role in roles

    return HasRole