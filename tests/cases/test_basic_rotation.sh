#!/bin/bash
# Test: Basic log rotation functionality

source tests/helpers/assertions.sh
source tests/helpers/test_utils.sh

test_basic_rotation() {
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "TEST: Basic Log Rotation"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # ARRANGE: Setup test environment and create a log file
    setup_test_env "basic_rotation"
    create_test_log "app.log" 100

    # ACT: Run logrotate with our production config
    run_logrotate "/workspace/logrotate-demo.conf" "true"

    # ASSERT: Verify rotation happened correctly
    assert_file_exists "$TEST_LOG_DIR/app.log" "New log file should be created"
    assert_file_exists "$TEST_LOG_DIR/app.log.1" "Rotated log should exist as app.log.1"
    assert_file_permissions "$TEST_LOG_DIR/app.log" "644" "New log should have 644 permissions"
}

# Run the test
test_basic_rotation

# Print summary and cleanup only on success
if print_summary; then
    teardown_test_env
    exit 0
else
    echo ""
    echo "Test artifacts preserved for inspection at:"
    echo "  $TEST_LOG_DIR"
    echo "  $TEST_ARCHIVE_DIR"
    echo ""
    echo "To inspect:"
    echo "  ls -la $TEST_LOG_DIR"
    echo "  ls -la $TEST_ARCHIVE_DIR"
    echo ""
    echo "To cleanup manually:"
    echo "  rm -rf /tmp/logrotate_test_basic_rotation"
    exit 1
fi
