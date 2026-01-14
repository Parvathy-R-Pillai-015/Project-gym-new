import os
import django
from datetime import timedelta

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'gymfit.settings')
django.setup()

from users.models import User
from django.utils import timezone

print("=" * 60)
print("INITIALIZING USER TRIALS")
print("=" * 60)

# Get all users without trial dates set
users = User.objects.filter(trial_end_date__isnull=True)

for user in users:
    # Set trial end date to 5 days from their registration
    user.trial_end_date = user.created_at + timedelta(days=5)
    user.subscription_status = 'TRIAL'
    user.plan_type = 'FREE_TRIAL'
    user.is_paid_member = False
    user.save()
    
    days_remaining = user.days_remaining_in_trial()
    print(f"\n✅ {user.full_name} ({user.email})")
    print(f"   Registered: {user.created_at.strftime('%Y-%m-%d')}")
    print(f"   Trial ends: {user.trial_end_date.strftime('%Y-%m-%d')}")
    print(f"   Days remaining: {days_remaining}")
    print(f"   Status: {user.subscription_status}")

print("\n" + "=" * 60)
print("Trial initialization complete!")
