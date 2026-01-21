#!/bin/bash
# VPS deployment script for AlmaLinux/InMotion hosting

echo "=========================================="
echo "Deploying Highlight Video Creator on VPS"
echo "=========================================="

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "Error: Docker is not running. Please start Docker and try again."
    exit 1
fi

# Check if .env file exists
if [ ! -f .env ]; then
    echo "No .env file found!"
    if [ -f env.vps.example ]; then
        echo "Copying env.vps.example to .env..."
        cp env.vps.example .env
        echo ""
        echo "IMPORTANT: You must set FLASK_SECRET in .env before deployment!"
        echo "Generate one with: python generate-secret-key.py"
        echo ""
        exit 1
    else
        echo "Error: env.vps.example not found!"
        exit 1
    fi
fi

# Check if FLASK_SECRET is set and not empty
if ! grep -q "^FLASK_SECRET=..*" .env 2>/dev/null; then
    echo ""
    echo "ERROR: FLASK_SECRET is not set in .env file!"
    echo "This is REQUIRED for deployment."
    echo "Generate a secure key with: python generate-secret-key.py"
    echo "Then add it to your .env file"
    echo ""
    exit 1
fi

# Create required directories with proper permissions
echo "Creating required directories..."
mkdir -p data video_clips logs
chmod 755 data video_clips logs

# Stop and remove existing container
echo "Stopping existing container..."
docker-compose down

# Pull latest changes (if using git)
if [ -d .git ]; then
    echo "Pulling latest changes from git..."
    git pull
fi

# Build and start the container
echo "Building and starting container..."
docker-compose up --build -d

# Wait for health check
echo "Waiting for application to be healthy..."
sleep 15

# Show container status
docker-compose ps

# Display container logs
echo ""
echo "Recent logs:"
docker-compose logs --tail=20

echo ""
echo "=========================================="
echo "VPS Deployment complete!"
echo "=========================================="
echo ""
echo "Useful commands:"
echo "  - View logs: docker-compose logs -f"
echo "  - Stop app: docker-compose down"
echo "  - Restart: docker-compose restart"
echo "  - Check status: docker-compose ps"
echo ""
echo "Don't forget to:"
echo "  1. Verify FLASK_SECRET is set to a secure random value in .env"
echo "  2. Configure firewall to allow traffic on your chosen port"
echo "  3. Set up reverse proxy (nginx/apache) if needed"
echo "  4. Configure SSL/TLS certificates for HTTPS"
echo "  5. Set up automated backups for ./data and ./video_clips"
echo ""
