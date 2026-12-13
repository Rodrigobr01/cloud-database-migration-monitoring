#!/usr/bin/env bash
set -euo pipefail
umask 077
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Local only: restricted character set avoids option-file injection.
[[ "${LAB_DB_PASSWORD:-}" =~ ^[a-zA-Z0-9_!.-]{12,}$ ]] || { echo "Use 12+ safe local password characters" >&2; exit 2; }
for host in source target; do
  printf '[client]\nhost=%s\nuser=root\npassword=%s\n' "$host" "$LAB_DB_PASSWORD" > "$tmp/$host.cnf"
done
bash scripts/migrate.sh "$tmp/source.cnf" "$tmp/target.cnf"
bash scripts/validate.sh "$tmp/source.cnf" "$tmp/target.cnf"
# Demonstrate idempotency guard: second migration must fail with code 3.
set +e
bash scripts/migrate.sh "$tmp/source.cnf" "$tmp/target.cnf"
rc=$?
set -e
[[ "$rc" == 3 ]] || { echo "Expected refusal code 3; got $rc" >&2; exit 1; }
echo "Repeat import safeguard passed."
