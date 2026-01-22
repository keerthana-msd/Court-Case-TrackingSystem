@echo off
echo ========================================
echo Court Case Tracking System - Build Only
echo ========================================
echo.

cd /d "%~dp0\.."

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
echo ========================================
echo Build completed successfully!
echo ========================================
echo.
echo WAR file location: target\CourtCaseTrackingSystem.war
echo.
echo Manual deployment steps:
echo 1. Stop Tomcat service
echo 2. Copy WAR file to Tomcat webapps directory
echo 3. Start Tomcat service
echo 4. Access: http://localhost:8080/CourtCaseTrackingSystem
echo.
pause