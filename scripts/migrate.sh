#!/usr/bin/env bash
set -euo pipefail
umask 077
# Usage: migrate.sh SOURCE_CNF TARGET_CNF [BACKUP_DIR]
# Option files contain host/user/password and destination TLS parameters.
[[ $# -ge 2 && $# -le 3 ]] || { echo "Usage: $0 SOURCE_CNF TARGET_CNF [BACKUP_DIR]" >&2; exit 2; }
src=$1; dst=$2; out=${3:-backups}
[[ -r "$src" && -r "$dst" && "$src" != "$dst" ]] || { echo "Invalid client configuration" >&2; exit 2; }
for executable in mariadb mariadb-dump sha256sum; do command -v "$executable" >/dev/null; done
# Refuse existing schema to prevent destructive repeat imports.
existing=$(mariadb --defaults-extra-file="$dst" --batch --skip-column-names -e "SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA WHERE SCHEMA_NAME='cafe_db'")
[[ -z "$existing" ]] || { echo "Destination cafe_db already exists; refusing import." >&2; exit 3; }
mkdir -p "$out"
backup=$(mktemp "$out/cafedb-XXXXXXXX.sql")
# Consistent snapshot for transactional tables; freeze writes during migration.
mariadb-dump --defaults-extra-file="$src" --single-transaction --quick --skip-add-drop-table --databases cafe_db > "$backup"
[[ -s "$backup" ]] || { echo "Empty dump" >&2; exit 4; }
sha256sum "$backup" > "$backup.sha256"
sha256sum -c "$backup.sha256"
mariadb --defaults-extra-file="$dst" < "$backup"
echo "Import completed: $backup"
