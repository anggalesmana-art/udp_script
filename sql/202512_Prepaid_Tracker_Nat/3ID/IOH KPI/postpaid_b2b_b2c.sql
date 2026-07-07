DECLARE vdt_id DATE DEFAULT @vdt_id;

delete from `data-bi-prd-935c.bi_mart.dim_ioh_b2b_postpaid` where date_trunc(dt,MONTH) = date_trunc(vdt_id,MONTH);

insert into `data-bi-prd-935c.bi_mart.dim_ioh_b2b_postpaid`
with subs as (select * from `data-dtptechm-prd-c7ca.dwh.sbscrptn_attribs`)
select distinct cast(vdt_id as date) as dt, cast(a.sbscrptn_ek_id as string)
from subs a
left join `data-dtptechm-prd-c7ca.dwh.channel_dim` cd on cd.channel_sk_id = a.mp3_Channel_sk_id 
join `data-dtptechm-prd-c7ca.dwh.rprt_fltr_ref_ctgry` rprt on cd.channel_id = rprt.ref_cd and rprt.ref_type_cd = 'MP3' and rprt.ctgry_ref_chld = '3 BUSINESS';


--Postpaid B2B & B2C

delete from `data-bi-prd-935c.bi_mart.fct_postpaid_b2b_b2c` where dt = vdt_id;

insert into `data-bi-prd-935c.bi_mart.fct_postpaid_b2b_b2c`
with master as
(
select distinct a.*, case when b.sbscrptn_ek_id is not null then 'B2B' else 'B2C' end as Subs_Segment,
ROW_NUMBER() OVER (PARTITION BY a.sbscrptn_ek_id order by created_dtm desc) AS row_num
from `data-bi-prd-935c.bi_mart.master_postpaid_closing_subs` a
--left outer join `data-bi-prd-935c.bi_mart.dim_ioh_B2B` b on a.sbscrptn_ek_id = b.sbscrptn_ek_id and substr(a.dt,1,6) = substr(b.dt,1,6)
left outer join `data-bi-prd-935c.bi_mart.dim_ioh_b2b_postpaid` b on cast(a.sbscrptn_ek_id as string) = cast(b.sbscrptn_ek_id as string) and date_trunc(a.dt,MONTH)=date_trunc(b.dt,MONTH) --change start on 01 Jan 2023
where a.dt = vdt_id 
)
select dt, sbscrptn_ek_id, sbscrptn_msisdn, product_id, activation_dtm, created_dtm, subs_segment from master where row_num=1;


delete from `data-bi-prd-935c.bi_mart.fct_ioh_addition_kpi` where dt = vdt_id and kpi_code in
(
 'EOP_POSTPAID_B2C',
 'EOP_POSTPAID_B2B',
 'GA_POSTPAID_B2C',
 'GA_POSTPAID_B2B'
);

insert into `data-bi-prd-935c.bi_mart.fct_ioh_addition_kpi`
select cast(vdt_id as date) as dt,
'H3I' as entity,
case when subs_segment = 'B2C' then 'EOP_POSTPAID_B2C' else 'EOP_POSTPAID_B2B' end as kpi_code, 
'IOH' as definition, 
cast(vdt_id as date) as date, 
count(distinct a.sbscrptn_ek_id) as subs
from `data-bi-prd-935c.bi_mart.fct_postpaid_b2b_b2c` a
where dt = vdt_id
group by 1,2,3,4,5

union all

select cast(vdt_id as date)  as dt,
'H3I' as entity,
case when a.subs_segment = 'B2C' then 'GA_POSTPAID_B2C' else 'GA_POSTPAID_B2B' end as kpi_code, 
'IOH' as definition, 
cast(vdt_id as date),
count(distinct a.sbscrptn_ek_id) as value
from `data-bi-prd-935c.bi_mart.fct_postpaid_b2b_b2c` a
left outer join `data-bi-prd-935c.bi_mart.fct_postpaid_b2b_b2c` b on cast(a.sbscrptn_ek_id as string) = cast(b.sbscrptn_ek_id as string) and a.subs_segment = b.subs_segment
and b.dt = DATE_SUB(date_trunc(vdt_id, MONTH), INTERVAL 1 DAY)
where a.dt = vdt_id and b.sbscrptn_ek_id is null
group by 1,2,3,4,5;


delete from `data-bi-prd-935c.bi_mart.project_ioh_kpi_daily_tracker_national_wise` where load_dt_sk_id = vdt_id and kpi_code in
(
 'EOP_POSTPAID_B2C',
 'EOP_POSTPAID_B2B',
 'GA_POSTPAID_B2C',
 'GA_POSTPAID_B2B' 
);

insert into `data-bi-prd-935c.bi_mart`.project_ioh_kpi_daily_tracker_national_wise
select a.dt as load_dt_sk_id, a.entity, a.kpi_code, a.definition, a.date, a.value
from `data-bi-prd-935c.bi_mart.fct_ioh_addition_kpi` a
where a.kpi_code in ('EOP_POSTPAID_B2C', 'EOP_POSTPAID_B2B', 'GA_POSTPAID_B2C', 'GA_POSTPAID_B2B')
and dt = vdt_id;