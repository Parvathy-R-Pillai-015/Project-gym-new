-- Delete all attendance records for Chinnu to start fresh at 0/90

USE gymfit_db;

-- Check current count
SELECT COUNT(*) as current_attendance FROM progress_attendance 
WHERE user_id = (SELECT id FROM users WHERE email = 'chinnu@gmail.com');

-- Delete all attendance
DELETE FROM progress_attendance 
WHERE user_id = (SELECT id FROM users WHERE email = 'chinnu@gmail.com');

-- Verify it's empty
SELECT COUNT(*) as new_count FROM progress_attendance 
WHERE user_id = (SELECT id FROM users WHERE email = 'chinnu@gmail.com');

-- Should show 0
