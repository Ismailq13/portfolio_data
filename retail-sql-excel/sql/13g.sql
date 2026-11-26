-- -- korelasi dan regresi kalau pelanggan belanja lebih sering belanjanya naik berapa
-- -- 13g.1 seberapa kuat hubingannya korelasi
-- select count(*) as n,
-- round(corr(frequency, monetary)::numeric, 3) as r
-- from v_rfm;

-- with peringkat as (
--     select rank() over (order by frequency) as rk_f,
--     rank() over (order by monetary) as rk_m
--     from v_rfm
-- )
-- select round(corr(rk_f,rk_m)::numeric,3) as spearman
-- from peringkat;

-- -- 13g.2 garis regresi naik berapa
-- -- korelasi menjawab seberapa kuat, regresi berapa besar
-- select round(regr_slope(monetary, frequency)::numeric, 2) as b1_kemiringan,
--        round(regr_intercept(monetary, frequency)::numeric, 2) as b0_intersep,
--        round(regr_r2(monetary,frequency)::numeric, 3) as r_kuadrat
-- from v_rfm;

-- -- 13g.3 apakah kemiringannya bukan kebetulan
-- -- b1 dari sampel juga bisa meleset
-- -- uji H0: B1=0 tidak ada hubungan dengan uji t
-- with r as (
--     select regr_count(monetary, frequency) as n,
--     regr_slope(monetary, frequency) as b1,
--     regr_sxx(monetary, frequency) as sxx,
--     regr_syy(monetary, frequency) as syy,
--     regr_r2(monetary, frequency) as r2
--     from v_rfm
-- )
-- select n, round(b1::numeric, 2) as b1,
--        round(sqrt(syy*(1-r2)/(n-2)/sxx)::numeric,3) as galat_baku_b1,
--        round((b1/sqrt(syy*(1-r2)/(n-2)/sxx))::numeric,2) as t
-- from r;

-- -- 13g.4 periksa residu apakah garis lurus cocok
-- with model as (
--     select regr_slope(monetary, frequency) as b1,
--     regr_intercept(monetary, frequency) as b0
--     from v_rfm
-- )
-- select customer_id, frequency, monetary, round((b0+b1*frequency)::numeric,2) as prediksi,
-- round((monetary-(b0+b1*frequency))::numeric,2) as residu
-- from v_rfm
-- cross join model
-- order by abs(monetary-(b0+b1*frequency)) desc
-- limit 5;

-- -- 13g.5 transformasi log
-- select round(corr(ln(frequency),ln(monetary))::numeric,3) as r_log, 
--        round(regr_slope(ln(monetary), ln(frequency))::numeric,3) as b1_log
--        from v_rfm
--        where monetary > 0;

-- -- 13g.6 korelasi bukan sebab-akibat
-- -- satu satunya cara membuktikan sebab-akibat adalah eksperimen acak yaitu A/B test 
