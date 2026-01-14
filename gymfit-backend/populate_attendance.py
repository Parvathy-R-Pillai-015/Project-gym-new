"""
Populate sample attendance data for testing
Run: python manage.py shell < populate_attendance.py
"""
import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'gymfit.settings')
django.setup()

from progress.models import Attendance
from users.models import User
from datetime import datetime, time, timedelta

# Get the first user (or specify email)
user = User.objects.first()

if not user:
    print("No users found. Please create a user first.")
    exit()

print(f"Creating attendance records for {user.email}...")

# Create attendance for the last 12 days (matching the mock data showing 12 days)
today = datetime.now().date()
attendance_dates = [
    today - timedelta(days=i) for i in range(12)
]

for date in attendance_dates:
    # Skip if already exists
    if Attendance.objects.filter(user=user, date=date).exists():
        print(f"  Skipping {date} - already exists")
        continue
    
    # Randomize check-in time between 6-8 AM
    import random
    check_in_hour = random.randint(6, 7)
    check_in_minute = random.randint(0, 59)
    check_in = time(check_in_hour, check_in_minute)
    
    # Check-out 1-2 hours later
    duration_minutes = random.randint(60, 120)
    checkout_time = datetime.combine(date, check_in) + timedelta(minutes=duration_minutes)
    check_out = checkout_time.time()
    
    attendance = Attendance.objects.create(
        user=user,
        date=date,
        check_in_time=check_in,
        check_out_time=check_out,
        duration_minutes=duration_minutes,
        status='PRESENT'
    )
    
    print(f"  ✓ Created: {date} - {check_in.strftime('%I:%M %p')} to {check_out.strftime('%I:%M %p')}")

print(f"\n✅ Created {len(attendance_dates)} attendance records!")
print(f"Total attendance for {user.email}: {Attendance.objects.filter(user=user).count()} days")
