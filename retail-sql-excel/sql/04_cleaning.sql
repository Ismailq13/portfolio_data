-- -- 4.1 case when: membuat kategori sendiri
-- select invoice, quantity*price as total,
-- case 
-- when quantity*price>=100 then 'Besar'
-- when quantity*price>20 then 'Sedang'
-- else 'Kecil'
-- end as kategori
-- from retail_raw
-- where invoice not like 'C%'
-- limit 20;

-- select country, case country when 'United Kingdom' then 'Domestik'
-- else 'Ekspor'
-- end as jenis_pasar
-- from retail_raw
-- limit 10;

-- select sum( case when quantity>0 then quantity*price end) as penjualan_kotor,
-- sum(case when quantity<0 then quantity*price end) as retur
-- from retail_raw

-- -- 4.2 fungsi teks: merapikan nama
-- -- berapa nama produk yg punya spasi nyasar di awal/akhir?
-- select count(*)
-- from retail_raw 
-- where description <> trim(description);

-- -- daftar negara apa adanya; cari yg janggal
-- select distinct country
-- from retail_raw
-- order by country;

-- --4.3 menangani null coalesce dan nullif
-- select stock_code,
-- coalesce(description, 'TANPA NAMA') as nama
-- from retail_raw 
-- where description is null
-- limit 10;

-- -- 4.4 fungsi tanggal
-- select invoice_date,
-- extract(year from invoice_date) as tahun,
-- extract(month from invoice_date) as bulan,
-- extract(hour from invoice_date) as jam,
-- to_char(invoice_date, 'YYYY-MM') as tahun_bulan,
-- trim(to_char(invoice_date, 'Day')) as nama_hari
-- from retail_raw limit 5;

-- -- berapa hari rentang data?
-- select max(invoice_date)::date-min(invoice_date)::date as jumlah_hari
-- from retail_raw;

-- --tombol 30 hari ke tanggal faktur
-- select invoice_date, invoice_date + interval '30 days' as tanggal_plus_30
-- from retail_raw
-- limit 3;

-- -- 4.5 cari duplikat
-- select invoice, stock_code, description, quantity, invoice_date, price, customer_id, country, count(*) as n
-- from retail_raw
-- group by invoice, stock_code, description, quantity, invoice_date, price, customer_id, country
-- having count(*) > 1
-- order by n desc
-- limit 10;

-- -- 4.6 buat tabel bersih retail_clean
-- CREATE TABLE retail_clean AS
-- SELECT DISTINCT
--        invoice,
--        stock_code,
--        UPPER(TRIM(description))        AS description,
--        quantity,
--        invoice_date,
--        price,
--        customer_id,
--        CASE country
--            WHEN 'EIRE' THEN 'Ireland'
--            WHEN 'RSA'  THEN 'South Africa'
--            ELSE country
--        END                             AS country,
--        (invoice LIKE 'C%')             AS is_cancelled,
--        (stock_code ~ '^[0-9]{5}')      AS is_product,
--        quantity * price                AS line_total
-- FROM retail_raw
-- WHERE price > 0;

-- ALTER TABLE retail_clean
--     ADD COLUMN line_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY;

-- SELECT COUNT(*)                                  AS total_baris,
--        COUNT(*) FILTER (WHERE is_product)        AS baris_produk,
--        COUNT(*) FILTER (WHERE is_cancelled)      AS baris_retur,
--        COUNT(*) FILTER (WHERE customer_id IS NULL) AS tanpa_pelanggan
-- FROM retail_clean;

-- --4.7 pendapatan bersih per bulan

-- select to_char(invoice_date, 'YYYY-MM') as bulan,
-- round(sum(line_total),2) as pendapatan_bersih
-- from retail_clean
-- where is_product
-- group by 1
-- order by 1;

-- -- latihan
-- --1
-- select 
-- case 
-- when price<1 then 'Murah'
-- when price<=5 then 'Sedang'
-- else 'Mahal'
-- end as kategori,
-- count(*) as jumlah_baris
-- from retail_clean
-- where is_product and not is_cancelled
-- group by 1
-- order by 2 desc;

-- --2
-- select count(*) as dibuang from retail_raw where price <= 0;
-- select (select count(*) from retail_raw where price>0)-(select count(*) from retail_clean) as duplikat_dibuang;

-- --3
-- select date_trunc('quarter', invoice_date)::date as kuartal,
-- round(sum(line_total),2) as pendapatan_bersih
-- from retail_clean
-- where is_product
-- group by 1
-- order by 1;

-- --4
-- select extract(isodow from invoice_date)::int as hari_ke,
-- trim(to_char(invoice_date, 'Day')) as hari,
-- round(sum(line_total),2) as penjualan_kotor
-- from retail_clean
-- where is_product and not is_cancelled
-- group by 1,2
-- order by 1;

-- --5
-- select extract(hour from invoice_date)::int as jam,
-- round(sum(line_total),2) as penjualan_kotor
-- from retail_clean
-- where is_product and not is_cancelled
-- group by 1
-- order by penjualan_kotor desc;

-- --6
-- select case when country = 'United Kingdom' then 'Domestik' else 'Ekspor' end as pasar,
-- round(sum(line_total),2) as penjualan_kotor
-- from retail_clean
-- where is_product and not is_cancelled
-- group by 1;

-- --7
-- select round(100* -sum(line_total) filter (where is_cancelled)/sum(line_total) filter (where not is_cancelled),2) as persen_retur
-- from retail_clean
-- where is_product;

-- --8
-- select stock_code, count(distinct description) as jumlah_nama
-- from retail_clean
-- where is_product
-- group by stock_code
-- having count(distinct description)>1;

--9
SELECT stock_code, COALESCE(description, 'TANPA NAMA') AS nama
FROM retail_clean
WHERE is_product AND description IS NULL
LIMIT 10;