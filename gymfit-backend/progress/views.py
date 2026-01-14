from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from django.utils import timezone
from progress.models import Attendance, AttendanceRequest
from progress.serializers import AttendanceSerializer, AttendanceRequestSerializer


class AttendanceRequestViewSet(viewsets.ModelViewSet):
    """User can request attendance, trainer can approve/reject"""
    serializer_class = AttendanceRequestSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        user = self.request.user
        # Trainers see all requests, users see their own
        if user.is_staff:  # Assuming trainers are staff
            return AttendanceRequest.objects.all()
        return AttendanceRequest.objects.filter(user=user)
    
    def perform_create(self, serializer):
        serializer.save(user=self.request.user)
    
    @action(detail=False, methods=['post'])
    def request_today(self, request):
        """User requests attendance for today"""
        today = timezone.now().date()
        
        # Check if already requested
        existing = AttendanceRequest.objects.filter(
            user=request.user,
            date=today
        ).first()
        
        if existing:
            return Response(
                {'error': f'Request already exists with status: {existing.status}'},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        # Create request
        attendance_request = AttendanceRequest.objects.create(
            user=request.user,
            date=today,
            notes=request.data.get('notes', '')
        )
        
        serializer = self.get_serializer(attendance_request)
        return Response(serializer.data, status=status.HTTP_201_CREATED)
    
    @action(detail=True, methods=['post'])
    def approve(self, request, pk=None):
        """Trainer approves attendance request"""
        attendance_request = self.get_object()
        
        if attendance_request.status != 'PENDING':
            return Response(
                {'error': 'Request already processed'},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        # Approve request
        attendance_request.status = 'APPROVED'
        attendance_request.reviewed_by = request.user
        attendance_request.reviewed_at = timezone.now()
        attendance_request.save()
        
        # Create attendance record
        current_time = timezone.now().time()
        attendance = Attendance.objects.create(
            user=attendance_request.user,
            date=attendance_request.date,
            request=attendance_request,
            check_in_time=current_time,
            status='PRESENT'
        )
        
        serializer = self.get_serializer(attendance_request)
        return Response({
            'message': 'Attendance approved',
            'request': serializer.data
        })
    
    @action(detail=True, methods=['post'])
    def reject(self, request, pk=None):
        """Trainer rejects attendance request"""
        attendance_request = self.get_object()
        
        if attendance_request.status != 'PENDING':
            return Response(
                {'error': 'Request already processed'},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        # Reject request
        attendance_request.status = 'REJECTED'
        attendance_request.reviewed_by = request.user
        attendance_request.reviewed_at = timezone.now()
        attendance_request.notes = request.data.get('notes', attendance_request.notes)
        attendance_request.save()
        
        serializer = self.get_serializer(attendance_request)
        return Response({
            'message': 'Attendance rejected',
            'request': serializer.data
        })
    
    @action(detail=False, methods=['get'])
    def pending(self, request):
        """Get all pending requests (for trainers)"""
        pending_requests = self.get_queryset().filter(status='PENDING')
        serializer = self.get_serializer(pending_requests, many=True)
        return Response(serializer.data)


class AttendanceViewSet(viewsets.ModelViewSet):
    serializer_class = AttendanceSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        return Attendance.objects.filter(user=self.request.user)
    
    def perform_create(self, serializer):
        serializer.save(user=self.request.user)
    
    @action(detail=False, methods=['post'])
    def check_in(self, request):
        """Check in to gym"""
        today = timezone.now().date()
        current_time = timezone.now().time()
        
        # Check if already checked in today
        existing = Attendance.objects.filter(
            user=request.user,
            date=today
        ).first()
        
        if existing and existing.check_in_time:
            return Response(
                {'error': 'Already checked in today'},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        if existing:
            # Update existing record
            existing.check_in_time = current_time
            existing.status = 'PRESENT'
            existing.save()
            attendance = existing
        else:
            # Create new attendance record
            attendance = Attendance.objects.create(
                user=request.user,
                date=today,
                check_in_time=current_time,
                status='PRESENT'
            )
        
        serializer = self.get_serializer(attendance)
        return Response(serializer.data)
    
    @action(detail=False, methods=['post'])
    def check_out(self, request):
        """Check out from gym"""
        today = timezone.now().date()
        current_time = timezone.now().time()
        
        # Get today's attendance
        attendance = Attendance.objects.filter(
            user=request.user,
            date=today
        ).first()
        
        if not attendance or not attendance.check_in_time:
            return Response(
                {'error': 'No check-in found for today'},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        if attendance.check_out_time:
            return Response(
                {'error': 'Already checked out today'},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        # Update check-out time and calculate duration
        attendance.check_out_time = current_time
        attendance.calculate_duration()
        attendance.save()
        
        serializer = self.get_serializer(attendance)
        return Response(serializer.data)
    
    @action(detail=False, methods=['get'])
    def today(self, request):
        """Get today's attendance status"""
        today = timezone.now().date()
        
        attendance = Attendance.objects.filter(
            user=request.user,
            date=today
        ).first()
        
        if attendance:
            serializer = self.get_serializer(attendance)
            return Response(serializer.data)
        
        return Response({
            'checked_in': False,
            'message': 'No attendance record for today'
        })
    
    @action(detail=False, methods=['get'])
    def history(self, request):
        """Get attendance history with filters"""
        filter_type = request.query_params.get('filter', 'all')
        today = timezone.now().date()
        
        queryset = self.get_queryset()
        
        if filter_type == 'this_week':
            start_date = today - timezone.timedelta(days=today.weekday())
            queryset = queryset.filter(date__gte=start_date)
        elif filter_type == 'this_month':
            queryset = queryset.filter(date__year=today.year, date__month=today.month)
        elif filter_type == 'last_3_months':
            three_months_ago = today - timezone.timedelta(days=90)
            queryset = queryset.filter(date__gte=three_months_ago)
        
        serializer = self.get_serializer(queryset, many=True)
        
        # Calculate summary stats
        total_days = queryset.count()
        total_minutes = sum([a.duration_minutes or 0 for a in queryset])
        total_hours = round(total_minutes / 60, 1)
        
        return Response({
            'records': serializer.data,
            'summary': {
                'total_days': total_days,
                'total_hours': total_hours,
                'average_duration': round(total_minutes / total_days / 60, 1) if total_days > 0 else 0
            }
        })

