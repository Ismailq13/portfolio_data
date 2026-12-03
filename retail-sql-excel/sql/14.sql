-- -- 14.2 hitung ukuran sampel yang dibutuhkan
-- with r as (
--     select 0.12::numeric as p1,
--            0.13::numeric as p2,
--            1.96::numeric as z_alpha,
--            0.8416::numeric as z_beta
        
-- )
-- select ceil(power(z_alpha+z_beta,2)*(p1*(1-p1)+p2*(1-p2))/power(p2-p1,2)) as n_per_kelompok
-- from r;

-- -- 14.3 donlod dan import data
-- drop table if exists ab_raw;
-- create table ab_raw (
--     user_id integer,
--     waktu text,
--     kelompok text,
--     halaman text,
--     converted smallint
-- );

-- -- 14.4 periksa keabsahan eksperimen
-- -- a gambaran umum
-- select count(*) as baris,
--        count(distinct user_id) as pengguna_unik,
--        min(waktu::timestamp) as mulai,
--        max(waktu::timestamp) as selesai,
--        round(avg(converted),4) as konversi_semua
-- from ab_raw;
-- -- b apakah halaman sesuai kelompok
-- select kelompok, halaman, count(*) as baris
-- from ab_raw
-- group by 1,2
-- order by 1,2;
-- select count(*) as baris_tidak_cocok
-- from ab_raw
-- where (kelompok = 'control' and halaman <> 'old_page')
-- or (kelompok = 'treatment' and halaman <> 'new_page');
-- -- c pengguna yng muncul lebih dari sekali
-- select user_id, count(*) as muncul
-- from ab_raw
-- group by user_id
-- having count(*)  > 1
-- order by muncul desc
-- limit 10;

-- -- 14.5 bersihkan satu baris per pengguna halaman sesuai kelompok
-- drop table if exists ab_bersih;
-- create table ab_bersih as select distinct on (user_id)
--        user_id,
--        waktu::timestamp as waktu,
--        kelompok,
--        halaman,
--        converted
-- from ab_raw
-- where (kelompok='control' and halaman='old_page')
--        or (kelompok='control' and halaman='old_page')
-- order by user_id, waktu::timestamp;

-- -- 14.6 uji srm apakah pembaginya benar benar 50:50
-- WITH g AS (
--     SELECT COUNT(*) FILTER (WHERE kelompok = 'control')::numeric   AS nc,
--            COUNT(*) FILTER (WHERE kelompok = 'treatment')::numeric AS nt
--     FROM ab_bersih
-- )
-- SELECT nc, nt,
--        ROUND(nc / (nc + nt), 4) AS porsi_control,
--        ROUND(POWER(nc - (nc + nt) / 2, 2) / ((nc + nt) / 2)
--            + POWER(nt - (nc + nt) / 2, 2) / ((nc + nt) / 2), 3) AS chi_srm,
--        ROUND(erfc(SQRT(POWER(nc - (nc + nt) / 2, 2) / ((nc + nt) / 2)
--                      + POWER(nt - (nc + nt) / 2, 2) / ((nc + nt) / 2))::float8 / SQRT(2))::numeric, 4) AS p_value_srm
-- FROM g;

-- -- 14.7 hasil
-- SELECT kelompok,
--        COUNT(*)                 AS pengguna,
--        SUM(converted)           AS konversi,
--        ROUND(AVG(converted), 4) AS tingkat_konversi
-- FROM ab_bersih
-- GROUP BY kelompok
-- ORDER BY kelompok;
-- WITH g AS (
--     SELECT COUNT(*) FILTER (WHERE kelompok = 'control')::numeric          AS n1,
--            SUM(converted) FILTER (WHERE kelompok = 'control')::numeric    AS x1,
--            COUNT(*) FILTER (WHERE kelompok = 'treatment')::numeric        AS n2,
--            SUM(converted) FILTER (WHERE kelompok = 'treatment')::numeric  AS x2
--     FROM ab_bersih
-- ),
-- z AS (
--     SELECT x1 / n1 AS p1, x2 / n2 AS p2, (x1 + x2) / (n1 + n2) AS pg, n1, n2 FROM g
-- )
-- SELECT ROUND(p1, 4)                     AS p_control,
--        ROUND(p2, 4)                     AS p_treatment,
--        ROUND(p2 - p1, 4)                AS selisih,
--        ROUND(100 * (p2 - p1) / p1, 2)   AS lift_relatif_persen,
--        ROUND((p2 - p1) / SQRT(pg * (1 - pg) * (1 / n1 + 1 / n2)), 3) AS z,
--        ROUND(erfc(ABS((p2 - p1) / SQRT(pg * (1 - pg) * (1 / n1 + 1 / n2)))::float8
--                   / SQRT(2))::numeric, 4) AS p_value_dua_sisi,
--        ROUND((p2 - p1) - 1.96 * SQRT(p1 * (1 - p1) / n1 + p2 * (1 - p2) / n2), 4) AS ci_bawah,
--        ROUND((p2 - p1) + 1.96 * SQRT(p1 * (1 - p1) / n1 + p2 * (1 - p2) / n2), 4) AS ci_atas
-- FROM z;

-- 14.8 lihat p value hari demi hari
WITH harian AS (
    SELECT waktu::date AS hari,
           COUNT(*) FILTER (WHERE kelompok = 'control')         AS n1,
           SUM(converted) FILTER (WHERE kelompok = 'control')   AS x1,
           COUNT(*) FILTER (WHERE kelompok = 'treatment')       AS n2,
           SUM(converted) FILTER (WHERE kelompok = 'treatment') AS x2
    FROM ab_bersih
    GROUP BY 1
),
kum AS (
    SELECT hari,
           SUM(n1) OVER w::numeric AS n1, SUM(x1) OVER w::numeric AS x1,
           SUM(n2) OVER w::numeric AS n2, SUM(x2) OVER w::numeric AS x2
    FROM harian
    WINDOW w AS (ORDER BY hari)
)
SELECT hari,
       n1 + n2                      AS pengguna_sejauh_ini,
       ROUND(x2 / n2 - x1 / n1, 4)  AS selisih,
       ROUND(erfc(ABS((x2 / n2 - x1 / n1)
             / SQRT(((x1 + x2) / (n1 + n2)) * (1 - (x1 + x2) / (n1 + n2)) * (1 / n1 + 1 / n2)))::float8
             / SQRT(2))::numeric, 4) AS p_value_kumulatif
FROM kum
ORDER BY hari;
WITH harian AS (
    SELECT waktu::date AS hari, kelompok, AVG(converted) AS tingkat
    FROM ab_bersih
    GROUP BY 1, 2
)
SELECT hari,
       ROUND(AVG(tingkat) FILTER (WHERE kelompok = 'control'), 4)   AS control,
       ROUND(AVG(tingkat) FILTER (WHERE kelompok = 'treatment'), 4) AS treatment
FROM harian
GROUP BY hari
ORDER BY hari;