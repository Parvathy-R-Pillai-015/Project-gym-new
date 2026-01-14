from django.db import models
from users.models import User


class AttendanceRequest(models.Model):
    """User requests attendance approval from trainer"""
    
    STATUS_CHOICES = [
        ('PENDING', 'Pending'),
        ('APPROVED', 'Approved'),
        ('REJECTED', 'Rejected'),
    ]
    
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='attendance_requests')
    date = models.DateField()
    
    # Request details
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='PENDING')
    requested_at = models.DateTimeField(auto_now_add=True)
    
    # Trainer who approved/rejected
    reviewed_by = models.ForeignKey(User, on_delete=models.SET_NULL, null=True, blank=True, related_name='reviewed_requests')
    reviewed_at = models.DateTimeField(null=True, blank=True)
    notes = models.TextField(blank=True, help_text="Trainer's notes or user's reason")
    
    class Meta:
        ordering = ['-date']
        unique_together = ['user', 'date']
    
    def __str__(self):
        return f"{self.user.email} - {self.date} - {self.status}"


class Attendance(models.Model):
    """Track daily gym attendance with check-in/check-out"""
    
    STATUS_CHOICES = [
        ('PRESENT', 'Present'),
        ('ABSENT', 'Absent'),
        ('HALF_DAY', 'Half Day'),
    ]
    
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='attendances')
    date = models.DateField()
    
    # Linked to approved request
    request = models.OneToOneField(AttendanceRequest, on_delete=models.CASCADE, null=True, blank=True, related_name='attendance')
    
    # Check-in/Check-out times
    check_in_time = models.TimeField(null=True, blank=True)
    check_out_time = models.TimeField(null=True, blank=True)
    
    # Duration in minutes
    duration_minutes = models.IntegerField(null=True, blank=True, help_text="Total time spent in gym")
    
    # Status
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='PRESENT')
    
    # Notes
    notes = models.TextField(blank=True)
    
    # Timestamps
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        ordering = ['-date']
        unique_together = ['user', 'date']
        verbose_name_plural = 'Attendances'
    
    def __str__(self):
        return f"{self.user.email} - {self.date} - {self.status}"
    
    def calculate_duration(self):
        """Calculate duration between check-in and check-out"""
        if self.check_in_time and self.check_out_time:
            from datetime import datetime, timedelta
            
            check_in = datetime.combine(self.date, self.check_in_time)
            check_out = datetime.combine(self.date, self.check_out_time)
            
            # Handle next day checkout
            if check_out < check_in:
                check_out += timedelta(days=1)
            
            duration = check_out - check_in
            self.duration_minutes = int(duration.total_seconds() / 60)
            return self.duration_minutes
        return 0

