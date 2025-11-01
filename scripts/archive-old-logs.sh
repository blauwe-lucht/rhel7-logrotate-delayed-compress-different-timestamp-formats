#!/bin/bash
# Postrotate script to compress and move old logs to archive
# Usage: archive-old-logs.sh <log_dir> <keep_count> <max_archive>

set -euo pipefail

echo "Running archive-old-logs.sh..."

LOG_DIR="$1"
KEEP_COUNT="$2"
MAX_ARCHIVE="$3"
ARCHIVE_DIR="${LOG_DIR}/archive"

# Ensure archive directory exists
mkdir -p "$ARCHIVE_DIR"

cd "$LOG_DIR" || exit 1

# Date pattern for logrotate-timestamped files (YYYY-MM-DD)
date_pattern="[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]"

# Find all rotated logs with date extension (e.g., app.log-2025-01-01)
for log_pattern in *.log-${date_pattern}; do
    [ -e "$log_pattern" ] || continue

    # Get base name (without date suffix)
    base_name="${log_pattern%.log-*}"

    # Find all dated versions of this log (sorted newest first)
    rotated_files=($(ls -1t "${base_name}".log-${date_pattern} 2>/dev/null))

    # If we have more than KEEP_COUNT files, move oldest to archive
    total=${#rotated_files[@]}
    if [ "$total" -gt "$KEEP_COUNT" ]; then
        # Archive files beyond KEEP_COUNT (oldest at end of array)
        for ((i=KEEP_COUNT; i<total; i++)); do
            old_file="${rotated_files[$i]}"

            # Compress and move to archive
            gzip -c "$old_file" > "$ARCHIVE_DIR/${old_file}.gz"
            rm -f "$old_file"
        done
    fi
done

# Clean up old files in archive if MAX_ARCHIVE is set
if [ -n "$MAX_ARCHIVE" ] && [ "$MAX_ARCHIVE" -gt 0 ]; then
    cd "$ARCHIVE_DIR" || exit 0

    # Find all compressed log files, grouped by base name
    for archive_pattern in *.log-${date_pattern}.gz; do
        [ -e "$archive_pattern" ] || continue

        # Get base name (without date and .gz)
        base_name="${archive_pattern%.log-*}"

        # Find all archived versions of this log (sorted newest first)
        archived_files=($(ls -1t "${base_name}".log-${date_pattern}.gz 2>/dev/null))

        total_archived=${#archived_files[@]}

        # Delete oldest files if we exceed MAX_ARCHIVE
        if [ "$total_archived" -gt "$MAX_ARCHIVE" ]; then
            for ((i=MAX_ARCHIVE; i<total_archived; i++)); do
                rm -f "${archived_files[$i]}"
            done
        fi
    done
fi
