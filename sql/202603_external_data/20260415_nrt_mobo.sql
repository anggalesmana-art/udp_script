DECLARE d0 DATE DEFAULT CURRENT_DATE("Asia/Jakarta");  -- = 2026-04-15

create or replace table `data-bi-prd-935c.bi_dev.20260415_nrt_mobo` as
with hist_data_3id as (
select 		
cast(trx_dtm as date) as dt				
      , EXTRACT(HOUR FROM trx_dtm) AS hour
			,'3ID' brand
			,region
			,micro_cluster as cluster
			,case
				when kpi_name='FRC' then '3ID FRC Transaction'
				when kpi_name='RITA' then '3ID Top Up Package'
				when kpi_name in ('UNLOCK','UNLOCK_PULSA') then '3ID Unlock'
				when kpi_name in('RITA_PULSA','RITA_TOPUP') then '3ID Top Up Pulsa'
			end transaction_type
      ,cast(null as string) as channel	
			,cast(null as string) as statusdescription
			,'Completed' as finaltransactionstatus
      ,cast(null as string) as productgroup
			,count(1) trx_count
			,sum(gross_revenue) total_amount
from 		`data-dtptechm-prd-c7ca.dwh.retailer_metrics_dtl_fct` a
left join 	`data-dtptechm-prd-c7ca`.dwh.angie_hrchy_dim b on a.angie_hrchy_sk_id =b.angie_hrchy_sk_id
left join 	(
			select 		outlet_code outlet_id
						,dt_id
						,brand
						,region_name region
						,micro_cluster_name micro_cluster
						,row_number() over(partition by outlet_code order by dt_id desc) rn
			from 		`data-dtp-prd-aa1a`.stg.mobi_master_hierarchy_feed
			where 		dt_id >="2026-04-01" 
			and 		brand='3ID'
			) c on b.partner_qr_cd=c.outlet_id and c.rn=1
where 		trx_dt_sk_id <= '2026-04-15' and trx_dt_sk_id >= date_sub(d0, interval 7 day)
and			a.kpi_freq='DAILY'
and 		kpi_name in ('FRC','RITA','UNLOCK','UNLOCK_PULSA','RITA_PULSA','RITA_TOPUP')
group by all
),
do_clean as  (
select *, row_number() over(partition by transactionid order by datetime_ ) as rn
FROM `data-dtp-prd-aa1a.stg.mobo_transaction_it_v2`
WHERE 
  cast(dt_id as date) = d0 and   channel='Traditional'
),
migrate as (
select
 DATE(PARSE_DATETIME('%Y-%m-%d %H:%M:%S', datetime_)),
  EXTRACT(HOUR FROM PARSE_DATETIME('%Y-%m-%d %H:%M:%S', datetime_)) AS hour,
COALESCE(
  CASE
      WHEN msisdn is not null THEN
        CASE WHEN msisdn like '628%' THEN
          CASE WHEN SUBSTR(msisdn,1,5) IN ('62855','62856','62857','62858','62814','62815','62816') THEN 'IM3'
            WHEN SUBSTR(msisdn,1,5) IN ('62895','62896','62897','62898','62899')THEN '3ID' ELSE null
          END
        ELSE 
          CASE WHEN SUBSTR(msisdn,1,3) IN ('855','856','857','858','814','815','816') THEN 'IM3'
            WHEN SUBSTR(msisdn,1,3) IN ('895','896','897','898','899')THEN '3ID' ELSE null
          END
        END 
      ELSE null
  END,
  CASE WHEN transactiontype like '3ID%' then '3ID'
    ELSE 'IM3' END
) AS brand,
  region,cluster,
  transactiontype,
  channel,
  statusdescription,
  finaltransactionstatus,
  productgroup,
  COUNT(DISTINCT transactionid)              AS trx_count,
  SUM(SAFE_CAST(amount_debitrp AS NUMERIC))  AS total_amount
FROM do_clean
WHERE 
rn = 1
GROUP BY All
),
d0_clean_ifrs as (
select *, row_number() over(partition by transaction_id order by datetime ) as rn
FROM `data-dtp-prd-aa1a.stg.ifrs_prepaid_salmo`
WHERE 
  cast(process_id as date) <= current_date() 
  -- and SUBSTR(msisdn,1,5) IN ('62855','62856','62857','62858','62814','62815','62816','62895','62896','62897','62898','62899') 
  AND DATE(PARSE_DATETIME('%Y-%m-%d %H:%M:%S', datetime)) 
      BETWEEN DATE_SUB(d0, INTERVAL 7 DAY) AND DATE_SUB(d0, INTERVAL 1 DAY) and   channel='Traditional'
-- and finaltransactionstatus in ('Completed')
),
hist_data_im3 as (
select
 DATE(PARSE_DATETIME('%Y-%m-%d %H:%M:%S', datetime)),
  EXTRACT(HOUR FROM PARSE_DATETIME('%Y-%m-%d %H:%M:%S', datetime)) AS hour,  
COALESCE(
  CASE
      WHEN msisdn is not null THEN
        CASE WHEN msisdn like '628%' THEN
          CASE WHEN SUBSTR(msisdn,1,5) IN ('62855','62856','62857','62858','62814','62815','62816') THEN 'IM3'
            WHEN SUBSTR(msisdn,1,5) IN ('62895','62896','62897','62898','62899')THEN '3ID' ELSE null
          END
        ELSE 
          CASE WHEN SUBSTR(msisdn,1,3) IN ('855','856','857','858','814','815','816') THEN 'IM3'
            WHEN SUBSTR(msisdn,1,3) IN ('895','896','897','898','899')THEN '3ID' ELSE null
          END
        END 
      ELSE null
  END,
  CASE WHEN transaction_type like '3ID%' then '3ID'
    ELSE 'IM3' END
) AS brand,
  region,cluster,
  transaction_type,
  channel,
  status_description,
  transaction_status as finaltransactionstatus,
  product_group,
  COUNT(DISTINCT transaction_id)              AS trx_count,
  SUM(SAFE_CAST(amount_debit AS NUMERIC))  AS total_amount
FROM d0_clean_ifrs
WHERE 
rn=1
GROUP BY All
)
select * from hist_data_3id  union all
select * from hist_data_im3 union all
select * from migrate ;

-- create or replace table `data-bi-prd-935c.bi_dev.20260415_nrt_mobo_rev` as
-- with reference as
-- (
-- select  	*
-- 			,row_number() over(partition by outlet_code,brand) rn
-- from 		data-dtp-prd-aa1a.stg.mobi_master_hierarchy_feed
-- where 		dt_id>="2026-04-15"
-- ),rev_base as 
-- (
-- SELECT fct.trx_dt_sk_id dt_id,ref.micro_cluster_name,'saldomoob' category,sum(fct.gross_revenue) rev
-- FROM data-dtptechm-prd-c7ca.dwh.revenue_base fct
-- left join reference ref on left(fct.ret_trx_msisdn,8)=ref.outlet_code
-- join data-dtp-prd-aa1a.stg.Migrated_microcluster mig on mig.mc=ref.micro_cluster_name
-- --join (select lpad(cast(ret_qr_code as string),8,'0') outlet_id from ⁠ data-dtp-prd-aa1a ⁠.stg.migrated_outlet) b on left(fct.ret_trx_msisdn,8)=b.outlet_id
-- WHERE TIMESTAMP_TRUNC(trx_dt_sk_id, DAY) >= TIMESTAMP('2026-04-16') 
-- and (fct.source_system_nm in ('SALMO','MOBO') or fct.source_channel = 'SALMO')
-- and revenue_book_incl_ind = 'INCLUDE'
-- group by 1,2
-- union all
-- --MOBO
-- SELECT fct.trx_dt_sk_id dt_id, ref.micro_cluster_name,'pretaps' category,sum(fct.gross_revenue) rev
-- FROM data-dtptechm-prd-c7ca.dwh.revenue_base fct
-- left join data-dtptechm-prd-c7ca.dwh.angie_hrchy_dim angie on fct.angie_channel_sk_id=angie.angie_hrchy_sk_id
-- left join reference ref on angie.partner_qr_cd=ref.outlet_code
-- join data-dtp-prd-aa1a.stg.Migrated_microcluster mig on mig.mc=ref.micro_cluster_name
-- --join (select lpad(cast(ret_qr_code as string),8,'0') outlet_id from ⁠ data-dtp-prd-aa1a ⁠.stg.migrated_outlet) b on angie.partner_qr_cd=b.outlet_id
-- WHERE TIMESTAMP_TRUNC(trx_dt_sk_id, DAY) >= TIMESTAMP("2026-04-01") 
-- -- and TIMESTAMP_TRUNC(trx_dt_sk_id, DAY) < TIMESTAMP('2026-04-16') 
-- and process_nm in ('SIM_DEMAND','RITA','VOUCHER_DEMAND')
-- AND (coalesce(fct.source_system_nm,'') not in ('SALMO','MOBO') OR coalesce(fct.source_channel,'') <> 'SALMO')
-- and revenue_book_incl_ind = 'INCLUDE'
-- group by 1,2
-- )
-- select 	dt_id,micro_cluster_name mc,category,sum(rev) rev
-- from 	rev_base
-- where 	1=1
-- group by all 
-- order by dt_id desc;


create or replace table `data-bi-prd-935c.bi_dev.20260415_nrt_mobo_rev` as
with reference as
(
select  *
 ,row_number() over(partition by outlet_code order by brand_norm) rn
from (select *,case when brand is null then 'Others' else brand end as brand_norm from data-dtp-prd-aa1a.stg.mobi_master_hierarchy_feed)
where dt_id<="2026-04-30"
),rev_base as
(
SELECT fct.trx_dt_sk_id dt_id,ref.micro_cluster_name,'saldomobo' category,sum(fct.gross_revenue) rev
FROM data-dtptechm-prd-c7ca.dwh.revenue_base fct
left join reference ref on left(fct.ret_trx_msisdn,8)=ref.outlet_code and rn=1
join data-dtp-prd-aa1a.stg.Migrated_microcluster mig on mig.mc=ref.micro_cluster_name
--join (select lpad(cast(ret_qr_code as string),8,'0') outlet_id from data-dtp-prd-aa1a.stg.migrated_outlet) b on left(fct.ret_trx_msisdn,8)=b.outlet_id
WHERE TIMESTAMP_TRUNC(trx_dt_sk_id, DAY) >= TIMESTAMP("2026-04-01")
and (fct.source_system_nm in ('SALMO','MOBO') or fct.source_channel = 'SALMO')
and revenue_book_incl_ind = 'INCLUDE'
group by 1,2

union all

--MOBO

SELECT fct.trx_dt_sk_id dt_id, ref.micro_cluster_name,'pretaps' category,sum(fct.gross_revenue) rev
FROM data-dtptechm-prd-c7ca.dwh.revenue_base fct
left join data-dtptechm-prd-c7ca.dwh.angie_hrchy_dim angie on fct.angie_channel_sk_id=angie.angie_hrchy_sk_id
left join reference ref on angie.partner_qr_cd=ref.outlet_code and rn=1
join data-dtp-prd-aa1a.stg.Migrated_microcluster mig on mig.mc=ref.micro_cluster_name
--join (select lpad(cast(ret_qr_code as string),8,'0') outlet_id from data-dtp-prd-aa1a.stg.migrated_outlet) b on angie.partner_qr_cd=b.outlet_id
WHERE TIMESTAMP_TRUNC(trx_dt_sk_id, DAY) >= TIMESTAMP("2026-04-01")
-- and TIMESTAMP_TRUNC(trx_dt_sk_id, DAY) <= TIMESTAMP("2026-04-15")
and process_nm in ('SIM_DEMAND','RITA','VOUCHER_DEMAND')
AND (coalesce(fct.source_system_nm,'') not in ('SALMO','MOBO') OR coalesce(fct.source_channel,'') <> 'SALMO')
and revenue_book_incl_ind = 'INCLUDE'
group by 1,2
)
select date(dt_id) dt_id,micro_cluster_name mc,category,sum(rev) rev
from rev_base
where 1=1
group by all