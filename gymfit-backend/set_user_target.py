import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'gymfit.settings')
django.setup()

from users.models import User

# Update Vinu's target timeline days
try:
    user = User.objects.get(email='vinu@gmail.com')
    
    print(f"Updating user: {user.full_name}")
    print(f"Current Target Timeline Days: {user.target_timeline_days}")
    
    # Set to 90 days (or any other value you want)
    user.target_timeline_days = 90
    user.save()
    
    print(f"✅ Updated Target Timeline Days to: {user.target_timeline_days}")
    
except User.DoesNotExist:
    print("User not found!")
