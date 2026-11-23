-- SELECT ROUND(SUM(line_total), 2)                                   AS pendapatan_bersih,
--        ROUND(SUM(line_total) FILTER (WHERE NOT is_cancelled), 2)  AS penjualan_kotor,
--        ROUND(-SUM(line_total) FILTER (WHERE is_cancelled), 2)     AS nilai_retur,
--        ROUND(100 * -SUM(line_total) FILTER (WHERE is_cancelled)
--              / SUM(line_total) FILTER (WHERE NOT is_cancelled), 2) AS persen_retur,
--        COUNT(DISTINCT invoice) FILTER (WHERE NOT is_cancelled)    AS jumlah_faktur,
--        COUNT(DISTINCT customer_id)                                AS pelanggan_aktif,
--        ROUND(SUM(line_total) FILTER (WHERE NOT is_cancelled)
--              / COUNT(DISTINCT invoice) FILTER (WHERE NOT is_cancelled), 2) AS rata_rata_nilai_faktur
-- FROM v_baris_produk;

-- -- 7.2 segmentasi pelanggan dengan rfm
-- create view v_rfm as
-- with dasar as (
--     select customer_id,
--     (select max(invoice_date)::date+1 from faktur)-max(invoice_date)::date as recency_hari,
--     count(distinct invoice) as frequency,
--     round(sum(line_total),2) as monetary
--     from v_baris_produk
--     where customer_id is not null
--     and not is_cancelled
--     group by customer_id
-- ),
-- skor as ( 
--     select *,
--     ntile(5) over (order by recency_hari desc) as r,
--     ntile(5) over (order by frequency) as f,
--     ntile(5) over (order by monetary) as m
--     from dasar
-- )
-- select *,
-- case
-- when r>=4 and f >=4 then 'Champions'
-- when r<=2 and f>=3 then 'Berisiko'
-- when f>=4 then 'Loyal'
-- when r>=4 and f<=2 then 'Baru'
-- when r<=2 then 'Hilang'
-- else 'Perlu Perhatian'
-- end as segmen
-- from skor;

-- select segmen,
-- count(*) as pelanggan,
-- round(100.0*count(*)/sum(count(*)) over (), 1) as persen_pelanggan,
-- round(sum(monetary),2) as total_belanja,
-- round(100.0*sum(monetary)/sum(sum(monetary)) over (), 1) as persen_belanja
-- from v_rfm
-- group by segmen
-- order by total_belanja desc;

-- -- 7.3 retensi kohort apakah pelanggan kembali
-- CREATE VIEW v_kohort AS
-- WITH pembelian AS (
--     SELECT DISTINCT customer_id, bulan
--     FROM v_baris_produk
--     WHERE customer_id IS NOT NULL AND NOT is_cancelled
-- ),
-- kohort AS (
--     SELECT customer_id, MIN(bulan) AS bulan_kohort
--     FROM pembelian
--     GROUP BY customer_id
-- ),
-- aktivitas AS (
--     SELECT k.bulan_kohort,
--            (EXTRACT(YEAR  FROM AGE(p.bulan, k.bulan_kohort)) * 12
--           + EXTRACT(MONTH FROM AGE(p.bulan, k.bulan_kohort)))::int AS bulan_ke,
--            COUNT(DISTINCT p.customer_id)                            AS pelanggan_aktif
--     FROM pembelian p
--     JOIN kohort k USING (customer_id)
--     GROUP BY 1, 2
-- )
-- SELECT bulan_kohort,
--        bulan_ke,
--        pelanggan_aktif,
--        ROUND(100.0 * pelanggan_aktif
--              / FIRST_VALUE(pelanggan_aktif) OVER (PARTITION BY bulan_kohort
--                                                  ORDER BY bulan_ke), 1) AS retensi_persen
-- FROM aktivitas;

-- select * from v_kohort order by bulan_kohort, bulan_ke limit 30;

-- -- 7.4 produk yang dibeli bersama
-- with top_produk as (
--     select stock_code
--     from v_baris_produk
--     where not is_cancelled
--     group by stock_code
--     order by count(distinct invoice) desc
--     limit 100
-- ),
-- keranjang as (
--     select distinct v.invoice, v.stock_code
--     from v_baris_produk v
--     join top_produk t using (stock_code)
--     where not v.is_cancelled
-- )
-- select pa.description as produk_a,
-- pb.description as produk_b,
-- count(*) as dibeli_bersama
-- from keranjang a
-- join keranjang b on a.invoice = b.invoice
-- and a.stock_code < b.stock_code
-- join produk pa on pa.stock_code = a.stock_code
-- join produk pb on pb.stock_code = b.stock_code
-- group by pa.description, pb.description
-- order by dibeli_bersama desc
-- limit 10;

-- 7.5 siapkan data untuk excel
CREATE VIEW v_faktur_ringkas AS
SELECT f.invoice,
       f.invoice_date,
       DATE_TRUNC('month', f.invoice_date)::date AS bulan,
       f.customer_id,
       f.country,
       f.is_cancelled,
       COUNT(*)                     AS jumlah_baris,
       SUM(bf.quantity)             AS total_qty,
       ROUND(SUM(bf.line_total), 2) AS nilai_faktur
FROM faktur f
JOIN baris_faktur bf ON bf.invoice    = f.invoice
JOIN produk p        ON p.stock_code  = bf.stock_code
WHERE p.is_product
GROUP BY f.invoice, f.invoice_date, f.customer_id, f.country, f.is_cancelled;