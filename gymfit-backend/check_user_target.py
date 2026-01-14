import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'gymfit.settings')
django.setup()

from users.models import User

# Check all users and their target timeline days
users = User.objects.all()

print("=" * 60)
print("USER TARGET TIMELINE DAYS")
print("=" * 60)

for user in users:
    print(f"\nUser: {user.full_name} ({user.email})")
    print(f"  Fitness Goal: {user.fitness_goal}")
    print(f"  Target Timeline Days: {user.target_timeline_days}")
    print(f"  Current Weight: {user.current_weight} kg")
    print(f"  Target Weight: {user.target_weight} kg")
    print(f"  Joined: {user.created_at.strftime('%Y-%m-%d') if user.created_at else 'N/A'}")
    
    # If target_timeline_days is None, suggest setting a default
    if user.target_timeline_days is None:
        print(f"  ⚠️ No target timeline set! Suggest setting to 90 days")
        
        # Uncomment to set default
        # user.target_timeline_days = 90
        # user.save()
        # print(f"  ✅ Set to 90 days")

print("\n" + "=" * 60)
