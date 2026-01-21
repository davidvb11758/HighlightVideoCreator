#!/bin/bash
# Local deployment script for testing

echo "=========================================="
echo "Deploying Highlight Video Creator Locally"
echo "=========================================="

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "Error: Docker is not running. Please start Docker and try again."
    exit 1
fi

# Check if .env file exists
if [ ! -f .env ]; then
    echo "No .env file found!"
    if [ -f env.local.example ]; then
        echo "Copying env.local.example to .env..."
        cp env.local.example .env
        echo ""
        echo "IMPORTANT: You must set FLASK_SECRET in .env before deployment!"
        echo "Generate one with: python generate-secret-key.py"
        echo ""
        exit 1
    else
        echo "Error: env.local.example not found!"
        exit 1
    fi
fi

# Check if FLASK_SECRET is set
if ! grep -q "^FLASK_SECRET=..*" .env 2>/dev/null; then
    echo ""
    echo "ERROR: FLASK_SECRET is not set in .env file!"
    echo "Generate a secure key with: python generate-secret-key.py"
    echo "Then add it to your .env file"
    echo ""
    exit 1
fi

# Create required directories
echo "Creating required directories..."
mkdir -p data video_clips logs

# Stop and remove existing container
echo "Stopping existing container..."
docker-compose down

# Build and start the container
echo "Building and starting container..."
docker-compose up --build -d

# Wait for health check
echo "Waiting for application to be healthy..."
sleep 10

# Show container status
docker-compose ps

echo ""
echo "=========================================="
echo "Deployment complete!"
echo "Application should be available at: http://localhost:5000"
echo "=========================================="
echo ""
echo "Useful commands:"
echo "  - View logs: docker-compose logs -f"
echo "  - Stop app: docker-compose down"
echo "  - Restart: docker-compose restart"
echo ""
