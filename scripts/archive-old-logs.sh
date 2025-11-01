#!/bin/bash
# Postrotate script to compress and move old logs to archive
# Usage: archive-old-logs.sh <log_dir> <keep_count> <max_archive>

set -euo pipefail

LOG_DIR="$1"
KEEP_COUNT="$2"
MAX_ARCHIVE="${3:-}"  # Optional: max files to keep in archive
ARCHIVE_DIR="${LOG_DIR}/archive"

# Ensure archive directory exists
mkdir -p "$ARCHIVE_DIR"

# Find all rotated logs with date extension (e.g., app.log-2025-01-01)
# Sort them by date (oldest first)
cd "$LOG_DIR" || exit 1

for log_pattern in *.log-[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]; do
    [ -e "$log_pattern" ] || continue  # Handle case where no files match

    # Get base name (without date)
    base_name="${log_pattern%-[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]}"

    # Find all dated versions of this log
    rotated_files=($(ls -1 "${base_name}"-[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9] 2>/dev/null | sort -r))

    # If we have more than KEEP_COUNT files, move oldest to archive
    total=${#rotated_files[@]}
    if [ "$total" -gt "$KEEP_COUNT" ]; then
        # Calculate how many to archive
        to_archive=$((total - KEEP_COUNT))

        # Get the files to archive (oldest ones, at the end of reversed sorted array)
        for ((i=total-1; i>=total-to_archive; i--)); do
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
    for archive_pattern in *.log-[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].gz; do
        [ -e "$archive_pattern" ] || continue  # Handle case where no files match

        # Get base name (without date and .gz)
        base_name="${archive_pattern%.log-[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].gz}"

        # Find all archived versions of this log (sorted newest first)
        archived_files=($(ls -1 "${base_name}".log-[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].gz 2>/dev/null | sort -r))

        total_archived=${#archived_files[@]}

        # Delete oldest files if we exceed MAX_ARCHIVE
        if [ "$total_archived" -gt "$MAX_ARCHIVE" ]; then
            for ((i=MAX_ARCHIVE; i<total_archived; i++)); do
                rm -f "${archived_files[$i]}"
            done
        fi
    done
fi
