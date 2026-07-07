DECLARE vdt_id DATE DEFAULT @vdt_id;

delete from `data-bi-prd-935c.bi_mart.fwa_rgu90_mart`
where dt_id = vdt_id;

insert into `data-bi-prd-935c.bi_mart.fwa_rgu90_mart`
WITH IM3FWARGU90FNL AS (
  select 
    distinct 
    'IM3' brand,
    a.msisdn, 
    cast(null as string) sbscrptn_ek_id,
    a.actvn_dt,
    a.first_rgu,
    a.site_id,
    current_timestamp() ppn_dtm,
    vdt_id dt_id
  ---from biadm.umr_rgu_90d_imei_nik a --> ini untuk akhir bulan
  from (
    select * from `data-bi-prd-935c.bi_mart.fact_rgu_90d_mtd`
    where dt_id = vdt_id
  ) a
  join (
    select * from `data-dtp-prd-aa1a.smy.ar_cst_dly_smy`
    where date(dt_id) = vdt_id
    and svc_class_code IN ('8153','8157')
  ) b 
  ON a.dt_id = date(b.dt_id) and a.msisdn = b.msisdn
  where a.actvn_dt >= '2025-03-01'
),
TRIFWARGU90 AS (
  select
    a.sbscrptn_ek_id,
    a.site_id
  from `data-bi-prd-935c.bi_mart.fct_rgu90_aging_circle_arpu` a 
  join `data-bi-prd-935c.bi_mart.fwa_subs` sa on cast(a.sbscrptn_ek_id as int) = sa.sbscrptn_ek_id
  left outer join `data-bi-prd-935c.bi_mart.ref_site_h3i` c
  on case 
      when length(a.site_id) <= 5 then LPAD(a.site_id,6,'0') 
      else a.site_id 
      end = 
    case 
      when length(c.site_id) <= 5 then LPAD(c.site_id,6,'0') 
      else c.site_id 
    end
  where 
  a.dt = vdt_id
),
TRIFWARGU90FNL AS ( 
  select
    '3ID' brand,
    b.sbscrptn_msisdn,
    a.sbscrptn_ek_id,
    date(b.activation_dtm) actvn_dt,
    date(b.first_usage_dt) first_rgu,
    a.site_id,
    current_timestamp() ppn_dtm,
    vdt_id dt_id
  from TRIFWARGU90 a 
  left join `data-dtptechm-prd-c7ca.dwh.sbscrptn_attribs` b 
  on cast(a.sbscrptn_ek_id as int) = b.sbscrptn_ek_id and (upper(b.promo_desc) like '%FWA%'  or UPPER(b.call_plan_desc) like '%FWA%')
)
select * from IM3FWARGU90FNL
union all 
select * from TRIFWARGU90FNL
;