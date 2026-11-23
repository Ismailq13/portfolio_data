-- -- 5.2 buat tabel dengan kunci
-- -- mengulang dari awal
-- -- Kalau perlu mengulang dari awal, jalankan ini dulu:
-- DROP TABLE IF EXISTS baris_faktur, faktur, pelanggan, produk;

-- CREATE TABLE produk (
--     stock_code   VARCHAR(20) PRIMARY KEY,
--     description  TEXT,
--     is_product   BOOLEAN NOT NULL
-- );

-- CREATE TABLE pelanggan (
--     customer_id  INTEGER PRIMARY KEY,
--     country      VARCHAR(60)
-- );

-- CREATE TABLE faktur (
--     invoice       VARCHAR(20) PRIMARY KEY,
--     invoice_date  TIMESTAMP NOT NULL,
--     customer_id   INTEGER REFERENCES pelanggan (customer_id),
--     country       VARCHAR(60),
--     is_cancelled  BOOLEAN NOT NULL
-- );

-- CREATE TABLE baris_faktur (
--     line_id      BIGINT PRIMARY KEY,
--     invoice      VARCHAR(20) NOT NULL REFERENCES faktur (invoice),
--     stock_code   VARCHAR(20) NOT NULL REFERENCES produk (stock_code),
--     quantity     INTEGER NOT NULL,
--     price        NUMERIC(12, 4) NOT NULL,
--     line_total   NUMERIC(14, 4) NOT NULL
-- );


-- SELECT invoice
-- FROM retail_clean
-- GROUP BY invoice
-- HAVING COUNT(DISTINCT customer_id)  > 1
--     OR COUNT(DISTINCT invoice_date) > 1
--     OR COUNT(DISTINCT country)      > 1;


-- SELECT invoice,
--        COUNT(DISTINCT customer_id)  AS n_pelanggan,
--        COUNT(DISTINCT invoice_date) AS n_tanggal,
--        COUNT(DISTINCT country)      AS n_negara,
--        MIN(invoice_date)            AS tgl_awal,
--        MAX(invoice_date)            AS tgl_akhir
-- FROM retail_clean
-- GROUP BY invoice
-- HAVING COUNT(DISTINCT customer_id)  > 1
--     OR COUNT(DISTINCT invoice_date) > 1
--     OR COUNT(DISTINCT country)      > 1
-- ORDER BY invoice
-- LIMIT 20;

-- INSERT INTO produk (stock_code, description, is_product)
-- SELECT stock_code,
--        MODE() WITHIN GROUP (ORDER BY description),
--        (stock_code ~ '^[0-9]{5}')
-- FROM retail_clean
-- GROUP BY stock_code;

-- INSERT INTO pelanggan (customer_id, country)
-- SELECT customer_id,
--        MODE() WITHIN GROUP (ORDER BY country)
-- FROM retail_clean
-- WHERE customer_id IS NOT NULL
-- GROUP BY customer_id;

-- INSERT INTO faktur (invoice, invoice_date, customer_id, country, is_cancelled)
-- SELECT invoice,
--        MIN(invoice_date),
--        MIN(customer_id),
--        MIN(country),
--        BOOL_OR(is_cancelled)
-- FROM retail_clean
-- GROUP BY invoice;

-- INSERT INTO baris_faktur (line_id, invoice, stock_code, quantity, price, line_total)
-- SELECT line_id, invoice, stock_code, quantity, price, line_total
-- FROM retail_clean;

-- select count(*), sum(line_total) from retail_clean;
-- select count(*), sum(line_total) from baris_faktur;
-- 5.4 join 
-- CREATE temp table t_transaksi (id text, id_produk text, qty int);
-- insert into t_transaksi values ('T1', 'P01', 2), ('T2','P03',1), ('T3','P02',3), ('T4','P99',5);

-- create temp table t_produk (id_produk text, nama text, harga int);
-- insert into t_produk values
-- ('P01', 'Kopi', 18000), ('P02', 'Teh', 12000),
-- ('P03', 'Roti', 25000), ('P04', 'Susu', 20000);

-- select t.id, p.nama, t.qty*p.harga as total
-- from t_transaksi t
-- join t_produk p on t.id_produk = p.id_produk;

-- select t.id, p.nama, t.qty*p.harga as total
-- from t_transaksi t
-- left join t_produk p on t.id_produk=p.id_produk;

-- SELECT t.id, p.nama
-- FROM t_transaksi t
-- RIGHT JOIN t_produk p ON t.id_produk = p.id_produk;

-- select t.id, t.id_produk as produk_di_transaksi , p.nama
-- from t_transaksi t
-- full join t_produk p on t.id_produk=p.id_produk;

-- -- produk yang belum pernah terjual
-- select p.nama
-- from t_produk p
-- left join t_transaksi t on t.id_produk=p.id_produk
-- where t.id is null;

-- -- a filter di on semua produk tetap tampil
-- select p.nama, coalesce(sum(t.qty),0) as total_qty
-- from t_produk p
-- left join t_transaksi t
-- on t.id_produk=p.id_produk and t.qty>=2
-- group by p.nama;

-- -- b filter di where produk tanpa transaksi ikut terbuang
-- select p.nama, coalesce(sum(t.qty),0) as total_qty
-- from t_produk p
-- left join t_transaksi t on t.id_produk=p.id_produk
-- where t.qty >= 2
-- group by p.nama;

-- -- 5.5
-- select p.stock_code,
-- p.description,
-- sum(bf.quantity) as total_terjual,
-- round(sum(bf.line_total),2) as pendapatan
-- from baris_faktur bf
-- join faktur f on f.invoice = bf.invoice
-- join produk p on p.stock_code = bf.stock_code
-- where p.is_product
-- and not f.is_cancelled
-- group by p.stock_code, p.description
-- order by pendapatan desc
-- limit 10;

-- -- versi inner faktur tanpa pelanggan ikut hilang
-- select pl.country, round(sum(bf.line_total),2) as pendapatan
-- from faktur f
-- join pelanggan pl on pl.customer_id = f.customer_id
-- join baris_faktur bf on bf.invoice = f.invoice
-- join produk p on p.stock_code = bf.stock_code
-- where p.is_product
-- group by pl.country
-- order by pendapatan desc
-- limit 10;

-- -- versi left semua faktur ikut, negara pelanggan kosong jadi 'tanpa id'
-- select coalesce(pl.country, 'Tanpa ID') as negara,
-- round(sum(bf.line_total),2) as pendapatan
-- from faktur f
-- left join pelanggan pl on pl.customer_id = f.customer_id
-- join baris_faktur bf on bf.invoice = f.invoice
-- join produk p on p.stock_code = bf.stock_code
-- where p.is_product
-- group by coalesce(pl.country, 'Tanpa ID')
-- order by pendapatan desc
-- limit 10;

-- select count(*) as baris_hasil_join,
-- count(distinct f.invoice) as faktur_unik
-- from faktur f
-- join baris_faktur bf on bf.invoice = f.invoice;

-- lat