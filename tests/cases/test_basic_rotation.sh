#!/bin/bash
# Test: Basic log rotation functionality

source tests/helpers/assertions.sh
source tests/helpers/test_utils.sh

test_basic_rotation() {
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "TEST: Basic Log Rotation"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # ARRANGE: Setup test environment and create a log file
    setup_test_env
    create_test_log "app.log" 100

    # ACT: Run logrotate with our production config
    run_logrotate "/workspace/logrotate-demo.conf" "true"

    # ASSERT: Verify rotation happened correctly
    assert_file_exists "$TEST_LOG_DIR/app.log" "New log file should be created"
    assert_file_exists "$TEST_LOG_DIR/app.log.1" "Rotated log should exist as app.log.1"
    assert_file_permissions "$TEST_LOG_DIR/app.log" "644" "New log should have 644 permissions"

    # Cleanup
    teardown_test_env
}

# Run the test
test_basic_rotation
print_summary
