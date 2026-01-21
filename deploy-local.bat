@echo off
REM Local deployment script for Windows testing

echo ==========================================
echo Deploying Highlight Video Creator Locally
echo ==========================================

REM Check if Docker is running
docker info >nul 2>&1
if errorlevel 1 (
    echo Error: Docker is not running. Please start Docker and try again.
    exit /b 1
)

REM Check if .env file exists
if not exist .env (
    echo No .env file found!
    if exist env.local.example (
        echo Copying env.local.example to .env...
        copy env.local.example .env
        echo.
        echo IMPORTANT: You must set FLASK_SECRET in .env before deployment!
        echo Generate one with: python generate-secret-key.py
        echo.
        exit /b 1
    ) else (
        echo Error: env.local.example not found!
        exit /b 1
    )
)

REM Check if FLASK_SECRET is set (simple check for non-empty value)
findstr /R "^FLASK_SECRET=..*" .env >nul 2>&1
if errorlevel 1 (
    echo.
    echo ERROR: FLASK_SECRET is not set in .env file!
    echo Generate a secure key with: python generate-secret-key.py
    echo Then add it to your .env file
    echo.
    exit /b 1
)

REM Create required directories
echo Creating required directories...
if not exist data mkdir data
if not exist video_clips mkdir video_clips
if not exist logs mkdir logs

REM Stop and remove existing container
echo Stopping existing container...
docker-compose down

REM Build and start the container
echo Building and starting container...
docker-compose up --build -d

REM Wait for health check
echo Waiting for application to be healthy...
timeout /t 10 /nobreak >nul

REM Show container status
docker-compose ps

echo.
echo ==========================================
echo Deployment complete!
echo Application should be available at: http://localhost:5000
echo ==========================================
echo.
echo Useful commands:
echo   - View logs: docker-compose logs -f
echo   - Stop app: docker-compose down
echo   - Restart: docker-compose restart
echo.
