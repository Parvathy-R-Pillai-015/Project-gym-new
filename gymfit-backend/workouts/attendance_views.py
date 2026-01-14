from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from django.db.models import Count, Q, Sum
from datetime import datetime, timedelta
from progress.models import Attendance
from users.models import User


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def get_attendance_stats(request):
    """
    Get user's attendance statistics based on actual gym check-ins
    """
    user = request.user
    
    # Get user's target timeline
    target_days = user.target_timeline_days or 90
    
    # Count days with attendance (check-ins)
    attendance_days = Attendance.objects.filter(
        user=user,
        status='PRESENT'
    ).count()
    
    # Get user's start date (when they joined or started their plan)
    start_date = user.created_at.date() if user.created_at else datetime.now().date()
    
    # Calculate days since start
    days_since_start = (datetime.now().date() - start_date).days + 1
    
    # Calculate days remaining
    days_remaining = max(0, target_days - days_since_start)
    
    # Calculate attendance percentage
    attendance_percentage = round((attendance_days / target_days) * 100, 1) if target_days > 0 else 0
    
    # Get current streak
    today = datetime.now().date()
    streak = 0
    check_date = today
    
    for i in range(90):  # Check last 90 days for streak
        has_attendance = Attendance.objects.filter(
            user=user,
            date=check_date,
            status='PRESENT'
        ).exists()
        
        if has_attendance:
            streak += 1
            check_date -= timedelta(days=1)
        else:
            break
    
    # Get last 7 days attendance
    last_7_days = []
    for i in range(7):
        date = today - timedelta(days=i)
        attendance = Attendance.objects.filter(
            user=user,
            date=date,
            status='PRESENT'
        ).first()
        
        last_7_days.append({
            'date': date.strftime('%Y-%m-%d'),
            'day_name': date.strftime('%a'),
            'attended': attendance is not None,
            'check_in': attendance.check_in_time.strftime('%I:%M %p') if attendance and attendance.check_in_time else None,
            'check_out': attendance.check_out_time.strftime('%I:%M %p') if attendance and attendance.check_out_time else None,
            'duration': attendance.duration_minutes if attendance else 0
        })
    
    last_7_days.reverse()
    
    # Get monthly breakdown
    current_month_start = today.replace(day=1)
    monthly_attendance = Attendance.objects.filter(
        user=user,
        date__gte=current_month_start,
        status='PRESENT'
    ).count()
    
    # Calculate total hours spent
    total_minutes = Attendance.objects.filter(
        user=user,
        status='PRESENT'
    ).aggregate(total=Sum('duration_minutes'))['total'] or 0
    
    total_hours = round(total_minutes / 60, 1)
    
    return Response({
        'target_days': target_days,
        'workout_days_completed': attendance_days,
        'days_since_start': days_since_start,
        'days_remaining': days_remaining,
        'attendance_percentage': attendance_percentage,
        'current_streak': streak,
        'monthly_workouts': monthly_attendance,
        'total_hours': total_hours,
        'last_7_days': last_7_days,
        'progress_message': _get_progress_message(attendance_days, target_days)
    })


def _get_progress_message(workout_days, target_days):
    """Generate motivational message based on progress"""
    percentage = (workout_days / target_days * 100) if target_days > 0 else 0
    
    if percentage >= 100:
        return "🎉 Goal achieved! Keep it up!"
    elif percentage >= 75:
        return "💪 Almost there! Stay strong!"
    elif percentage >= 50:
        return "⭐ Great progress! Keep going!"
    elif percentage >= 25:
        return "🔥 Building momentum!"
    else:
        return "🚀 Let's start strong!"
