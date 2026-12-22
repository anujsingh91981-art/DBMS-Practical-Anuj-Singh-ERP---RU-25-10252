#!/usr/bin/env bash
# Runs every practical and saves the real output. Usage: bash run_all.sh
cd "$(dirname "$0")"
export PGUSER="${PGUSER:-postgres}"
DB="${DB:-dbms_practical}"
createdb "$DB" 2>/dev/null
for f in Unit_*/*.sql; do
  out="$(dirname "$f")/outputs/$(basename "$f" .sql).txt"
  psql -X -a -d "$DB" -f "$f" > "$out" 2>&1
  echo "Saved $out"
done
