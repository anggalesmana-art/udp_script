 DECLARE vdt_id DATE DEFAULT @vdt_id;

delete from `data-bi-prd-935c.bi_stg.stg_ggsn_vlr_hist` where created_dt_sk_id=vdt_id;

insert into `data-bi-prd-935c.bi_stg.stg_ggsn_vlr_hist`
with ggsn as
(	select 
	cast(created_dt_sk_id as date) as created_dt_sk_id, 
	sbscrptn_msisdn, 
	cast(null as string) as site_id ,
	calling_cell_id, 
	rat_type,
	cast(null as integer) as  sitefound_flag,
	cast((sum(coalesce(uplink_vol,0)+coalesce(downlink_vol,0))/(1024*1024))as numeric) as usage_mb,
	sum(session_duration) as session_dur,
	current_timestamp() as created_dtm,
	max(ggsn_record_close_dtm) as ggsn_record_close_dtm ---> v1.3.1 Digunakan untuk sorting the latest bisa usage per site sama 
	from `data-dtptechm-prd-c7ca.dwh.gprs_usage_fct` a
   where created_dt_sk_id = vdt_id
  and sbscrptn_msisdn is not null and calling_cell_id is not null
	group by 1,2,3,4,5,6
)
select 
cast(a.created_dt_sk_id as date) as created_dt_sk_id, 
	sbscrptn_msisdn, 
	b.site_id ,
	calling_cell_id, 
	rat_type,
	case when b.egci is not null then 1 else 0 end as sitefound_flag,
	usage_mb,
	session_dur,
	created_dtm,
	ggsn_record_close_dtm
 from ggsn a
inner join  `data-bi-prd-935c.bi_mart.site_ref_dim` b on a.calling_cell_id = b.egci 
and mth_sk_id=date_trunc(vdt_id,month);

create or replace table `data-bi-prd-935c.bi_stg.stg_ggsn_90d` cluster by site_id as
select sbscrptn_msisdn,site_id
from `data-bi-prd-935c.bi_stg.stg_ggsn_vlr_hist`
where created_dt_sk_id between date_sub(vdt_id,interval 91 day) and vdt_id
qualify row_number() over(partition by sbscrptn_msisdn order by created_dt_sk_id desc)=1;
