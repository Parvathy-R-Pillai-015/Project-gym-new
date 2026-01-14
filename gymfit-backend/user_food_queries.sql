-- =============================================================================
-- QUERIES TO VIEW USER-SPECIFIC FOOD DATA
-- =============================================================================

USE gymfit_db;

-- 1. Get all users with their IDs
SELECT id, email, first_name, last_name, role 
FROM users_user;

-- 2. Get ALL food logs for a specific user (replace user_id with actual ID)
SELECT 
    fl.id,
    fl.consumed_time,
    fl.meal_type,
    COALESCE(fi.name, fl.custom_food_name) as food_name,
    fl.quantity_g,
    fl.calories,
    fl.protein_g,
    fl.carbs_g,
    fl.fats_g,
    fl.notes
FROM nutrition_foodlog fl
LEFT JOIN nutrition_fooditem fi ON fl.food_item_id = fi.id
INNER JOIN nutrition_nutritionlog nl ON fl.nutrition_log_id = nl.id
WHERE nl.user_id = 1  -- CHANGE THIS NUMBER
ORDER BY fl.consumed_time DESC;

-- 3. Get daily totals for a specific user
SELECT 
    nl.date,
    nl.total_calories,
    nl.total_protein_g,
    nl.total_carbs_g,
    nl.total_fats_g,
    COUNT(fl.id) as food_items_count
FROM nutrition_nutritionlog nl
LEFT JOIN nutrition_foodlog fl ON fl.nutrition_log_id = nl.id
WHERE nl.user_id = 1  -- CHANGE THIS NUMBER
GROUP BY nl.id, nl.date, nl.total_calories, nl.total_protein_g, nl.total_carbs_g, nl.total_fats_g
ORDER BY nl.date DESC;

-- 4. Get user's food logs with user information
SELECT 
    u.email,
    u.first_name,
    u.last_name,
    nl.date,
    fl.consumed_time,
    fl.meal_type,
    COALESCE(fi.name, fl.custom_food_name) as food_name,
    fl.calories,
    fl.protein_g,
    fl.carbs_g,
    fl.fats_g
FROM users_user u
INNER JOIN nutrition_nutritionlog nl ON nl.user_id = u.id
INNER JOIN nutrition_foodlog fl ON fl.nutrition_log_id = nl.id
LEFT JOIN nutrition_fooditem fi ON fl.food_item_id = fi.id
WHERE u.id = 1  -- CHANGE THIS NUMBER
ORDER BY fl.consumed_time DESC;

-- 5. Get today's food for a specific user
SELECT 
    fl.consumed_time,
    fl.meal_type,
    COALESCE(fi.name, fl.custom_food_name) as food_name,
    fl.quantity_g,
    fl.calories,
    fl.protein_g,
    fl.carbs_g,
    fl.fats_g
FROM nutrition_foodlog fl
LEFT JOIN nutrition_fooditem fi ON fl.food_item_id = fi.id
INNER JOIN nutrition_nutritionlog nl ON fl.nutrition_log_id = nl.id
WHERE nl.user_id = 1  -- CHANGE THIS NUMBER
  AND nl.date = CURDATE()
ORDER BY fl.consumed_time DESC;

-- 6. Get user's most eaten foods
SELECT 
    COALESCE(fi.name, 'Custom Foods') as food_name,
    COUNT(*) as times_eaten,
    SUM(fl.calories) as total_calories,
    AVG(fl.calories) as avg_calories_per_serving
FROM nutrition_foodlog fl
LEFT JOIN nutrition_fooditem fi ON fl.food_item_id = fi.id
INNER JOIN nutrition_nutritionlog nl ON fl.nutrition_log_id = nl.id
WHERE nl.user_id = 1  -- CHANGE THIS NUMBER
GROUP BY fi.id, fi.name
ORDER BY times_eaten DESC
LIMIT 10;

-- 7. Get user's calorie intake by date (last 7 days)
SELECT 
    nl.date,
    nl.total_calories,
    nl.total_protein_g,
    nl.total_carbs_g,
    nl.total_fats_g
FROM nutrition_nutritionlog nl
WHERE nl.user_id = 1  -- CHANGE THIS NUMBER
  AND nl.date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
ORDER BY nl.date DESC;

-- 8. Get user's meals by meal type
SELECT 
    fl.meal_type,
    COUNT(*) as meal_count,
    SUM(fl.calories) as total_calories,
    AVG(fl.calories) as avg_calories
FROM nutrition_foodlog fl
INNER JOIN nutrition_nutritionlog nl ON fl.nutrition_log_id = nl.id
WHERE nl.user_id = 1  -- CHANGE THIS NUMBER
GROUP BY fl.meal_type
ORDER BY total_calories DESC;

-- 9. Get complete user profile with food summary
SELECT 
    u.email,
    u.first_name,
    u.last_name,
    u.role,
    COUNT(DISTINCT nl.date) as days_tracked,
    COUNT(fl.id) as total_food_logs,
    COALESCE(SUM(fl.calories), 0) as lifetime_calories,
    COALESCE(AVG(nl.total_calories), 0) as avg_daily_calories
FROM users_user u
LEFT JOIN nutrition_nutritionlog nl ON nl.user_id = u.id
LEFT JOIN nutrition_foodlog fl ON fl.nutrition_log_id = nl.id
WHERE u.id = 1  -- CHANGE THIS NUMBER
GROUP BY u.id, u.email, u.first_name, u.last_name, u.role;

-- =============================================================================
-- INSTRUCTIONS:
-- 1. First run query #1 to see all users and their IDs
-- 2. Replace "user_id = 1" with the actual user ID in other queries
-- 3. Run any query you need to view specific user data
-- =============================================================================
