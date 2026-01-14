# User-Specific Target Timeline Days - Implementation Summary

## Overview
Successfully implemented user-specific target timeline days for the attendance tracking system. Each user can now have their own target days (e.g., 90, 30, 20 days) based on their fitness goals.

## Key Changes

### 1. Database Schema
- **User Model**: `target_timeline_days` field (IntegerField, nullable)
  - Stores each user's individual target days
  - Can be set during onboarding or updated later
  - Location: `users/models.py`

### 2. Backend API
- **Attendance Stats Endpoint**: `/api/attendance/`
  - Uses `user.target_timeline_days or 90` as fallback
  - Calculates percentage, streak, remaining days
  - Location: `workouts/attendance_views.py`

### 3. Frontend (Flutter)

#### Onboarding Flow
1. **Fitness Goals Screen** (`lib/screens/onboarding/fitness_goals_screen.dart`)
   - Collects `targetDays` from user input
   - Field: "Target Days" (number input)
   
2. **Dietary Preferences Screen** (`lib/screens/onboarding/dietary_preferences_screen.dart`)
   - Receives `targetDays` from previous screen
   - Passes to `updateUserProfile()`

3. **Auth Provider** (`lib/providers/auth_provider.dart`)
   - Maps `targetDays` to user model
   - Sends to backend via `updateProfileOnBackend()`

4. **Auth Service** (`lib/services/auth_service.dart`)
   - Converts `targetDays` to `target_timeline_days`
   - PATCH request to `/api/users/profile/`

#### Dashboard Display
1. **Member Home Screen** (`lib/screens/member/member_home_screen.dart`)
   - Shows user's target timeline days in fitness profile card
   - Displays: "Target Timeline: X days"
   - Color: Warning color (orange/yellow)
   - Icon: Calendar icon
   
2. **Attendance Card**
   - Shows: "X / Y days" where Y is user's specific target
   - Progress bar based on user's target
   - Click for detailed stats

3. **Attendance History Screen** (`lib/screens/member/attendance_history_screen.dart`)
   - Timeline shows joining date → target date
   - Target date = joining date + target_timeline_days

## Data Flow

```
User Onboarding
    ↓
targetDays input (Flutter)
    ↓
Auth Service: targetDays → target_timeline_days
    ↓
Backend API: PATCH /api/users/profile/
    ↓
Database: users.target_timeline_days
    ↓
Attendance API: GET /api/attendance/
    ↓
Returns: target_days (from user.target_timeline_days)
    ↓
Flutter UI: Shows X / target_days
```

## Testing

### Current User Data (as of testing)
1. **Chinnu LS** (chinnu@gmail.com)
   - Target: 90 days
   - Goal: WEIGHT_GAIN
   - Status: ✅ Set

2. **Vinu CS** (vinu@gmail.com)
   - Target: 90 days (updated)
   - Goal: MUSCLE_GAIN
   - Status: ✅ Set

3. **Sree Raj** (sree@gmail.com)
   - Target: 20 days
   - Goal: WEIGHT_GAIN
   - Status: ✅ Set

4. **Paru RP** (paru@gmail.com)
   - Target: 30 days
   - Goal: WEIGHT_LOSS
   - Status: ✅ Set

### Test Scenarios
1. ✅ New user sets target during onboarding
2. ✅ Existing user updates target via profile edit
3. ✅ Dashboard shows user-specific target
4. ✅ Attendance card uses user-specific target
5. ✅ Progress percentage calculated correctly
6. ✅ Timeline dates calculated from target_timeline_days

## API Response Format

```json
{
  "target_days": 90,
  "workout_days_completed": 0,
  "days_since_start": 4,
  "days_remaining": 86,
  "attendance_percentage": 0.0,
  "current_streak": 0,
  "monthly_workouts": 0,
  "total_hours": 0.0,
  "progress_message": "Great start! Keep building your routine.",
  "last_7_days": [...]
}
```

## Benefits
1. **Personalization**: Each user has their own fitness timeline
2. **Flexibility**: Different goals = different timelines
   - Weight Loss: 30 days
   - Muscle Gain: 90 days
   - General Fitness: 60 days
3. **Motivation**: Realistic targets based on individual goals
4. **Tracking**: Accurate progress percentages

## Future Enhancements
1. Auto-suggest target days based on fitness goal
2. Allow users to extend/reduce target days
3. Milestone notifications at 25%, 50%, 75% completion
4. Comparison with similar users' progress

## Files Modified
1. `c:\GYM PROJECT\gymfit-backend\users\models.py` - Added target_timeline_days field
2. `c:\GYM PROJECT\gymfit-backend\workouts\attendance_views.py` - Uses user.target_timeline_days
3. `c:\GYM PROJECT\gymfit\lib\screens\member\member_home_screen.dart` - Shows target in profile
4. `c:\GYM PROJECT\gymfit\lib\services\auth_service.dart` - Maps targetDays to target_timeline_days

## Scripts Created
1. `check_user_target.py` - Check all users' target timeline days
2. `set_user_target.py` - Update a user's target timeline days
