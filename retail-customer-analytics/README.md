# Retail Customer Analytics

## Ringkasan eksekutif

**Masalah:** toko online grosir di Inggris (1 juta baris transaksi, 2009–2011) ingin tahu siapa pelanggan terbaiknya dan berapa yang hilang setiap tahun.

**Temuan utama:**

1. 20% pelanggan (segmen Juara) menyumbang 73,5% penjualan.
2. Hanya sekitar 20% pelanggan baru yang belanja lagi di bulan berikutnya; pembeli pertama di musim liburan paling sulit dipertahankan (38,7% vs 45,1% kembali dalam 90 hari, p = 0,0003).
3. Pelanggan yang pernah membatalkan pesanan tidak lebih setia; kesan itu muncul karena mereka lebih sering belanja (confounding).
4. Model regresi logistik menebak pelanggan yang kembali dalam 90 hari dengan AUC 0,795, tanpa data masa depan.

**Rekomendasi:** hubungi sekitar 3.000 pelanggan berisiko (nilai 90 hari sekitar £435 ribu). Dengan biaya £2 per orang dan tambahan 5–15% yang kembali, simulasi memperkirakan keuntungan bersih £17–58 ribu per kampanye.

**Batasan:** data dari satu toko; pembatalan sebagian tidak tercocokkan; model dilatih di musim sepi sehingga cenderung pesimis.

**Dashboard:** `streamlit run src/app.py`

Analisis retensi pelanggan pada 1 juta transaksi toko online barang hadiah asal Inggris (Des 2009 – Des 2011): siapa pelanggan paling bernilai, siapa yang berhenti belanja, dan siapa yang kemungkinan kembali.

Data: Online Retail II, UCI Machine Learning Repository (CC BY 4.0).
https://archive.ics.uci.edu/dataset/502/online+retail+ii

## Status

- [x] Fase 0 — Setup & kenalan dengan data
- [x] Fase 1 — Membersihkan data
- [x] Fase 2 — EDA & visualisasi
- [x] Fase 3 — Statistik inferensial
- [x] Fase 4 — Regresi & confounding
- [x] Fase 5 — Model prediksi
- [x] Fase 6 — Customer analytics
- [x] Fase 7 — Dampak bisnis & dashboard

## Cara menjalankan

1. `pip install -r requirements.txt`
2. Download `online_retail_II.xlsx` dari link di atas ke `data/raw/`
3. Buka `notebooks/00_kenalan_data.ipynb`, jalankan **Run All**
4. Jalankan notebooks/01_bersihkan_data.ipynb (Run All)
5.
6.
7. Jalankan notebooks/04_regresi.ipynb (Run All)
8. Jalankan notebooks/05_model_prediksi.ipynb (Run All)
9. Jalankan notebooks/06_customer_analytics.ipynb (Run All)
10. Jalankan notebooks/07_dampak_bisnis.ipynb (Run All)
11. Buka dashboard: streamlit run src/app.py

## Temuan awal tentang data

| Temuan                                             | Angka                                          | Keputusan                             |
| -------------------------------------------------- | ---------------------------------------------- | ------------------------------------- |
| Ukuran data                                        | 1067371 baris, 8 kolom                         | 1 baris = 1 jenis barang dalam 1 nota |
| customer_id kosong                                 | 243007 (22.8%)                                 | Dibuang untuk analisis pelanggan      |
| Baris dobel                                        | 34335                                          | Dibuang                               |
| Pembatalan (invoice C...)                          | 19494 baris                                    | Dipisah                               |
| Koreksi stok, harga 0, penyesuaian piutang         | 6202 baris                                     | Dibuang                               |
| Kode non-produk (ongkir, diskon, biaya bank, dll.) | 6093 baris                                     | Dibuang                               |
| Pola musim                                         | puncak sekitar November 2011 - 9 Desember 2011 | Dianalisis di Fase 2                  |

## Langkah pembersihan

| Langkah                         | Baris dibuang/dipisah | Alasan                                                |
| ------------------------------- | --------------------- | ----------------------------------------------------- |
| Baris dobel                     | 34335                 | Tercatat dua kali                                     |
| Pembatalan (invoice C...)       | 19104                 | Dipisah ke cancel_lines                               |
| Quantity <= 0                   | 3393                  | Koreksi stok                                          |
| Harga <= 0                      | 2626                  | Barang rusak, koreksi, penyesuaian piutang            |
| Kode non-produk                 | 4699                  | Ongkir, diskon, manual, biaya marketplace, biaya bank |
| Pembelian yang dibatalkan penuh | 9228 (GBP 731340)     | Tidak jadi terjual                                    |

Biaya bank dan penyesuaian piutang berkaitan dengan riba, sehingga tidak dipakai sama sekali.
Baris tanpa customer_id (...% baris, ...% nilai) tetap ada di clean_lines untuk analisis penjualan, tetapi tidak dipakai untuk analisis pelanggan.

**Keterbatasan:** pencocokan pembatalan memakai pelanggan + barang + jumlah yang sama; pembatalan sebagian tidak ikut dibuang.

## Tabel hasil

| File         | 1 baris =                   | Jumlah baris |
| ------------ | --------------------------- | ------------ |
| clean_lines  | 1 jenis barang dalam 1 nota | 993,986      |
| cancel_lines | 1 baris pembatalan          | 17,914       |
| invoices     | 1 nota                      | 36,267       |
| customers    | 1 pelanggan                 | 5,838        |

Validasi: total revenue sama di tingkat baris, nota, dan pelanggan (tidak ada fan-out). ...% pelanggan belanja lebih dari sekali.

## Temuan utama

- Penjualan musiman, memuncak di ... (...x bulan biasa).
- 20% pelanggan teratas menyumbang ...% penjualan; ...% pelanggan hanya belanja sekali.
- Pelanggan yang kembali biasanya kembali dalam ... hari; batas "mulai hilang" ditetapkan 90 hari.
- Pelanggan yang pertama datang di musim ramai: ...% kembali dalam 90 hari, dibanding ...% di luar musim (diuji di Fase 3).

![Penjualan bulanan](reports/figures/01_penjualan_bulanan.png)
![Kurva Pareto](reports/figures/07_pareto.png)
![Jarak antar belanja](reports/figures/09_jarak_belanja.png)

Catatan metode: nilai pelanggan sangat miring, sehingga dipakai median dan skala log. Pelanggan bernilai sangat besar tidak dibuang karena merupakan grosir sungguhan.

## Temuan uji statistik (Fase 3)

- Pelanggan luar Inggris belanja lebih besar per nota: median £416 vs £294 (CI 95% selisih £107–£142, p < 0,001).
- Pelanggan yang pertama belanja di musim ramai (Sep–Des) lebih jarang kembali dalam 90 hari: 38,7% vs 45,1% (p = 0,0003).
- Pelanggan di bulan pertama data (Des 2009) dikeluarkan karena kebanyakan pelanggan lama, bukan pelanggan baru.

## Temuan regresi (Fase 4)

- Pelanggan yang pernah membatalkan terlihat 2,5x lebih mungkin aktif, tetapi efek ini hilang (OR 0,97, p = 0,75) setelah frekuensi belanja dikontrol. Frekuensi adalah confounder.
- Pada frekuensi yang sama, pelanggan luar Inggris belanja sekitar 63% lebih banyak.

## Customer analytics (Fase 6)

- 4 segmen dari RFM + K-Means: Juara (20% pelanggan, 73,5% penjualan), Baru/berkembang, Berisiko (1.438 pelanggan, 16,3% penjualan), Hilang.
- Retensi bulan berikutnya rata-rata ~20%; semua kohort naik di November.
- Market basket: barang satu seri paling sering dibeli bersamaan (lift hingga 54).
