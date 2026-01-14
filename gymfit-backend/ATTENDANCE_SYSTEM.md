# GymFit Attendance System

## Overview
Complete attendance tracking system with check-in/check-out functionality and automatic progress calculation against user's target timeline.

## Features Implemented

### 1. **Attendance Model** (`progress/models.py`)
- Date, check-in/check-out times
- Auto-calculate duration in minutes
- Status tracking (Present/Absent/Half Day)

### 2. **API Endpoints**

**Base URL:** `/api/progress/attendance/`

- `POST /check-in/` - Check in to gym
- `POST /check-out/` - Check out from gym
- `GET /today/` - Get today's attendance status
- `GET /history/?filter=all|this_week|this_month|last_3_months` - Get attendance history
- `GET /api/attendance/` - Get statistics (days completed, target, percentage, streak)

### 3. **Statistics Calculated**
- **Target Days**: From user profile (e.g., 90 days)
- **Days Completed**: Count of actual check-ins
- **Attendance Percentage**: (completed / target) × 100
- **Current Streak**: Consecutive days with check-ins
- **Monthly Count**: Check-ins this month
- **Total Hours**: Total time spent in gym
- **Last 7 Days**: Daily attendance with times

### 4. **Dashboard Card**
Shows:
- Days completed / Target (e.g., 12/90)
- Percentage with progress bar
- Click for detailed breakdown

### 5. **Sample Data**
- 12 days of attendance created for testing
- Random check-in times (6-8 AM)
- Duration: 1-2 hours per session

## Database

**Table:** `progress_attendance`

```sql
SELECT * FROM progress_attendance 
WHERE user_id = 1 
ORDER BY date DESC;
```

## How It Works

1. **User sets target** during onboarding (e.g., 90 days)
2. **Check-in daily** at gym
3. **System tracks** attendance automatically
4. **Dashboard shows** progress: 12/90 days (13%)
5. **Motivational messages** based on progress
6. **Streak tracking** for consecutive days

## Usage

**Check attendance stats:**
```bash
curl -H "Authorization: Bearer YOUR_TOKEN" \
  http://localhost:8000/api/attendance/
```

**Check in:**
```bash
curl -X POST -H "Authorization: Bearer YOUR_TOKEN" \
  http://localhost:8000/api/progress/attendance/check-in/
```

**View history:**
```bash
curl -H "Authorization: Bearer YOUR_TOKEN" \
  http://localhost:8000/api/progress/attendance/history/?filter=this_month
```

## Files Created/Modified

### Backend:
- `progress/models.py` - Attendance model
- `progress/serializers.py` - API serializers
- `progress/views.py` - ViewSet with check-in/out
- `progress/urls.py` - URL routing
- `workouts/attendance_views.py` - Statistics endpoint
- `populate_attendance.py` - Sample data script

### Frontend:
- `lib/services/attendance_service.dart` - API service
- `lib/screens/member/member_home_screen.dart` - Updated dashboard card

### Database:
- Migration `progress/0001_initial.py` created
- Table `progress_attendance` with 12 sample records

## Next Steps (Optional)

1. **Add QR Code Check-in** - Scan at gym entrance
2. **Automatic Check-out** - After X hours
3. **Notifications** - Remind if haven't checked in
4. **Achievements** - Badges for milestones
5. **Leaderboard** - Compare with other members
