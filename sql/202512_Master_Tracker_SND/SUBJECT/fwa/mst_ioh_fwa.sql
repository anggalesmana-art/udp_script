declare vdt_id date default @vdt_id;

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where  kpi = 'revenue_fwa' and dt_id = vdt_id ;
insert into `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail 
-- FWA REVENUE
select 
  brand,
  'site' level,
  site_id level_value,
  cast(sum(revenue) as numeric) values,
  'mtd' time_flag,
  TIMESTAMP(CURRENT_DATETIME('UTC+7')) AS  insert_date,
  'revenue_fwa' kpi,
  vdt_id dt_id
from `data-bi-prd-935c.bi_dm.smy_fwa_revenue_sitewise` a
where dt_id between date_trunc(vdt_id,month) and vdt_id
group by all;


delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where  kpi = 'vlr_fwa' and dt_id = vdt_id ;
insert into `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail 
-- FWA VLR
select 
  brand,
  'site' level,
  site_id level_value,
  cast(sum(subs)/(cast(format_date('%d', vdt_id) as int64)) as numeric) values,
  'avg' time_flag,
  TIMESTAMP(CURRENT_DATETIME('UTC+7')) AS  insert_date,
  'vlr_fwa' kpi,
  vdt_id dt_id
from 
  (
    SELECT 
      dt_id,
      brand,
      site_id,
      count(msisdn) subs
    FROM `data-bi-prd-935c.bi_dm.fwa_vlr_activity` a
    where dt_id between date_trunc(vdt_id,month) and vdt_id
    group by all
  ) xx
group by all
;
