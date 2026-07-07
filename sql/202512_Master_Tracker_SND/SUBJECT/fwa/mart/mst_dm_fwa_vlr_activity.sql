DECLARE vdt_id DATE DEFAULT @vdt_id;

CREATE OR REPLACE TABLE `data-bi-prd-935c.bi_mart.temp_fwa_vlr_3id` as
WITH TRIVLRFWA AS (
  select
    a.dt_id,
    '3ID' brand,
    a.sbscrptn_ek_id,
    a.site_id,
    a.msisdn,
    a.tnr,
    a.ga_fu_dt
  from `data-bi-prd-935c.bi_mart.stg_vlr_site_tenure` a
  inner join (
    select distinct sbscrptn_ek_id 
    from `data-dtptechm-prd-c7ca.dwh.sbscrptn_attribs` sa 
    where (UPPER(sa.promo_desc) like '%FWA%' or UPPER(sa.call_plan_desc) like '%FWA%')
  ) b
  on cast(a.sbscrptn_ek_id as int) = b.sbscrptn_ek_id
  where a.dt_id = vdt_id
  and flag_subs='PREPAID'
),
outgoing as (
  select distinct load_dt_sk_id as dt_id, sbscrptn_ek_id, 1 flag_outgoing
  from `data-bi-prd-935c.bi_mart.project_rguog_subs_detail`
  where load_dt_sk_id = vdt_id
),
incoming as (
  select dt_id, sbscrptn_ek_id, 1 flag_incoming
  from `data-bi-prd-935c.bi_mart.stg_incoming`
  where dt_id = vdt_id
),
fnlvlract as (
  select 
    a.dt_id,
    '3ID' brand
    , case
        when flag_outgoing=1 and flag_incoming=1 then 'MO+MT'
        when flag_outgoing=1 then 'MO Only'
        when flag_incoming=1 then 'MT Only'
        else 'No Activity'
      end flag
    , case
      when tnr<=90 then 'a.<=90D'
      when tnr<=180 then 'b.91D - 180D'
      else 'c.>=181D'
    end tenure
    , a.sbscrptn_ek_id
    , a.msisdn
    , site_id
  from TRIVLRFWA a
  left join outgoing b
    on a.sbscrptn_ek_id=b.sbscrptn_ek_id and a.dt_id=b.dt_id
  left join incoming cb
    on a.sbscrptn_ek_id=cb.sbscrptn_ek_id and a.dt_id=cb.dt_id
  where a.dt_id = vdt_id
)
select * from fnlvlract
;

CREATE OR REPLACE TABLE `data-bi-prd-935c.bi_mart.temp_fwa_vlr_im3` as
WITH IM3FWAVLR AS (
  select 
    dt_id,
    'IM3' brand,
    usg_flag flag,
    case
      when date_diff(date(dt_id), date(first_rgu), day) <= 90 then 'a.<=90D'
      when date_diff(date(dt_id), date(first_rgu), day) <= 180 then 'b.91D - 180D'
      when date_diff(date(dt_id), date(first_rgu), day) > 180 then 'c.>=181D'
      else 'd.No FU'
    end tenure,
    cast(null as string) sbscrptn_ek_id,
    msisdn,
    site_id
  from `data-bi-prd-935c.bi_mart.vlr_activity_dly`
  where dt_id = vdt_id
  and svc_class_code in ('8153', '8157')
  and actvn_dt >= '2025-03-01'
  and subs_flag = 'Prepaid B2C'
)
select * from IM3FWAVLR;


DELETE FROM `data-bi-prd-935c.bi_mart.fwa_vlr_activity`
WHERE dt_id = vdt_id;

insert into `data-bi-prd-935c.bi_mart.fwa_vlr_activity`
select * from `data-bi-prd-935c.bi_mart.temp_fwa_vlr_3id`
union all
select * from `data-bi-prd-935c.bi_mart.temp_fwa_vlr_im3`;

drop table `data-bi-prd-935c.bi_mart.temp_fwa_vlr_3id`;
drop table `data-bi-prd-935c.bi_mart.temp_fwa_vlr_im3`;