#!/usr/bin/env bash
# สร้างฐานข้อมูล SQLite จาก data/store.csv แล้วรันทุก query ใน sql/
# ผลลัพธ์ทั้งหมด (query + ตารางผล) จะถูกเขียนลง sql/RESULTS.md
set -euo pipefail
cd "$(dirname "$0")/.."

DB=superstore.db
OUT=sql/RESULTS.md

rm -f "$DB"
sqlite3 "$DB" < sql/00_create_table.sql
sqlite3 "$DB" ".import --csv --skip 1 data/store.csv store"
echo "Imported rows: $(sqlite3 "$DB" 'SELECT COUNT(*) FROM store;')"

{
  echo "# SQL Results"
  echo
  echo "> ไฟล์นี้สร้างอัตโนมัติโดย \`sql/run_all.sh\` (SQLite $(sqlite3 --version | cut -d' ' -f1)) — อย่าแก้ไขด้วยมือ"
  echo
  for f in sql/[0-9][0-9]_*.sql; do
    [ "$f" = "sql/00_create_table.sql" ] && continue
    echo "## $(basename "$f")"
    echo
    echo '```sql'
    cat "$f"
    echo '```'
    echo
    echo "**Result**"
    echo
    sqlite3 -header -markdown "$DB" < "$f"
    echo
  done
} > "$OUT"

echo "Wrote $OUT"
