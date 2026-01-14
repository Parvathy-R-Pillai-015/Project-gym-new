# Freemium Subscription Model Implementation

## Overview
Implemented a freemium model where users get 5 days free trial, after which they must subscribe to access premium workout videos.

## Key Features

### 1. 5-Day Free Trial
- All new users automatically get 5 days free trial
- Trial starts from registration date
- Users can access all features during trial period
- Trial countdown shown on dashboard

### 2. Subscription Plans
**Basic Plan - ₹29/month**
- Access to gym equipment
- Locker room access
- Free fitness assessment
- 1 guest pass per month
- **More Workout Journey videos**

**Standard Plan - ₹49/month**
- All Basic features
- Group fitness classes
- Personal trainer consultation
- Nutrition guidance
- 2 guest passes per month

**Premium Plan - ₹79/month**
- All Standard features
- Unlimited personal training
- Custom meal plans
- Priority class booking
- 5 guest passes per month

### 3. Premium Content Protection
- **Workout videos** require active subscription or trial
- Locked videos show:
  - Lock icon instead of play icon
  - "Upgrade to unlock" message
  - Click redirects to subscription plans
- Only users with `can_access_premium_content()` can watch videos

### 4. User Interface Updates
- "Book Class" renamed to **"More Workout Journey"**
- Dashboard shows:
  - Trial status with days remaining
  - "Upgrade" button during trial
  - "Renew" button for active subscriptions
- Subscription plans screen shows ₹29, ₹49, ₹79 pricing

## Database Schema

### User Model Fields
```python
subscription_status = CharField  # TRIAL, ACTIVE, EXPIRED, CANCELLED
plan_type = CharField            # FREE_TRIAL, BASIC, STANDARD, PREMIUM
trial_end_date = DateTimeField   # 5 days from registration
subscription_start_date = DateTimeField
subscription_end_date = DateTimeField
is_paid_member = BooleanField
```

### Methods
```python
is_trial_active()              # Check if 5-day trial is active
has_active_subscription()      # Check if paid subscription is active
can_access_premium_content()   # Check if user can watch videos
days_remaining_in_trial()      # Calculate trial days left
```

## API Changes

### Dashboard Response
```json
{
  "membership": {
    "type": "Free Trial",
    "days_remaining": 3,
    "status": "TRIAL",
    "is_trial": true,
    "can_access_premium": true
  }
}
```

### Registration
- New users automatically get:
  - `trial_end_date` = now + 5 days
  - `subscription_status` = TRIAL
  - `plan_type` = FREE_TRIAL
  - `is_paid_member` = False

## User Flow

### New User Journey
1. User registers → Gets 5 days free trial
2. Dashboard shows "X days trial remaining"
3. Can access all features including workout videos
4. Day 6 → Videos locked, shows "Upgrade to unlock"
5. Click upgrade → Goes to subscription plans (₹29/₹49/₹79)
6. After payment → Videos unlocked, full access

### Existing User Status
```
Chinnu LS: 4 days trial remaining
Vinu CS:   3 days trial remaining
Sree Raj:  3 days trial remaining
Paru RP:   3 days trial remaining
```

## Files Modified

### Backend
1. **users/models.py** - Added subscription fields and methods
2. **users/views.py** - Updated registration and dashboard
3. **users/migrations/0002_*.py** - Database migration

### Frontend
1. **member_home_screen.dart** - Updated membership card, locked videos
2. **subscription_plans_screen.dart** - Updated pricing to ₹29/₹49/₹79
3. **classes_screen.dart** - Renamed to "More Workout Journey"

## Scripts Created
1. **initialize_trials.py** - Set up trials for existing users
2. **check_user_target.py** - Check user subscription status

## Next Steps (Future Enhancements)
1. Payment gateway integration (Razorpay/Stripe)
2. Auto-expire trials after 5 days
3. Email notifications for trial ending
4. Grace period after subscription expires
5. Subscription renewal reminders
6. Admin panel to manage subscriptions

## Testing Checklist
- [x] New users get 5-day trial automatically
- [x] Dashboard shows trial countdown
- [x] Workout videos locked after trial
- [x] "Upgrade" button redirects to plans
- [x] Pricing shows ₹29, ₹49, ₹79
- [x] "More Workout Journey" renamed
- [ ] Payment processing (pending integration)
- [ ] Auto-trial expiration (pending)
