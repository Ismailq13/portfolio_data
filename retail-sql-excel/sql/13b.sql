-- -- 13b.1 peluang sebagai proposisi
-- select count(*) as semua_faktur,
-- count(*) filter (where is_cancelled) as faktur_retur,
-- round(count(*) filter (where is_cancelled)::numeric/count(*),4) as p_retur,
-- round(count(*) filter (where country='United Kingdom')::numeric/count(*),4) as p_uk
-- from v_faktur_ringkas;

-- -- 13b.2 tabel kontingensi dan peluang bersyarat
-- select case when country='United Kingdom' then 'UK' else 'Luar UK' end as pasar,
-- count(*) filter (where is_cancelled) AS retur,
-- count(*) filter (where not is_cancelled) as jual,
-- count(*) as total,
-- round(count(*) filter (where is_cancelled)::numeric/count(*),4) as p_retur_jika_pasar
-- from v_faktur_ringkas
-- group by 1
-- order by 1;

-- -- 13b.3 aturan oenjumlahan dan uji kebebasan
-- with p as (
--     select count(*)::numeric as n,
--     count(*) filter (where is_cancelled)::numeric as n_r,
--     count(*) filter (where country = 'United Kingdom')::numeric as n_u,
--     count(*) filter (where is_cancelled and country = 'United Kingdom')::numeric as n_ru
--     from v_faktur_ringkas
-- )
-- select round(n_r/n, 4) as p_r,
-- round(n_u/n, 4) as p_u,
-- round(n_ru/n, 4) as p_r_dan_u,
-- round((n_r+n_u-n_ru)/n, 4) as p_r_atau_u_rumus,
-- round(n_ru/n_u, 4) as p_r_jika_u,
-- round((n_ru/n)*(n_u/n),4) as p_r_kalo_p_u
-- from p;

-- select round(count(*) filter (where is_cancelled or country='United Kingdom')::numeric/count(*),4) as p_r_atau_u_hitung_langsung
-- from v_faktur_ringkas;

-- -- 13b.4 aturan bayes membalik pertanyaan
-- with p as (
--     select count(*)::numeric as n,
--     count(*) filter (where is_cancelled)::numeric as n_r,
--     count(*) filter (where country= 'United Kingdom')::numeric as n_u,
--     count(*) filter (where is_cancelled and country='United Kingdom')::numeric as n_ru
--     from v_faktur_ringkas
-- )
-- select round((n_ru/n_u)*(n_u/n)/(n_r/n),4) as p_u_jika_r_bayes,
-- round(n_ru/n_r, 4) as p_u_jika_r_langsung
-- from p;

-- -- 13b.5 peluang total dengan beberapa kelompok
-- with per as (
--     select case when country='United Kingdom' then 'UK' when country in (
--         'Germany', 'France', 'Ireland', 'Netherlands', 'Spain'
--     ) then 'Eropa Utama' else 'Lainnya' end as kelompok,

--     count(*)::numeric as n_k,
--     count(*) filter (where is_cancelled)::numeric as n_rk
--     from v_faktur_ringkas
--     group by 1
-- ),
-- tot as (
--     select sum(n_k) as n, sum(n_rk) as n_r from per
-- )
-- select kelompok,
-- round(n_k/n, 4) as p_kelompok,
-- round(n_rk/n_k, 4) as p_retur_jika_kelompok,
-- round((n_rk/n_k)*(n_k/n)/(n_r/n), 4) as p_kelompok_jika_retur
-- from per
-- cross join tot
-- order by 1;

-- 13b.6 kebalikan bersyarat
with t as (
    select is_cancelled,
    abs(nilai_faktur) >= 1000 as besar 
    from v_faktur_ringkas
)
select round(count(*) filter (where besar and is_cancelled)::numeric/nullif(count(*) filter (where is_cancelled),0 ) , 4) as p_besar_jika_retur,
round(count(*) filter (where besar and is_cancelled)::numeric/nullif(count(*) filter (where besar),0),4) as p_retur_jika_besar
from t;