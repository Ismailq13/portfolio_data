# Rencana A/B test: landing page baru

- **Pertanyaan:** apakah halaman baru menaikkan tingkat konversi?
- **Unit acak:** pengguna (user_id). Satu pengguna hanya boleh masuk satu kelompok.
- **Metrik utama:** tingkat konversi = pengguna yang membeli / pengguna di kelompok itu.
- **Hipotesis:** H0: p_baru = p_lama. H1: p_baru != p_lama (dua sisi).
- **Taraf signifikansi:** alpha = 0,05. **Power:** 80%.
- **Selisih minimal yang berarti bagi bisnis (MDE):** +1 poin persen (misalnya 12% -> 13%).
- **Ukuran sampel minimal per kelompok:** (diisi dari Langkah 14.2)
- **Pemeriksaan keabsahan:** pembagian kelompok seimbang (SRM), tidak ada pengguna ganda, halaman sesuai kelompok.
- **Aturan keputusan:** rilis jika p-value < 0,05 DAN selang kepercayaan selisih seluruhnya di atas 0
  DAN kenaikannya mendekati atau melebihi MDE. Selain itu, jangan rilis.
