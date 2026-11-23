import os
from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine

# Alamat database diambil dari environment variable, BUKAN ditulis di kode
# (supaya password tidak ikut masuk Git).
engine = create_engine(os.environ["RETAIL_DB_URL"])

OUT = Path("data/export/retail_untuk_excel.xlsx")
OUT.parent.mkdir(parents=True, exist_ok=True)

sheets = {
    "faktur":    "SELECT * FROM v_faktur_ringkas ORDER BY invoice_date",
    "produk":    "SELECT stock_code, description FROM produk WHERE is_product ORDER BY stock_code",
    "pelanggan": "SELECT customer_id, recency_hari, frequency, monetary, r, f, m, segmen FROM v_rfm ORDER BY customer_id",
    "bulanan":   "SELECT bulan, jumlah_faktur, pendapatan_bersih FROM mv_pendapatan_bulanan ORDER BY bulan",
    "kohort":    "SELECT * FROM v_kohort ORDER BY bulan_kohort, bulan_ke",
}

with pd.ExcelWriter(OUT, engine="openpyxl") as writer:
    for nama, sql in sheets.items():
        df = pd.read_sql(sql, engine)
        df.to_excel(writer, sheet_name=nama, index=False)
        print(nama, len(df), "baris")