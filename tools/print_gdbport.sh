#!/usr/bin/env bash
set -euo pipefail


GDBPORT=$(( $(id -u) % 5000 + 25000 ))

exec echo ${GDBPORT}