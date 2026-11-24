# Retail SQL + Excel

Analisis transaksi toko online Inggris (Des 2009 - Des 2011) dengan PostgreSQL dan Excel.

## Sumber data

Chen, D. (2012). Online Retail II [Dataset]. UCI Machine Learning Repository.
https://doi.org/10.24432/C5CG6D (lisensi CC BY 4.0). Data tidak disertakan di repo ini;
download dari tautan di atas ke `data/raw/`.

## Cara menyiapkan data

1. Taruh `online_retail_II.xlsx` di `data/raw/`.
2. Jalankan `python scripts/konversi_xlsx_ke_csv.py`.

## Keputusan pembersihan data

- Baris dengan harga <= 0 dibuang (bukan penjualan).
- Baris yang seluruh kolomnya sama persis dianggap duplikat dan dibuang.
- Retur (invoice diawali C) dan kode non-produk (POST, BANK CHARGES, dll.)
  tidak dibuang, tetapi ditandai (is_cancelled, is_product).
- Customer ID kosong dipertahankan untuk total penjualan, dikeluarkan dari analisis pelanggan.
- EIRE diganti Ireland, RSA diganti South Africa.

# Analisis Penjualan Toko Online (PostgreSQL + Excel)

Menjawab: bagaimana tren penjualan, siapa pelanggan terbaik, dan apakah pelanggan
baru kembali belanja, dari 1.067.371 baris transaksi toko online Inggris (2009-2011).

![Dashboard](docs/dashboard.png)

## Temuan utama

1. <temuan 1 + angka>
2. <temuan 2 + angka>
3. <temuan 3 + angka>

## Rekomendasi

- <rekomendasi 1>
- <rekomendasi 2>

## Cara menjalankan ulang

1. Download data (lihat bagian Sumber) ke `data/raw/`.
2. `python scripts/konversi_xlsx_ke_csv.py`
3. `psql -U analis -d retail_db -f sql/run_all.sql`
4. `python scripts/export_excel.py`, lalu buka `excel/dashboard_retail.xlsx`.

## Keputusan pembersihan data

<salin dari Bagian 4>

## Metode

RFM (NTILE 5), retensi kohort bulanan, dashboard Excel (PivotTable, slicer).

## Keterbatasan

- ID pelanggan kosong pada sekitar seperempat baris, jadi analisis pelanggan hanya mencakup sebagian transaksi.
- Duplikat persis dibuang berdasarkan asumsi; bisa menghapus pembelian sah.
- Dua tahun data: pola musiman baru terlihat dua kali.

## Sumber

Chen, D. (2012). Online Retail II [Dataset]. UCI Machine Learning Repository.
https://doi.org/10.24432/C5CG6D (CC BY 4.0)
