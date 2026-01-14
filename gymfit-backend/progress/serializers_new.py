from rest_framework import serializers
from progress.models import Attendance, AttendanceRequest


class AttendanceRequestSerializer(serializers.ModelSerializer):
    user_name = serializers.CharField(source='user.first_name', read_only=True)
    user_email = serializers.CharField(source='user.email', read_only=True)
    reviewed_by_name = serializers.CharField(source='reviewed_by.first_name', read_only=True)
    status_display = serializers.CharField(source='get_status_display', read_only=True)
    
    class Meta:
        model = AttendanceRequest
        fields = [
            'id', 'date', 'status', 'requested_at', 'reviewed_at', 'notes',
            'user_name', 'user_email', 'reviewed_by_name', 'status_display'
        ]
        read_only_fields = ['status', 'requested_at', 'reviewed_by', 'reviewed_at']


class AttendanceSerializer(serializers.ModelSerializer):
    duration_formatted = serializers.SerializerMethodField()
    check_in_formatted = serializers.SerializerMethodField()
    check_out_formatted = serializers.SerializerMethodField()
    
    class Meta:
        model = Attendance
        fields = [
            'id', 'date', 'check_in_time', 'check_out_time',
            'duration_minutes', 'status', 'notes',
            'duration_formatted', 'check_in_formatted', 'check_out_formatted'
        ]
        read_only_fields = ['duration_minutes']
    
    def get_duration_formatted(self, obj):
        if obj.duration_minutes:
            hours = obj.duration_minutes // 60
            minutes = obj.duration_minutes % 60
            return f"{hours}h {minutes}m"
        return "0h 0m"
    
    def get_check_in_formatted(self, obj):
        if obj.check_in_time:
            return obj.check_in_time.strftime('%I:%M %p')
        return None
    
    def get_check_out_formatted(self, obj):
        if obj.check_out_time:
            return obj.check_out_time.strftime('%I:%M %p')
        return None
