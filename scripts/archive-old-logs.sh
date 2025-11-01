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

# Track processed base names to avoid duplication
declare -a processed_bases
declare -a processed_archive_bases

process_logs_with_timestamp_format() {
    local date_pattern=$1

    # Find all files with this date pattern
    for log_file in *${date_pattern}*; do
        [ -e "$log_file" ] || continue

        # Extract base name by removing the date pattern using regex
        # This works for both: app.log-2025-01-01 and app-01-01-2025.log
        if [[ "$log_file" =~ ^(.*)${date_pattern}(.*)$ ]]; then
            base_prefix="${BASH_REMATCH[1]}"
            base_suffix="${BASH_REMATCH[2]}"
            base_name="${base_prefix}${base_suffix}"
        else
            continue
        fi

        # Skip if we've already processed this base name
        [[ " ${processed_bases[@]:-} " =~ " ${base_name} " ]] && continue
        processed_bases+=("$base_name")

        # Find all dated versions of this log (sorted newest first)
        rotated_files=($(ls -1t ${base_prefix}${date_pattern}${base_suffix} 2>/dev/null))

        # If we have more than KEEP_COUNT files, archive oldest
        total=${#rotated_files[@]}
        if [ "$total" -gt "$KEEP_COUNT" ]; then
            # Archive files beyond KEEP_COUNT (oldest at end of array)
            for ((i=KEEP_COUNT; i<total; i++)); do
                old_file="${rotated_files[$i]}"
                echo "Compressing $old_file to archive/${old_file}.gz"
                gzip -c "$old_file" > "$ARCHIVE_DIR/${old_file}.gz"
                rm -f "$old_file"
            done
        fi
    done

    # Clean up old files in archive if MAX_ARCHIVE is set
    if [ -n "$MAX_ARCHIVE" ] && [ "$MAX_ARCHIVE" -gt 0 ]; then
        cd "$ARCHIVE_DIR" || exit 0

        # Find all compressed files with this pattern
        for archive_file in *${date_pattern}*.gz; do
            [ -e "$archive_file" ] || continue

            # Extract base name from archived file
            archive_file_no_gz="${archive_file%.gz}"
            if [[ "$archive_file_no_gz" =~ ^(.*)${date_pattern}(.*)$ ]]; then
                base_prefix="${BASH_REMATCH[1]}"
                base_suffix="${BASH_REMATCH[2]}"
            else
                continue
            fi

            # Skip if already processed
            local archive_key="${base_prefix}${base_suffix}"
            [[ " ${processed_archive_bases[@]:-} " =~ " ${archive_key} " ]] && continue
            processed_archive_bases+=("$archive_key")

            # Find all archived versions (sorted newest first)
            archived_files=($(ls -1t ${base_prefix}${date_pattern}${base_suffix}.gz 2>/dev/null))
            total_archived=${#archived_files[@]}

            # Delete oldest files if we exceed MAX_ARCHIVE
            if [ "$total_archived" -gt "$MAX_ARCHIVE" ]; then
                for ((i=MAX_ARCHIVE; i<total_archived; i++)); do
                    echo "Deleting ${archived_files[$i]}"
                    rm -f "${archived_files[$i]}"
                done
            fi
        done

        cd "$LOG_DIR" || exit 1
    fi
}

# Process both date formats
# YYYY-MM-DD (logrotate format)
process_logs_with_timestamp_format "[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]"

# DD-MM-YYYY (app-timestamped format)
process_logs_with_timestamp_format "[0-9][0-9]-[0-9][0-9]-[0-9][0-9][0-9][0-9]"
