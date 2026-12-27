from django.urls import path

from . import views

urlpatterns = [
    path("", views.create_sos),
    path("<int:sos_id>/", views.sos_status),
]