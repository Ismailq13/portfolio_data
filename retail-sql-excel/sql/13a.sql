-- -- 13a.1 rata rata
-- select count(*) as n,
-- round(avg(nilai_faktur),2) as rata_rata,
-- min(nilai_faktur) as terkecil,
-- max(nilai_faktur) as terbesar
-- from v_faktur_ringkas
-- where not is_cancelled;

-- -- 13a.2 median modus
-- select round(avg(nilai_faktur),2) as rata_rata,
-- round(percentile_cont(0.5) within group (order by nilai_faktur)::numeric, 2) as median,
-- mode() within group (order by nilai_faktur) as modus
-- from v_faktur_ringkas
-- where not is_cancelled;

-- -- 13a.3 trimmed mean
-- with urut as (
--     select nilai_faktur,
--     percent_rank() over (order by nilai_faktur) as posisi
--     from v_faktur_ringkas
--     where not is_cancelled
-- )
-- select round(avg(nilai_faktur),2) as rata_rata_terpangkas_10
-- from urut
-- where posisi >= 0.10 and posisi <= 0.90;

-- -- 13a.4 sebaran
-- select round(max(nilai_faktur)-min(nilai_faktur),2) as jangkauan,
-- round(var_samp(nilai_faktur),2) as varians,
-- round(stddev_samp(nilai_faktur),2) as simpangan_baku,
-- round(100*stddev_samp(nilai_faktur)/avg(nilai_faktur),1) as koefisien_persen
-- from v_faktur_ringkas
-- where not is_cancelled;

-- -- 13a.5 kuartil iqr dan pencilan
-- select round(percentile_cont(0.25) within group (order by nilai_faktur)::numeric, 2) as q1,
-- round(percentile_cont(0.5) within group (order by nilai_faktur)::numeric, 2) as q2_median,
-- round(percentile_cont(0.75) within group (order by nilai_faktur)::numeric, 2) as q3,
-- round((percentile_cont(0.75) within group (order by nilai_faktur)- percentile_cont(0.25) within group (order by nilai_faktur))::numeric, 2) as iqr,
-- round(percentile_cont(0.95) within group(order by nilai_faktur)::numeric, 2) as p95
-- from v_faktur_ringkas
-- where not is_cancelled;

-- WITH b AS (
--     SELECT PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY nilai_faktur) AS q1,
--            PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY nilai_faktur) AS q3
--     FROM v_faktur_ringkas
--     WHERE NOT is_cancelled
-- )
-- SELECT ROUND((b.q3 + 1.5 * (b.q3 - b.q1))::numeric, 2) AS batas_atas,
--        ROUND((b.q1 - 1.5 * (b.q3 - b.q1))::numeric, 2) AS batas_bawah,
--        COUNT(*) FILTER (WHERE v.nilai_faktur > b.q3 + 1.5 * (b.q3 - b.q1)) AS pencilan_atas,
--        COUNT(*) FILTER (WHERE v.nilai_faktur < b.q1 - 1.5 * (b.q3 - b.q1)) AS pencilan_bawah,
--        COUNT(*) AS total
-- FROM v_faktur_ringkas v
-- CROSS JOIN b
-- WHERE NOT v.is_cancelled
-- GROUP BY b.q1, b.q3;

-- -- 13a.6 histo
-- SELECT WIDTH_BUCKET(nilai_faktur, 0, 2000, 10) AS kelas,
--        MIN(nilai_faktur) AS dari,
--        MAX(nilai_faktur) AS sampai,
--        COUNT(*)          AS frekuensi,
--        REPEAT('#', (100 * COUNT(*) / SUM(COUNT(*)) OVER ())::int) AS batang
-- FROM v_faktur_ringkas
-- WHERE NOT is_cancelled
-- GROUP BY 1
-- ORDER BY 1;

-- 13a.7 antarnegara
SELECT country,
       COUNT(*)                     AS n,
       ROUND(AVG(nilai_faktur), 2)  AS rata_rata,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY nilai_faktur)::numeric, 2) AS median,
       ROUND(STDDEV_SAMP(nilai_faktur), 2) AS simpangan_baku
FROM v_faktur_ringkas
WHERE NOT is_cancelled
GROUP BY country
HAVING COUNT(*) >= 30
ORDER BY n DESC
LIMIT 8;