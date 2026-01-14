"""
Quick script to check database contents
Run: python check_database.py
"""
import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'gymfit.settings')
django.setup()

from nutrition.models import FoodItem, FoodLog, NutritionLog
from users.models import User
from datetime import date, timedelta

print("\n" + "="*60)
print("GYMFIT DATABASE STATUS")
print("="*60)

# Food Items
print(f"\n📦 FOOD ITEMS: {FoodItem.objects.count()} total")
print("\nSample foods:")
for food in FoodItem.objects.all()[:10]:
    print(f"  • {food.name}: {food.calories} cal (P:{food.protein_g}g, C:{food.carbs_g}g, F:{food.fats_g}g)")

# Food Logs
print(f"\n📝 FOOD LOGS: {FoodLog.objects.count()} total entries")
recent_logs = FoodLog.objects.all().order_by('-consumed_time')[:10]
if recent_logs:
    print("\nRecent logs:")
    for log in recent_logs:
        food_name = log.food_item.name if log.food_item else "Custom food"
        print(f"  • {food_name}: {log.calories} cal - {log.meal_type} @ {log.consumed_time}")
else:
    print("  No logs yet")

# Nutrition Logs (Daily Totals)
print(f"\n📊 NUTRITION LOGS: {NutritionLog.objects.count()} days tracked")
recent_nutrition = NutritionLog.objects.all().order_by('-date')[:7]
if recent_nutrition:
    print("\nRecent daily totals:")
    for nl in recent_nutrition:
        print(f"  • {nl.date}: {nl.total_calories} cal (P:{nl.total_protein_g}g, C:{nl.total_carbs_g}g, F:{nl.total_fats_g}g)")
else:
    print("  No nutrition logs yet")

# Users
print(f"\n👥 USERS: {User.objects.count()} registered")
print("\n" + "="*60)
print("✅ Database is operational!")
print("="*60 + "\n")
