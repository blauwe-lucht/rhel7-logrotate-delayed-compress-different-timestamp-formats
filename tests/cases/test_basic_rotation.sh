#!/bin/bash
# Test: Basic log rotation functionality

source tests/helpers/assertions.sh
source tests/helpers/test_utils.sh

test_basic_rotation_non_empty_file() {
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "TEST: Basic Log Rotation with non-empty file"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # Arrange
    setup_test_env "basic_rotation_non_empty_file"
    create_test_log "app.log" 100

    # Act
    run_logrotate

    # Assert
    assert_file_not_exists "$TEST_LOG_DIR/app.log" "Old log file should have been removed"
    assert_file_exists "$TEST_LOG_DIR/app.log.1" "Rotated log should exist as app.log.1"
    assert_file_permissions "$TEST_LOG_DIR/app.log.1" "644" "Rotated log should have 644 permissions"
}

test_basic_rotation_empty_file() {
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "TEST: Basic Log Rotation with empty file"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # Arrange
    setup_test_env "basic_rotation_empty_file"
    create_test_log "app.log" 0

    # Act
    run_logrotate

    # Assert
    assert_file_not_exists "$TEST_LOG_DIR/app.log" "Old log file should have been removed"
    assert_file_exists "$TEST_LOG_DIR/app.log.1" "Rotated log should exist as app.log.1"
    assert_file_permissions "$TEST_LOG_DIR/app.log.1" "644" "Rotated log should have 644 permissions"
}

test_keep_7_logs() {
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "TEST: Basic Log Rotation after 8 rotates"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # Arrange
    setup_test_env "keep_7_logs"
    create_test_log "app.log" 100
    for i in {1..7}; do
        run_logrotate
        touch $TEST_LOG_DIR/app.log
    done

    # Act
    run_logrotate

    # Assert
    assert_file_exists "$TEST_LOG_DIR/app.log.1" "app.log.1 should exist"
    assert_file_exists "$TEST_LOG_DIR/app.log.2" "app.log.2 should exist"
    assert_file_exists "$TEST_LOG_DIR/app.log.3" "app.log.3 should exist"
    assert_file_exists "$TEST_LOG_DIR/app.log.4" "app.log.4 should exist"
    assert_file_exists "$TEST_LOG_DIR/app.log.5" "app.log.5 should exist"
    assert_file_exists "$TEST_LOG_DIR/app.log.6" "app.log.6 should exist"
    assert_file_exists "$TEST_LOG_DIR/app.log.7" "app.log.7 should exist"
    assert_file_not_exists "$TEST_LOG_DIR/app.log.8" "app.log.8 should not exist"
}

# Run the tests
test_basic_rotation_non_empty_file
test_basic_rotation_empty_file
test_keep_7_logs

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
