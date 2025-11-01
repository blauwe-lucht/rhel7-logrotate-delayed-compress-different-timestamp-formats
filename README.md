# RHEL 7 Logrotate Demo

This repository contains a RHEL 7 (CentOS 7) dev container setup for demonstrating logrotate configurations.

## Getting Started

1. Open this folder in VS Code
2. `docker build -t rhel7-logrotate ./docker`
3. `docker run -it --rm -v "$(pwd):/workspace" -w /workspace rhel7-logrotate bash`
4. `./run_tests.sh`
