from django.contrib import admin
from .models import WorkoutVideo


@admin.register(WorkoutVideo)
class WorkoutVideoAdmin(admin.ModelAdmin):
    list_display = ('name', 'category', 'duration_minutes', 'order', 'requires_premium', 'is_active', 'created_at')
    list_filter = ('category', 'requires_premium', 'is_active')
    search_fields = ('name', 'description')
    list_editable = ('order', 'is_active', 'requires_premium')
    ordering = ('category', 'order', 'name')

