from django.urls import path

from . import ngo_views, views

urlpatterns = [
    path("request-otp/", views.request_otp),
    path("verify-otp/", views.verify_otp),
    path("me/", views.me),
    path("ngo/register/", ngo_views.register_ngo),
    path("ngo/pending/", ngo_views.pending_ngos),
    path("ngo/<int:pk>/approve/", ngo_views.approve_ngo),
]
