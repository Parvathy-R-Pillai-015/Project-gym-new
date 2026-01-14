from django.shortcuts import render
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework import status
from .models import WorkoutVideo
from users.models import User


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def workout_videos_view(request):
    """Get all workout videos for More Workout Journey"""
    try:
        user = request.user
        
        # Get user's subscription status
        can_access_premium = user.can_access_premium_content()
        
        # Get all active videos
        videos = WorkoutVideo.objects.filter(is_active=True)
        
        # Organize by category
        warm_up_videos = []
        full_body_videos = []
        
        for video in videos:
            video_data = {
                'id': video.id,
                'name': video.name,
                'video_url': video.video_url,
                'duration': f"{video.duration_minutes} min",
                'description': video.description,
                'thumbnail_url': video.thumbnail_url,
                'is_locked': video.requires_premium and not can_access_premium,
            }
            
            if video.category == 'WARM_UP':
                warm_up_videos.append(video_data)
            elif video.category == 'FULL_BODY':
                full_body_videos.append(video_data)
        
        return Response({
            'success': True,
            'warm_up_workouts': warm_up_videos,
            'full_body_workouts': full_body_videos,
            'can_access_premium': can_access_premium,
        })
        
    except Exception as e:
        return Response({
            'success': False,
            'error': str(e)
        }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)

