from django.urls import path, include
from rest_framework.routers import DefaultRouter
from progress.views import AttendanceViewSet, AttendanceRequestViewSet

router = DefaultRouter()
router.register(r'attendance', AttendanceViewSet, basename='attendance')
router.register(r'attendance-requests', AttendanceRequestViewSet, basename='attendance-request')

urlpatterns = [
    path('', include(router.urls)),
]
