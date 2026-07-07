DECLARE vdt_id DATE DEFAULT @vdt_id;

CREATE OR REPLACE TABLE `data-bi-prd-935c.bi_mart.temp_fwa_usage_branch_im3` as
SELECT
  mth_id dt_id,
  'IM3' as brand,
  site_id,
  sales_area branch,
  cast(sum(vol_2g + vol_3g + vol_4g)/(1024*1024*1024) as numeric) vol_gb
FROM `data-bi-prd-935c.bi_mart.ggsn_rg_dly` a
INNER JOIN
(
  select
    mth_id,
    a.site_id,
    msisdn,
    sales_area
  from (
    select distinct date(dt_id) as mth_id, msisdn, site_id_90 site_id
    from `data-bi-prd-935c.bi_mart.rgs_all_nogovt_dly`
    where date(dt_id) = vdt_id
    and svc_class_code in ('8153','8157')
    and actvn_dt >= '2025-03-01'
  ) a
  left join `data-bi-prd-935c.bi_mart.ref_site` b
  on a.site_id = b.site_id
) b on a.msisdn = b.msisdn and date(a.dt_id) = date(b.mth_id)
WHERE date(a.dt_id) = vdt_id
AND rating_group NOT IN ('23121', '55003', '70091')
GROUP BY 1,2,3,4
order by 1,2,3;

CREATE OR REPLACE TABLE `data-bi-prd-935c.bi_mart.temp_fwa_usage_branch_3id` as
select
  date(created_dt_sk_id) dt_id,
  '3ID' brand,
  physical_site_id site_id,
  sales_area branch,
  cast(sum(usage_vol)/1024 as numeric) as usage_fb
from `data-dtptechm-prd-c7ca.dwh.ioh_ggsn_usage_traffic_subs_detail` a
inner join
(
select distinct sbscrptn_ek_id 
from `data-dtptechm-prd-c7ca.dwh.sbscrptn_attribs` sa 
where (UPPER(sa.promo_desc) like '%FWA%' or UPPER(sa.call_plan_desc) like '%FWA%')
) b on cast(a.sbscrptn_ek_id as int) = b.sbscrptn_ek_id
left join `data-bi-prd-935c.bi_mart.ref_site_h3i` c
on a.physical_site_id=c.site_id
where date(a.created_dt_sk_id) = vdt_id
group by 1,2,3,4;

DELETE FROM `data-bi-prd-935c.bi_mart.smy_fwa_usage_branch`
WHERE dt_id = vdt_id;

insert into `data-bi-prd-935c.bi_mart.smy_fwa_usage_branch`
select * from `data-bi-prd-935c.bi_mart.temp_fwa_usage_branch_im3`
union all
select * from `data-bi-prd-935c.bi_mart.temp_fwa_usage_branch_3id`;

drop table `data-bi-prd-935c.bi_mart.temp_fwa_usage_branch_im3`;
drop table `data-bi-prd-935c.bi_mart.temp_fwa_usage_branch_3id`;