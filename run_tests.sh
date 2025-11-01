#!/bin/bash
# Logrotate TDD Test Runner

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Colors
BLUE='\033[0;34m'
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

# Usage information
usage() {
    echo "Logrotate TDD Test Runner"
    echo ""
    echo "Usage: $0 [test_name]"
    echo ""
    echo "Examples:"
    echo "  $0                    # Run all tests"
    echo "  $0 basic_rotation     # Run specific test"
    echo ""
    echo "Available tests:"
    for test in tests/cases/test_*.sh; do
        local test_name=$(basename "$test" .sh | sed 's/^test_//')
        echo "  - $test_name"
    done
    echo ""
}

# Run a single test file
run_test_file() {
    local test_file="$1"
    local test_name=$(basename "$test_file" .sh)

    echo ""
    echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║  Running: $test_name${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
    echo ""

    # Make test executable and run it
    chmod +x "$test_file"
    bash "$test_file"
    local exit_code=$?

    return $exit_code
}

# Main execution
main() {
    local specific_test="${1:-}"

    # Show usage if help requested
    if [ "$specific_test" = "-h" ] || [ "$specific_test" = "--help" ]; then
        usage
        exit 0
    fi

    # Check if we're root (logrotate typically needs root)
    if [ "$EUID" -ne 0 ] && [ -z "$SKIP_ROOT_CHECK" ]; then
        echo -e "${RED}Warning: Tests should typically be run as root for full logrotate functionality${NC}"
        echo "You can run with: sudo ./run_tests.sh"
        echo "Or set SKIP_ROOT_CHECK=1 to bypass this warning"
        echo ""
        read -p "Continue anyway? (y/N) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi

    local total_tests=0
    local passed_tests=0
    local failed_tests=0

    if [ -n "$specific_test" ]; then
        # Run specific test
        local test_file="tests/cases/test_${specific_test}.sh"

        if [ ! -f "$test_file" ]; then
            echo -e "${RED}Error: Test not found: $test_file${NC}"
            echo ""
            usage
            exit 1
        fi

        run_test_file "$test_file"
        exit $?
    else
        # Run all tests
        echo -e "${BLUE}"
        echo "╔══════════════════════════════════════════╗"
        echo "║   Logrotate TDD Test Suite               ║"
        echo "╚══════════════════════════════════════════╝"
        echo -e "${NC}"

        for test_file in tests/cases/test_*.sh; do
            total_tests=$((total_tests + 1))

            if run_test_file "$test_file"; then
                passed_tests=$((passed_tests + 1))
            else
                failed_tests=$((failed_tests + 1))
            fi
        done

        # Final summary
        echo ""
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "Overall Test Suite Summary"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "Total Test Suites: $total_tests"
        echo -e "${GREEN}Passed: $passed_tests${NC}"

        if [ $failed_tests -gt 0 ]; then
            echo -e "${RED}Failed: $failed_tests${NC}"
            echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
            exit 1
        else
            echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
            echo -e "${GREEN}All tests passed! ✓${NC}"
            exit 0
        fi
    fi
}

# Run main
main "$@"
