from rest_framework.routers import DefaultRouter

from . import views

router = DefaultRouter()
router.register("districts", views.DistrictViewSet)
router.register("union-councils", views.UnionCouncilViewSet)
router.register("events", views.EventViewSet)

urlpatterns = router.urls