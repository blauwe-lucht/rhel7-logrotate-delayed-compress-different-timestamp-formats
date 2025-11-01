# RHEL 7 Logrotate Demo

This repository contains a RHEL 7 (CentOS 7) container setup for demonstrating logrotate configurations.

## Getting Started

1. `docker build -t rhel7-logrotate ./docker`
2. `docker run -it --rm -v "$(pwd):/workspace" -w /workspace rhel7-logrotate bash`
3. `./run_tests.sh`
