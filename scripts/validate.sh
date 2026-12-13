#!/usr/bin/env bash
set -euo pipefail
[[ $# == 2 ]] || { echo "Usage: $0 SOURCE_CNF TARGET_CNF" >&2; exit 2; }
root=$(cd "$(dirname "$0")/.." && pwd)
# Compare aggregates plus exact rows from all three fixture tables.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for side in source target; do
  cfg=$1
  [[ "$side" == target ]] && cfg=$2
  mariadb --defaults-extra-file="$cfg" --batch --skip-column-names cafe_db < "$root/sql/validate.sql" > "$tmp/$side"
  mariadb --defaults-extra-file="$cfg" --batch --skip-column-names cafe_db -e 'SELECT * FROM product ORDER BY id; SELECT * FROM cafe_order ORDER BY id; SELECT * FROM order_item ORDER BY order_id,product_id;' >> "$tmp/$side"
done
diff -u "$tmp/source" "$tmp/target"
echo "Validation passed: aggregate totals and ordered rows match."
head -n 5 "$tmp/target"
