@echo off
echo ========================================
echo Court Case Tracking System - Deployment
echo ========================================
echo.

cd /d "%~dp0"

echo Step 1: Cleaning previous build...
call mvn clean

echo.
echo Step 2: Building application...
call mvn package -DskipTests

if %ERRORLEVEL% NEQ 0 (
    echo Build failed! Please check errors above.
    pause
    exit /b 1
)

echo.
echo Step 3: Stopping Tomcat (if running)...
taskkill /F /IM java.exe 2>nul

echo.
echo Step 4: Removing old deployment...
if exist "C:\tomcat9\apache-tomcat-9.0.111\webapps\CourtCaseTrackingSystem" (
    rmdir /s /q "C:\tomcat9\apache-tomcat-9.0.111\webapps\CourtCaseTrackingSystem"
)
if exist "C:\tomcat9\apache-tomcat-9.0.111\webapps\CourtCaseTrackingSystem.war" (
    del "C:\tomcat9\apache-tomcat-9.0.111\webapps\CourtCaseTrackingSystem.war"
)

echo.
echo Step 5: Deploying new WAR file...
copy "target\CourtCaseTrackingSystem.war" "C:\tomcat9\apache-tomcat-9.0.111\webapps\" /Y

echo.
echo Step 6: Starting Tomcat...
start "Tomcat" "C:\tomcat9\apache-tomcat-9.0.111\bin\catalina.bat" run

echo.
echo ========================================
echo Deployment completed successfully!
echo ========================================
echo.
echo The application should be available at: http://localhost:8080/CourtCaseTrackingSystem
echo.
echo Database Setup:
echo 1. Run: "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p
echo 2. Execute: source database/COMPLETE-SETUP.sql
echo.
echo Login Credentials:
echo - Admin: admin / admin123
echo - Judge: judge1 / judge123
echo - Clerk: clerk1 / clerk123
echo - Lawyer: lawyer1 / lawyer123
echo - Citizen: citizen1 / citizen123
echo.
pause