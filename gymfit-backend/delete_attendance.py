import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'gymfit.settings')
django.setup()

from progress.models import Attendance
from users.models import User

user = User.objects.filter(email='chinnu@gmail.com').first()
if user:
    count = Attendance.objects.filter(user=user).count()
    print(f'Deleting {count} attendance records for {user.email}...')
    Attendance.objects.filter(user=user).delete()
    print('✅ Done! User now has 0 attendance.')
    print(f'Verify: {Attendance.objects.filter(user=user).count()} records remaining')
else:
    print('User not found')
