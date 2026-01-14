import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'gymfit.settings')
django.setup()

from users.models import User
from django.db import connection

print("=" * 60)
print("MYSQL DATABASE CONNECTION")
print("=" * 60)
print(f"Database: {connection.settings_dict['NAME']}")
print(f"Host: {connection.settings_dict['HOST']}")
print(f"Port: {connection.settings_dict['PORT']}")
print(f"User: {connection.settings_dict['USER']}")

print("\n" + "=" * 60)
print("USERS TABLE - target_timeline_days")
print("=" * 60)

users = User.objects.all()
for user in users:
    print(f"\n{user.full_name} ({user.email})")
    print(f"  ├─ Fitness Goal: {user.fitness_goal}")
    print(f"  ├─ Target Timeline Days: {user.target_timeline_days}")
    print(f"  ├─ Current Weight: {user.current_weight} kg")
    print(f"  └─ Target Weight: {user.target_weight} kg")

print("\n" + "=" * 60)
print("ATTENDANCE DATA")
print("=" * 60)

from progress.models import Attendance, AttendanceRequest

total_attendance = Attendance.objects.count()
total_requests = AttendanceRequest.objects.count()

print(f"Total Attendance Records: {total_attendance}")
print(f"Total Attendance Requests: {total_requests}")

print("\n✅ All data is stored in MySQL database: gymfit_db")
