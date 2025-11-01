#!/bin/bash
# Test: Rotation of logfiles without timestamp functionality

source tests/helpers/assertions.sh
source tests/helpers/test_utils.sh

test_no_timestamp_non_empty_file() {
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "TEST: Rotation of logfiles without timestamp with non-empty file"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # Arrange
    setup_test_env "no_timestamp_non_empty_file"
    create_test_log "app.log" 100

    # Act
    run_logrotate 2025-01-02

    # Assert
    assert_file_not_exists "$TEST_LOG_DIR/app.log" "Old log file should have been removed"
    assert_file_exists "$TEST_LOG_DIR/app.log-2025-01-01" "Rotated log should exist as app.log-2025-01-01"
    assert_file_permissions "$TEST_LOG_DIR/app.log-2025-01-01" "644" "Rotated log should have 644 permissions"
}

test_no_timestamp_empty_file() {
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "TEST: Rotation of logfiles without timestamp with empty file"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # Arrange
    setup_test_env "no_timestamp_empty_file"
    create_test_log "app.log" 0

    # Act
    run_logrotate 2025-01-02

    # Assert
    assert_file_not_exists "$TEST_LOG_DIR/app.log" "Old log file should have been removed"
    assert_file_exists "$TEST_LOG_DIR/app.log-2025-01-01" "Rotated log should exist as app.log-2025-01-01"
    assert_file_permissions "$TEST_LOG_DIR/app.log-2025-01-01" "644" "Rotated log should have 644 permissions"
}

test_keep_2_plaintext_logs() {
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "TEST: Rotation of logfiles without timestamp after 3 rotates"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # Arrange
    setup_test_env "keep_2_plaintext_logs"
    create_test_log "app.log" 100
    run_logrotate 2025-01-02
    touch $TEST_LOG_DIR/app.log
    run_logrotate 2025-01-03
    touch $TEST_LOG_DIR/app.log

    # Act
    run_logrotate 2025-01-04

    # Assert
    assert_file_not_exists "$TEST_LOG_DIR/app.log-2025-01-01" "app.log-2025-01-01 should not exist"
    assert_file_exists "$TEST_LOG_DIR/app.log-2025-01-02" "app.log-2025-01-02 should exist"
    assert_file_exists "$TEST_LOG_DIR/app.log-2025-01-03" "app.log-2025-01-03 should exist"
    assert_file_exists "$TEST_ARCHIVE_DIR/app.log-2025-01-01.gz" "app.log-2025-01-01.gz should exist"
}

# Run the tests
test_no_timestamp_non_empty_file
test_no_timestamp_empty_file
test_keep_2_plaintext_logs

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
