#!/bin/bash
# Test: Basic log rotation functionality

source tests/helpers/assertions.sh
source tests/helpers/test_utils.sh

test_basic_rotation_non_empty_file() {
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "TEST: Basic Log Rotation with non-empty file"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # ARRANGE: Setup test environment and create a log file
    setup_test_env "basic_rotation_non_empty_file"
    create_test_log "app.log" 100

    # ACT: Run logrotate with our production config
    run_logrotate

    # ASSERT: Verify rotation happened correctly
    assert_file_not_exists "$TEST_LOG_DIR/app.log" "Old log file should have been removed"
    assert_file_exists "$TEST_LOG_DIR/app.log.1" "Rotated log should exist as app.log.1"
    assert_file_permissions "$TEST_LOG_DIR/app.log.1" "644" "Rotated log should have 644 permissions"
}

test_basic_rotation_empty_file() {
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "TEST: Basic Log Rotation with empty file"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # ARRANGE: Setup test environment and create a log file
    setup_test_env "basic_rotation_empty_file"
    create_test_log "app.log" 0

    # ACT: Run logrotate with our production config
    run_logrotate

    # ASSERT: Verify rotation happened correctly
    assert_file_not_exists "$TEST_LOG_DIR/app.log" "Old log file should have been removed"
    assert_file_exists "$TEST_LOG_DIR/app.log.1" "Rotated log should exist as app.log.1"
    assert_file_permissions "$TEST_LOG_DIR/app.log.1" "644" "Rotated log should have 644 permissions"
}

# test_keep_7_logs() {
#     echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
#     echo "TEST: Basic Log Rotation"
#     echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

#     # ARRANGE: Setup test environment and create a log file
#     setup_test_env "keep_7_logs"
#     create_test_log "app.log" 100

#     # ACT: Run logrotate with our production config
#     run_logrotate

#     # ASSERT: Verify rotation happened correctly
#     assert_file_not_exists "$TEST_LOG_DIR/app.log" "Old log file should have been removed"
#     assert_file_exists "$TEST_LOG_DIR/app.log.1" "Rotated log should exist as app.log.1"
#     assert_file_permissions "$TEST_LOG_DIR/app.log.1" "644" "Rotated log should have 644 permissions"
# }

# Run the tests
test_basic_rotation_non_empty_file
test_basic_rotation_empty_file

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
