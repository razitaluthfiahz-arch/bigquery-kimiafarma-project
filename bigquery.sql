create table `rakamin-kf-analytics-479713.kimia_farma.project_kimiafarma` as
with kf_sales as ( 
  select 
    kft.transaction_id, kft.date, 
    kkc.branch_id, kkc.branch_name,kkc.kota,kkc.provinsi,
    kkc.rating as branch_rating,kft.customer_name,
    kp.product_id, kp.product_name, 
    kp.price, kft.discount_percentage, kft.rating as transaction_rating,
    kp.price - kp.price*kft.discount_percentage as nett_sales,
    case 
      when kp.price <= 50000 then 0.1 
      when kp.price <= 100000 then 0.15
      when kp.price <= 300000 then 0.2
      when kp.price <= 500000 then 0.25
      else 0.3
    end as presentase_laba
  from `kimia_farma.kf_final_transaction` as kft
  left join `kimia_farma.kf_kantor_cabang` as kkc 
    on kft.branch_id = kkc.branch_id
  left join `kimia_farma.kf_product` as kp 
    on kft.product_id = kp.product_id
)
select * ,
concat('Rp.', format("%'d", cast(kfs.nett_sales * kfs.presentase_laba as int64)))as nett_profit
from kf_sales as kfs;

##PENDAPATAN PER TAHUN
select extract (year from pkf.date) as YEAR, sum(pkf.price) as pendapatan from `kimia_farma.project_kimiafarma` as pkf group by YEAR order by year;

## TOP 10 Cabang total_nett_sales
select 
 pkf.provinsi,
 concat(
  'Rp.',
  format("%'d", cast(sum(pkf.price - (price*discount_percentage))as int64))) as total_nett_sales 
from `kimia_farma.project_kimiafarma` as pkf
group by pkf.provinsi
order by total_nett_sales asc limit 10;

##TOP 10 TOTAL TRANSAKSI CABANG PROVINSI
select pkf.provinsi, count (pkf.transaction_id) total_transaksi
from `kimia_farma.project_kimiafarma` as pkf
group by provinsi order by total_transaksi desc limit 10;

#TOP 5 CABANG PROVINSI 
select branch_id, pkf.branch_rating, transaction_id, pkf.transaction_rating
from `kimia_farma.project_kimiafarma` as pkf
order by pkf.branch_rating desc, pkf.transaction_rating asc limit 5;

##PROVINSI PALING BANYAK CABANG
select provinsi, count(branch_id) as banyak_cabang 
from `kimia_farma.project_kimiafarma` 
group by provinsi 
order by banyak_cabang desc;

##CABANG PALING BANYAK TRANSAKSI
select branch_id, provinsi, count(transaction_id) as banyak_transaksi 
from `kimia_farma.project_kimiafarma` 
group by branch_id, provinsi 
order by banyak_transaksi desc;

##PRODUK PALING BANYAK DIBELI PERTAHUN 
select extract(year from pkf.date) as year, product_name, count(transaction_id) as banyak_transaksi
from `kimia_farma.project_kimiafarma` as pkf 
group by year, product_name 
order by year, banyak_transaksi desc;

##Perkembangan Penjualan Produk Tiap Tahun
select extract(year from pkf.date) as year, product_name,count(transaction_id) as banyak_transaksi 
from `kimia_farma.project_kimiafarma` as pkf
group by product_name, year
order by product_name, year;

##PRODUK PALING SEDIKIT DIBELI
select product_name, count(transaction_id) as banyak_transaksi
from `kimia_farma.project_kimiafarma` group by product_name 
order by banyak_transaksi desc;

##CUSTOMER DENGAN PEMBELIAN TERTINGGI
select 
  pkf.customer_name, 
  count(tpc.transaction_id) as banyak_transaksi,
  concat('Rp. ', format("%'d", cast(sum(pkf.price - pkf.price*pkf.discount_percentage)as int64))) as total_nett_sales
from `kimia_farma.project_kimiafarma` as pkf 
group by customer_name
order by total_nett_sales desc;

##Top Produk Paling Laris
select product_name,count(transaction_id) as banyak_transaksi 
from `kimia_farma.project_kimiafarma`
group by product_name 
order by banyak_transaksi desc limit 10;

##PROFIT PER PRODUK
select product_name, 
concat('Rp.', format("%'.d", cast(sum(nett_profit) as int64))) as total_nett_profit
from `kimia_farma.project_kimiafarma` 
group by product_name
order by total_nett_profit;

##PROFIT PER CABANG PROVINSI
SELECT 
PROVINSI, 
CONCAT('Rp.', FORMAT("%'.d", CAST(SUM(NETT_PROFIT) AS INT64))) AS PROFIT
FROM `kimia_farma.project_kimiafarma`
GROUP BY PROVINSI
ORDER BY PROFIT;

