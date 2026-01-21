#!/bin/bash
# Restore script for Highlight Video Creator on VPS
# This script restores data from a backup file

# Configuration
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="${HOME}/backups/highlightcreator"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "=========================================="
echo "Highlight Video Creator Restore Script"
echo "=========================================="

# Check if backup directory exists
if [ ! -d "${BACKUP_DIR}" ]; then
    echo -e "${RED}Error: Backup directory not found: ${BACKUP_DIR}${NC}"
    exit 1
fi

# List available backups
echo "Available backups:"
echo ""
BACKUPS=($(find "${BACKUP_DIR}" -name "highlightcreator_backup_*.tar.gz" -type f | sort -r))

if [ ${#BACKUPS[@]} -eq 0 ]; then
    echo -e "${RED}No backups found in ${BACKUP_DIR}${NC}"
    exit 1
fi

# Display backups with numbers
for i in "${!BACKUPS[@]}"; do
    BACKUP_FILE="${BACKUPS[$i]}"
    BACKUP_NAME=$(basename "${BACKUP_FILE}")
    BACKUP_DATE=$(echo "${BACKUP_NAME}" | sed 's/highlightcreator_backup_\([0-9]\{8\}\)_\([0-9]\{6\}\).*/\1 \2/')
    BACKUP_SIZE=$(du -sh "${BACKUP_FILE}" | cut -f1)
    echo "$((i+1)). ${BACKUP_NAME} (${BACKUP_SIZE}) - ${BACKUP_DATE}"
done

echo ""
read -p "Enter backup number to restore (or 'q' to quit): " BACKUP_CHOICE

# Handle quit
if [ "${BACKUP_CHOICE}" = "q" ] || [ "${BACKUP_CHOICE}" = "Q" ]; then
    echo "Restore cancelled."
    exit 0
fi

# Validate input
if ! [[ "${BACKUP_CHOICE}" =~ ^[0-9]+$ ]] || [ "${BACKUP_CHOICE}" -lt 1 ] || [ "${BACKUP_CHOICE}" -gt ${#BACKUPS[@]} ]; then
    echo -e "${RED}Invalid selection!${NC}"
    exit 1
fi

# Get selected backup
SELECTED_BACKUP="${BACKUPS[$((BACKUP_CHOICE-1))]}"
echo ""
echo "Selected backup: $(basename "${SELECTED_BACKUP}")"

# Warning and confirmation
echo ""
echo -e "${YELLOW}WARNING: This will replace the current data and video_clips directories!${NC}"
echo "Current data will be backed up before restoration."
read -p "Are you sure you want to continue? (yes/no): " CONFIRM

if [ "${CONFIRM}" != "yes" ]; then
    echo "Restore cancelled."
    exit 0
fi

# Stop the application
echo ""
echo "Stopping application..."
cd "${APP_DIR}"
docker-compose down

# Backup current data before restore
CURRENT_BACKUP="${BACKUP_DIR}/pre-restore-backup_$(date +%Y%m%d_%H%M%S).tar.gz"
echo ""
echo "Backing up current data to: ${CURRENT_BACKUP}"
tar -czf "${CURRENT_BACKUP}" data/ video_clips/ 2>/dev/null

# Remove existing directories
echo ""
echo "Removing current data directories..."
rm -rf data/ video_clips/

# Extract backup
echo ""
echo "Restoring from backup..."
tar -xzf "${SELECTED_BACKUP}" -C "${APP_DIR}"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Backup restored successfully!${NC}"
else
    echo -e "${RED}✗ Restore failed!${NC}"
    echo "Attempting to restore from pre-restore backup..."
    tar -xzf "${CURRENT_BACKUP}" -C "${APP_DIR}"
    exit 1
fi

# Set proper permissions
echo ""
echo "Setting permissions..."
chmod -R 755 data/ video_clips/

# Restart application
echo ""
echo "Starting application..."
docker-compose up -d

# Wait for startup
echo "Waiting for application to start..."
sleep 10

# Check status
docker-compose ps

echo ""
echo "=========================================="
echo "Restore Complete!"
echo "=========================================="
echo ""
echo "Pre-restore backup saved to: ${CURRENT_BACKUP}"
echo "You can delete this if the restore was successful."
echo ""
echo "Check application logs: docker-compose logs -f"
