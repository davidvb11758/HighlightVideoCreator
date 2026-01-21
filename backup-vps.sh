#!/bin/bash
# Backup script for Highlight Video Creator on VPS
# This script creates timestamped backups of data and video clips

# Configuration
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="${HOME}/backups/highlightcreator"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_NAME="highlightcreator_backup_${TIMESTAMP}"
RETENTION_DAYS=30  # Keep backups for 30 days

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "=========================================="
echo "Highlight Video Creator Backup Script"
echo "=========================================="

# Create backup directory if it doesn't exist
mkdir -p "${BACKUP_DIR}"

# Check if source directories exist
if [ ! -d "${APP_DIR}/data" ] && [ ! -d "${APP_DIR}/video_clips" ]; then
    echo -e "${RED}Error: No data or video_clips directories found!${NC}"
    exit 1
fi

# Calculate sizes
DATA_SIZE=$(du -sh "${APP_DIR}/data" 2>/dev/null | cut -f1)
CLIPS_SIZE=$(du -sh "${APP_DIR}/video_clips" 2>/dev/null | cut -f1)

echo "Data directory size: ${DATA_SIZE:-0}"
echo "Video clips size: ${CLIPS_SIZE:-0}"
echo "Backup location: ${BACKUP_DIR}/${BACKUP_NAME}.tar.gz"
echo ""

# Create backup
echo "Creating backup..."
cd "${APP_DIR}" || exit 1

# Create compressed archive
tar -czf "${BACKUP_DIR}/${BACKUP_NAME}.tar.gz" \
    --exclude='data/*.log' \
    --exclude='data/logs/*' \
    data/ \
    video_clips/ \
    2>/dev/null

# Check if backup was successful
if [ $? -eq 0 ]; then
    BACKUP_SIZE=$(du -sh "${BACKUP_DIR}/${BACKUP_NAME}.tar.gz" | cut -f1)
    echo -e "${GREEN}✓ Backup created successfully!${NC}"
    echo "Backup size: ${BACKUP_SIZE}"
    echo "Location: ${BACKUP_DIR}/${BACKUP_NAME}.tar.gz"
else
    echo -e "${RED}✗ Backup failed!${NC}"
    exit 1
fi

# Remove old backups
echo ""
echo "Cleaning old backups (older than ${RETENTION_DAYS} days)..."
find "${BACKUP_DIR}" -name "highlightcreator_backup_*.tar.gz" -mtime +${RETENTION_DAYS} -delete

REMAINING_BACKUPS=$(find "${BACKUP_DIR}" -name "highlightcreator_backup_*.tar.gz" | wc -l)
echo "Remaining backups: ${REMAINING_BACKUPS}"

# Show disk usage
echo ""
echo "Disk usage:"
df -h "${BACKUP_DIR}" | tail -1

echo ""
echo "=========================================="
echo "Backup Complete!"
echo "=========================================="

# Optional: Send notification (uncomment and configure if needed)
# curl -X POST "https://your-notification-service.com/notify" \
#   -d "message=Highlight Creator backup completed: ${BACKUP_NAME}"
