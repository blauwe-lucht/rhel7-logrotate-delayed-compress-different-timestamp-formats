#!/bin/bash
# Test assertion helpers for logrotate TDD

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Assertion counters
ASSERTIONS_RUN=0
ASSERTIONS_PASSED=0
ASSERTIONS_FAILED=0

# Assert that a file exists
assert_file_exists() {
    local file="$1"
    local message="${2:-File should exist: $file}"

    ASSERTIONS_RUN=$((ASSERTIONS_RUN + 1))

    if [ -f "$file" ]; then
        echo -e "${GREEN}✓${NC} PASS: $message"
        ASSERTIONS_PASSED=$((ASSERTIONS_PASSED + 1))
        return 0
    else
        echo -e "${RED}✗${NC} FAIL: $message"
        echo -e "  Expected file to exist: $file"
        ASSERTIONS_FAILED=$((ASSERTIONS_FAILED + 1))
        return 1
    fi
}

# Assert that a file does not exist
assert_file_not_exists() {
    local file="$1"
    local message="${2:-File should not exist: $file}"

    ASSERTIONS_RUN=$((ASSERTIONS_RUN + 1))

    if [ ! -f "$file" ]; then
        echo -e "${GREEN}✓${NC} PASS: $message"
        ASSERTIONS_PASSED=$((ASSERTIONS_PASSED + 1))
        return 0
    else
        echo -e "${RED}✗${NC} FAIL: $message"
        echo -e "  Expected file to not exist: $file"
        ASSERTIONS_FAILED=$((ASSERTIONS_FAILED + 1))
        return 1
    fi
}

# Assert that a file is compressed (gzip)
assert_file_compressed() {
    local file="$1"
    local message="${2:-File should be compressed: $file}"

    ASSERTIONS_RUN=$((ASSERTIONS_RUN + 1))

    if [ -f "$file" ] && file "$file" | grep -q "gzip compressed"; then
        echo -e "${GREEN}✓${NC} PASS: $message"
        ASSERTIONS_PASSED=$((ASSERTIONS_PASSED + 1))
        return 0
    else
        echo -e "${RED}✗${NC} FAIL: $message"
        echo -e "  Expected file to be gzip compressed: $file"
        ASSERTIONS_FAILED=$((ASSERTIONS_FAILED + 1))
        return 1
    fi
}

# Assert file count in directory
assert_file_count() {
    local directory="$1"
    local pattern="$2"
    local expected_count="$3"
    local message="${4:-File count should be $expected_count}"

    ASSERTIONS_RUN=$((ASSERTIONS_RUN + 1))

    local actual_count=$(find "$directory" -maxdepth 1 -name "$pattern" -type f | wc -l)

    if [ "$actual_count" -eq "$expected_count" ]; then
        echo -e "${GREEN}✓${NC} PASS: $message"
        ASSERTIONS_PASSED=$((ASSERTIONS_PASSED + 1))
        return 0
    else
        echo -e "${RED}✗${NC} FAIL: $message"
        echo -e "  Expected: $expected_count files, Got: $actual_count files"
        echo -e "  Pattern: $pattern in $directory"
        ASSERTIONS_FAILED=$((ASSERTIONS_FAILED + 1))
        return 1
    fi
}

# Assert file permissions
assert_file_permissions() {
    local file="$1"
    local expected_perms="$2"
    local message="${3:-File should have permissions $expected_perms: $file}"

    ASSERTIONS_RUN=$((ASSERTIONS_RUN + 1))

    if [ ! -f "$file" ]; then
        echo -e "${RED}✗${NC} FAIL: $message"
        echo -e "  File does not exist: $file"
        ASSERTIONS_FAILED=$((ASSERTIONS_FAILED + 1))
        return 1
    fi

    local actual_perms=$(stat -c '%a' "$file")

    if [ "$actual_perms" = "$expected_perms" ]; then
        echo -e "${GREEN}✓${NC} PASS: $message"
        ASSERTIONS_PASSED=$((ASSERTIONS_PASSED + 1))
        return 0
    else
        echo -e "${RED}✗${NC} FAIL: $message"
        echo -e "  Expected: $expected_perms, Got: $actual_perms"
        ASSERTIONS_FAILED=$((ASSERTIONS_FAILED + 1))
        return 1
    fi
}

# Assert file contains text
assert_file_contains() {
    local file="$1"
    local text="$2"
    local message="${3:-File should contain text: $text}"

    ASSERTIONS_RUN=$((ASSERTIONS_RUN + 1))

    if [ -f "$file" ] && grep -q "$text" "$file"; then
        echo -e "${GREEN}✓${NC} PASS: $message"
        ASSERTIONS_PASSED=$((ASSERTIONS_PASSED + 1))
        return 0
    else
        echo -e "${RED}✗${NC} FAIL: $message"
        echo -e "  Expected file to contain: $text"
        ASSERTIONS_FAILED=$((ASSERTIONS_FAILED + 1))
        return 1
    fi
}

# Assert equals
assert_equals() {
    local actual="$1"
    local expected="$2"
    local message="${3:-Values should be equal}"

    ASSERTIONS_RUN=$((ASSERTIONS_RUN + 1))

    if [ "$actual" = "$expected" ]; then
        echo -e "${GREEN}✓${NC} PASS: $message"
        ASSERTIONS_PASSED=$((ASSERTIONS_PASSED + 1))
        return 0
    else
        echo -e "${RED}✗${NC} FAIL: $message"
        echo -e "  Expected: $expected"
        echo -e "  Got: $actual"
        ASSERTIONS_FAILED=$((ASSERTIONS_FAILED + 1))
        return 1
    fi
}

# Print test summary
print_summary() {
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Test Summary:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Total Assertions: $ASSERTIONS_RUN"
    echo -e "${GREEN}Passed: $ASSERTIONS_PASSED${NC}"

    if [ $ASSERTIONS_FAILED -gt 0 ]; then
        echo -e "${RED}Failed: $ASSERTIONS_FAILED${NC}"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        return 1
    else
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        return 0
    fi
}
