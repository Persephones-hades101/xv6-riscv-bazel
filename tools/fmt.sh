#!/usr/bin/env bash
set -euo pipefail

clang-format -i \
    kernel/*.[ch] \
    user/*.[ch] \
    mkfs/*.c