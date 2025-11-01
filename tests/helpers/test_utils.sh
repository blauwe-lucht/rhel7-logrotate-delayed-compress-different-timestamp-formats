#!/bin/bash
# Test utilities for logrotate TDD

# Test directories - will be set by setup_test_env based on test name
TEST_BASE_DIR=""
TEST_LOG_DIR=""
TEST_TIMESTAMPED_LOG_DIR=""
TEST_ARCHIVE_DIR=""
TEST_STATE_FILE=""
TEST_NAME=""

# Setup test environment
setup_test_env() {
    local test_name="${1:-default}"
    TEST_NAME="$test_name"

    # Create directories named after the test
    TEST_BASE_DIR="/tmp/logrotate_test_${test_name}"
    TEST_LOG_DIR="${TEST_BASE_DIR}/logs"
    TEST_TIMESTAMPED_LOG_DIR="${TEST_LOG_DIR}/timestamped"
    TEST_ARCHIVE_DIR="${TEST_LOG_DIR}/archive"
    TEST_STATE_FILE="${TEST_BASE_DIR}/state"

    echo "Setting up test environment..."

    # Clean up previous run of this specific test
    teardown_test_env 2>/dev/null || true

    # Create test directories
    mkdir -p "$TEST_LOG_DIR"
    mkdir -p "$TEST_TIMESTAMPED_LOG_DIR"
    mkdir -p "$TEST_ARCHIVE_DIR"

    # Create empty state file
    touch "$TEST_STATE_FILE"

    echo "Test environment ready:"
    echo "  Log dir: $TEST_LOG_DIR"
    echo "  Archive dir: $TEST_ARCHIVE_DIR"
    echo ""
}

# Teardown test environment
teardown_test_env() {
    if [ -n "$TEST_BASE_DIR" ] && [ -d "$TEST_BASE_DIR" ]; then
        rm -rf "$TEST_BASE_DIR"
    fi
}

# Create a test log file with content
create_test_log() {
    local filename="$1"
    local num_lines="${2:-100}"

    local filepath="$TEST_LOG_DIR/$filename"

    touch $filepath
    for i in $(seq 1 "$num_lines"); do
        echo "$(date '+%Y-%m-%d %H:%M:%S') - Log entry $i" >> "$filepath"
    done

    echo "Created test log: $filepath ($num_lines lines)"
}

# Create multiple test logs
create_test_logs() {
    local base_name="$1"
    local count="${2:-5}"
    local lines_per_file="${3:-50}"

    for i in $(seq 1 "$count"); do
        create_test_log "${base_name}${i}.log" "$lines_per_file"
    done
}

# Run logrotate with test config template
run_logrotate() {
    local config_template="/workspace/logrotate-demo.conf.template"
    local fake_date="${1:-}"  # Optional: date to fake (e.g., "2025-11-01")
    local force="${2:-true}"

    # Create config from template, substituting __TEST_NAME__ with the test name from setup
    local root_config="/tmp/logrotate_config_${TEST_NAME}.conf"
    sed "s/__TEST_NAME__/${TEST_NAME}/g" "$config_template" > "$root_config"
    chown root:root "$root_config"

    local force_flag=""
    if [ "$force" = "true" ]; then
        force_flag="-f"
    fi

    # Build logrotate command
    local cmd="logrotate $force_flag -v -s $TEST_STATE_FILE $root_config"

    # Run with faketime if date specified
    if [ -n "$fake_date" ]; then
        if ! command -v faketime &> /dev/null; then
            echo "ERROR: faketime not installed. Install with: yum install libfaketime"
            return 1
        fi
        cmd="faketime '$fake_date' $cmd"
    fi

    # Run logrotate
    eval $cmd
    local exit_code=$?

    # Cleanup temp config
    rm -f "$root_config"

    if [ $exit_code -ne 0 ]; then
        echo "Warning: logrotate exited with code $exit_code"
    fi

    return $exit_code
}

# Simulate time passing by modifying file timestamps
age_file() {
    local file="$1"
    local days_ago="$2"

    if [ -f "$file" ]; then
        touch -d "$days_ago days ago" "$file"
    fi
}

# List files in test directories (for debugging)
list_test_files() {
    echo "Files in test directories:"
    echo ""
    echo "Log directory ($TEST_LOG_DIR):"
    ls -lh "$TEST_LOG_DIR" 2>/dev/null || echo "  (empty)"
    echo ""
    echo "Archive directory ($TEST_ARCHIVE_DIR):"
    ls -lh "$TEST_ARCHIVE_DIR" 2>/dev/null || echo "  (empty)"
    echo ""
}

# Get file size in bytes
get_file_size() {
    local file="$1"
    if [ -f "$file" ]; then
        stat -c '%s' "$file"
    else
        echo "0"
    fi
}

# Create a large test file (for size-based rotation testing)
create_large_test_log() {
    local filename="$1"
    local size_mb="${2:-10}"

    local filepath="$TEST_LOG_DIR/$filename"

    # Create file of specified size
    dd if=/dev/zero of="$filepath" bs=1M count="$size_mb" 2>/dev/null

    echo "Created large test log: $filepath (${size_mb}MB)"
}
