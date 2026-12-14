#!/usr/bin/env bash
# Real API + Firebase SMS (except STAGING_TEST_PHONE in env.production.json).
set -euo pipefail
cd "$(dirname "$0")/.."
exec flutter run --dart-define-from-file=env.production.json "$@"