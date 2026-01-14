# MySQL Setup for GymFit Backend

## Step 1: Install MySQL

### Download MySQL:
1. Go to: https://dev.mysql.com/downloads/installer/
2. Download "MySQL Installer for Windows"
3. Choose "mysql-installer-community-8.0.xx.msi"

### Installation:
1. Run the installer
2. Choose "Developer Default" setup type
3. Click "Execute" to install components
4. Configure MySQL Server:
   - Config Type: Development Computer
   - Port: 3306
   - Root Password: **Set a password** (remember this!)
   - Windows Service: Yes
5. Complete installation

## Step 2: Create Database

Open MySQL Command Line Client or MySQL Workbench and run:

```sql
CREATE DATABASE gymfit_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

## Step 3: Configure Environment Variables

Create a `.env` file in `gymfit-backend/` with:

```env
DB_NAME=gymfit_db
DB_USER=root
DB_PASSWORD=your_mysql_password_here
DB_HOST=localhost
DB_PORT=3306
```

## Step 4: Install Python MySQL Client

Run in terminal:

```bash
cd "C:\GYM PROJECT\gymfit-backend"
pip install mysqlclient
```

If that fails, try:

```bash
pip install pymysql
```

Then add to `gymfit/settings.py` at the top:

```python
import pymysql
pymysql.install_as_MySQLdb()
```

## Step 5: Run Migrations

```bash
cd "C:\GYM PROJECT\gymfit-backend"
python manage.py makemigrations
python manage.py migrate
```

## Step 6: Populate Food Database

```bash
python manage.py shell -c "from nutrition.populate_foods import populate_foods; populate_foods()"
```

## Step 7: Create Superuser (Admin)

```bash
python manage.py createsuperuser
```

Follow prompts to create admin account.

## Step 8: Start Server

```bash
python manage.py runserver
```

## Verify Database

Check tables were created:

```sql
USE gymfit_db;
SHOW TABLES;
```

You should see tables like:
- nutrition_fooditem
- nutrition_foodlog
- nutrition_nutritionlog
- users_user
- workouts_workoutplan
- etc.

## Troubleshooting

### Error: "No module named 'MySQLdb'"
Install: `pip install mysqlclient` or use pymysql (see Step 4)

### Error: "Access denied for user"
Check your DB_PASSWORD in .env file matches MySQL root password

### Error: "Can't connect to MySQL server"
Make sure MySQL service is running in Windows Services

### Error: "Unknown database 'gymfit_db'"
Run the CREATE DATABASE command in Step 2
