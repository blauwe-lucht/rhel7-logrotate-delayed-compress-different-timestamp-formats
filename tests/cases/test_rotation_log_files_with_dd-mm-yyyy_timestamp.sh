#!/bin/bash
# Test: Rotation of app-timestamped log files (dd-mm-yyyy format)
# Apps create files like: app-15-01-2025.log

source tests/helpers/assertions.sh
source tests/helpers/test_utils.sh

test_timestamp_dd_mm_yyyy_non_empty_file() {
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "TEST: Archive app-timestamped file (dd-mm-yyyy)"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # Arrange
    setup_test_env "timestamp_dd_mm_yyyy_non_empty_file"

    echo "Creating log in: $TEST_TIMESTAMPED_LOG_DIR"
    mkdir -p "$TEST_TIMESTAMPED_LOG_DIR"
    for i in $(seq 1 100); do
        echo "$(date '+%Y-%m-%d %H:%M:%S') - Log entry $i" >> "$TEST_TIMESTAMPED_LOG_DIR/app-01-01-2025.log"
    done

    # Act
    run_logrotate "2025-01-02"

    # Assert
    assert_file_exists "$TEST_TIMESTAMPED_LOG_DIR/app-01-01-2025.log" "app-01-01-2025.log should exist"
    assert_file_not_exists "$TEST_TIMESTAMPED_LOG_DIR/app-01-01-2025.log.1" "app-01-01-2025.log.1 should not exist"
    assert_file_not_exists "$TEST_TIMESTAMPED_LOG_DIR/archive/app-01-01-2025.log.gz" "app-01-01-2025.log.gz should not exist"
}

test_timestamp_dd_mm_yyyy_empty_file() {
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "TEST: Archive empty app-timestamped file (dd-mm-yyyy)"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # Arrange
    setup_test_env "timestamp_dd_mm_yyyy_empty_file"

    echo "Creating log in: $TEST_TIMESTAMPED_LOG_DIR"
    mkdir -p "$TEST_TIMESTAMPED_LOG_DIR"
    touch "$TEST_TIMESTAMPED_LOG_DIR/app-01-01-2025.log"

    # Act
    run_logrotate "2025-01-02"

    # Assert
    assert_file_exists "$TEST_TIMESTAMPED_LOG_DIR/app-01-01-2025.log" "app-01-01-2025.log should exist"
    assert_file_not_exists "$TEST_TIMESTAMPED_LOG_DIR/app-01-01-2025.log.1" "app-01-01-2025.log.1 should not exist"
    assert_file_not_exists "$TEST_TIMESTAMPED_LOG_DIR/archive/app-01-01-2025.log.gz" "app-01-01-2025.log.gz should not exist"
}

# Run the test
test_timestamp_dd_mm_yyyy_non_empty_file
test_timestamp_dd_mm_yyyy_empty_file

# Print summary and cleanup only on success
if print_summary; then
    teardown_test_env
    exit 0
else
    echo ""
    echo "Test artifacts preserved for inspection at:"
    echo "  $TEST_LOG_DIR"
    echo "  $TEST_ARCHIVE_DIR"
    exit 1
fi
