-- สร้างตาราง store ให้ชื่อคอลัมน์เป็น snake_case (ไม่มีช่องว่าง เขียน query ง่ายขึ้น)
-- แล้วค่อย import data/store.csv เข้ามา (ดู sql/run_all.sh)
DROP TABLE IF EXISTS store;

CREATE TABLE store (
  row_id        INTEGER,
  order_id      TEXT,
  order_date    TEXT,     -- รูปแบบ YYYY-MM-DD ใช้ strftime() ดึงปี/เดือนได้
  ship_date     TEXT,
  ship_mode     TEXT,
  customer_id   TEXT,
  customer_name TEXT,
  segment       TEXT,
  country       TEXT,
  city          TEXT,
  state         TEXT,
  postal_code   TEXT,
  region        TEXT,
  product_id    TEXT,
  category      TEXT,
  sub_category  TEXT,
  product_name  TEXT,
  sales         REAL,
  quantity      INTEGER,
  discount      REAL,
  profit        REAL
);
