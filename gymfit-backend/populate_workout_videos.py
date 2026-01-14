import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'gymfit.settings')
django.setup()

from workouts.models import WorkoutVideo

# Clear existing videos
WorkoutVideo.objects.all().delete()

# Warm-up workout videos
warm_up_videos = [
    {
        'name': 'Jumping Jacks',
        'category': 'WARM_UP',
        'video_url': 'https://www.youtube.com/watch?v=iSSAk4XCsRA',
        'duration_minutes': 10,
        'description': 'Full body cardio warm-up exercise',
        'order': 1,
        'requires_premium': False,
    },
    {
        'name': 'Dynamic Stretching',
        'category': 'WARM_UP',
        'video_url': 'https://www.youtube.com/watch?v=g_tea8ZNk5A',
        'duration_minutes': 8,
        'description': 'Dynamic stretching routine for flexibility',
        'order': 2,
        'requires_premium': False,
    },
    {
        'name': 'Arm Circles',
        'category': 'WARM_UP',
        'video_url': 'https://www.youtube.com/watch?v=KQJGwi0ufPQ',
        'duration_minutes': 5,
        'description': 'Shoulder mobility and warm-up',
        'order': 3,
        'requires_premium': False,
    },
    {
        'name': 'High Knees',
        'category': 'WARM_UP',
        'video_url': 'https://www.youtube.com/watch?v=8opcQdC-V-U',
        'duration_minutes': 7,
        'description': 'High intensity cardio warm-up',
        'order': 4,
        'requires_premium': False,
    },
    {
        'name': 'Jump Rope',
        'category': 'WARM_UP',
        'video_url': 'https://www.youtube.com/watch?v=hCBRi821KI0',
        'duration_minutes': 5,
        'description': 'Jump rope cardio warm-up',
        'order': 5,
        'requires_premium': False,
    },
]

# Full body workout videos
full_body_videos = [
    {
        'name': 'Burpees',
        'category': 'FULL_BODY',
        'video_url': 'https://www.youtube.com/watch?v=auBLPXO8Fww',
        'duration_minutes': 12,
        'description': 'Full body high intensity exercise',
        'order': 1,
        'requires_premium': True,
    },
    {
        'name': 'Mountain Climbers',
        'category': 'FULL_BODY',
        'video_url': 'https://www.youtube.com/watch?v=3eEFb1a2mGI',
        'duration_minutes': 10,
        'description': 'Core and cardio exercise',
        'order': 2,
        'requires_premium': True,
    },
    {
        'name': 'Squat',
        'category': 'FULL_BODY',
        'video_url': 'https://www.youtube.com/watch?v=Dy28eq2PjcM',
        'duration_minutes': 15,
        'description': 'Lower body strength training',
        'order': 3,
        'requires_premium': True,
    },
    {
        'name': 'Deadlift',
        'category': 'FULL_BODY',
        'video_url': 'https://www.youtube.com/watch?v=hCDzSR6bW10',
        'duration_minutes': 10,
        'description': 'Full body compound exercise',
        'order': 4,
        'requires_premium': True,
    },
    {
        'name': 'Bench Press',
        'category': 'FULL_BODY',
        'video_url': 'https://www.youtube.com/watch?v=rT7DgCr-3pg',
        'duration_minutes': 12,
        'description': 'Upper body strength exercise',
        'order': 5,
        'requires_premium': True,
    },
    {
        'name': 'Pull-up',
        'category': 'FULL_BODY',
        'video_url': 'https://www.youtube.com/watch?v=XB_7En-zf_M',
        'duration_minutes': 8,
        'description': 'Upper body pulling exercise',
        'order': 6,
        'requires_premium': True,
    },
    {
        'name': 'Plank',
        'category': 'FULL_BODY',
        'video_url': 'https://www.youtube.com/watch?v=B296mZDhrP4',
        'duration_minutes': 8,
        'description': 'Core stability exercise',
        'order': 7,
        'requires_premium': True,
    },
]

# Create videos
created_count = 0
for video_data in warm_up_videos + full_body_videos:
    WorkoutVideo.objects.create(**video_data)
    created_count += 1
    print(f"✅ Created: {video_data['name']} ({video_data['category']})")

print(f"\n✨ Successfully created {created_count} workout videos!")
print(f"   - Warm-up videos: {len(warm_up_videos)}")
print(f"   - Full body videos: {len(full_body_videos)}")
