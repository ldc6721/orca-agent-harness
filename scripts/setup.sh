#!/usr/bin/env bash
set -euo pipefail

exec "$(dirname "$0")/install-pstack.sh" --if-missing e8c120c934bfba4e95da2644a9fa573181c92bff
