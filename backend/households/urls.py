from django.urls import path

from . import views

urlpatterns = [
    path("consent-text/", views.consent_text),
    path("register/", views.register_household),
]