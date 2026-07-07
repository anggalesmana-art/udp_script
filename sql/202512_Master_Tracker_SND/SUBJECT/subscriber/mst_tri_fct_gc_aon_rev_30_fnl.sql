declare vdt_id date default @vdt_id;

--***
--3ID
--***

--********************
--RGU90 Gross Churn
--********************

--1. Prepare the staging to calculate the aging

--1a. First Usage table
create or replace table `data-bi-prd-935c.bi_stg`.tmp_fu_gc_30 as 
 select sbscrptn_ek_id , case when fu_dt = '9999-12-31' then null else fu_dt end fu_dt from(
 select distinct cast(sbscrptn_ek_id as string) sbscrptn_ek_id,
 least(coalesce(date(first_usage_dt),'9999-12-31'), least(coalesce(parse_date('%Y%m%d',cast(first_billing_usage_dt_sk_id as string)),'9999-12-31'), coalesce(date(any_event_first_usage_date),'9999-12-31'))) as fu_dt
 from `data-dtptechm-prd-c7ca.dwh`.sbscrptn_attribs)a;


--1b. Gross Add table
create or replace table `data-bi-prd-935c.bi_stg`.tmp_ga_gc_30 AS
 select distinct dt as ga_dt, cast(sbscrptn_ek_id as string) sbscrptn_ek_id
 from `data-bi-prd-935c.bi_mart`.fct_ioh_mvmnt_1_detail_dec21
 where tag = 'rgu30_gross_add' and dt between date('2021-10-01') and date('2021-12-31')
 union distinct
 select distinct ga_date as ga_dt, sbscrptn_ek_id
 from `data-bi-prd-935c.bi_mart`.project_ioh_fu_master_v2
 where ga_date >= '2022-01-01' and ga_date <= vdt_id;





--Table Summary I

create or replace table `data-bi-prd-935c.bi_stg`.tmp_gc_aon_rev_30 AS
select distinct dt, 'RGU30_Gross_Churn' as tag,
a.sbscrptn_ek_id,
case when ga_dt is not null then
 case
      when date_diff((a.dt - interval 30 day) , ga_dt,day) >= 0 and date_diff((a.dt - interval 30 day) , ga_dt,day) <= 29 then 'a.<=30D'
	  when date_diff((a.dt - interval 30 day) , ga_dt,day) >= 30 and date_diff((a.dt - interval 30 day) , ga_dt,day) <= 59 then 'b.<=60D'
	  when date_diff((a.dt - interval 30 day) , ga_dt,day) >= 60 and date_diff((a.dt - interval 30 day) , ga_dt,day) <= 89 then 'c.<=90D'
	  when date_diff((a.dt - interval 30 day) , ga_dt,day) >= 90 and date_diff((a.dt - interval 30 day) , ga_dt,day) <= 119 then 'd.<=120D'
	  when date_diff((a.dt - interval 30 day) , ga_dt,day) >= 120 and date_diff((a.dt - interval 30 day) , ga_dt,day) <= 179 then 'e.<=180D'
	  when date_diff((a.dt - interval 30 day) , ga_dt,day) >= 180  then 'f.>180D'
 else 'f.>180D' end 
else
case
      when date_diff((a.dt - interval 30 day) , fu_dt,day) >= 0 and date_diff((a.dt - interval 30 day) , fu_dt,day) <= 29 then 'a.<=30D'
	  when date_diff((a.dt - interval 30 day) , fu_dt,day) >= 30 and date_diff((a.dt - interval 30 day) , fu_dt,day) <= 59 then 'b.<=60D'
	  when date_diff((a.dt - interval 30 day) , fu_dt,day) >= 60 and date_diff((a.dt - interval 30 day) , fu_dt,day) <= 89 then 'c.<=90D'
	  when date_diff((a.dt - interval 30 day) , fu_dt,day) >= 90 and date_diff((a.dt - interval 30 day) , fu_dt,day) <= 119 then 'd.<=120D'
	  when date_diff((a.dt - interval 30 day) , fu_dt,day) >= 120 and date_diff((a.dt - interval 30 day) , fu_dt,day) <= 179 then 'e.<=180D'
	  when date_diff((a.dt - interval 30 day) , fu_dt,day) >= 180  then 'f.>180D'
 else 'f.>180D' end
 end as AON_slab,
coalesce(ga_dt, fu_dt) as ga_fu_dt
from `data-bi-prd-935c.bi_mart`.fct_ioh_rgu_NIK_movement a
left outer join `data-bi-prd-935c.bi_stg`.tmp_ga_gc_30 d on a.sbscrptn_ek_id = d.sbscrptn_ek_id
left outer join `data-bi-prd-935c.bi_stg`.tmp_fu_gc_30 e on a.sbscrptn_ek_id = e.sbscrptn_ek_id
where a.tag = 'rgu30_gross_churn' and a.dt = vdt_id;




--Creat favloc30 for Gross Churn

create or replace table `data-bi-prd-935c.bi_stg`.tmp_gc_attribs_rolling_30 AS
select distinct date_trunc(vdt_id,month) as mth, sbscrptn_ek_id, site_id
from 
(
 select a.sbscrptn_ek_id, site_id_30 as site_id, row_number () over (partition by a.sbscrptn_ek_id order by a.dt desc) rown
 from `data-bi-prd-935c.bi_mart`.ioh_subscriber_site_attribs_rolling a
 join `data-bi-prd-935c.bi_stg`.tmp_gc_aon_rev_30 b on a.sbscrptn_ek_id = b.sbscrptn_ek_id  and b.dt between date_trunc(vdt_id,month) and vdt_id
 and a.dt = b.dt - interval 30 day
 where a.dt = vdt_id - interval 30 day
) x where rown = 1;



--Dump the next table

create or replace table `data-bi-prd-935c.bi_stg`.tmp_gc_aon_rev_30_2 AS
--delete from `data-bi-prd-935c.bi_stg`.tmp_gc_aon_rev_30_2 a where a.dt = vdt_id;
--insert into `data-bi-prd-935c.bi_stg`.tmp_gc_aon_rev_30_2
select a.*, b.site_id
from `data-bi-prd-935c.bi_stg`.tmp_gc_aon_rev_30 a
left outer join `data-bi-prd-935c.bi_stg`.tmp_gc_attribs_rolling_30 b on a.sbscrptn_ek_id = b.sbscrptn_ek_id
where date_trunc(a.dt,month) = date_trunc(vdt_id,month);




--*************************************************
--Preparation to dump the ARPU of RGU30 Churn
--*************************************************

create or replace table `data-bi-prd-935c.bi_stg`.tmp_rev_gc_30_tmp as
select vdt_id as mth, a.sbscrptn_ek_id, cast(sum(revenue) as float64) as rev_m1, cast(0 as float64) as rev_m2, cast(0 as float64) as rev_m3
from `data-bi-prd-935c.bi_mart`.fct_cwn_rev_detail_fnl a
join 
(
 select distinct dt, sbscrptn_ek_id
 from `data-bi-prd-935c.bi_mart`.fct_ioh_rgu_NIK_movement
 where tag = 'rgu30_gross_churn' and dt = vdt_id
) b on a.sbscrptn_ek_id = b.sbscrptn_ek_id
where trx_dt_sk_id between (b.dt - interval 30 day) - interval 29 day
and b.dt - interval 30 day
group by 1,2;


insert into `data-bi-prd-935c.bi_stg`.tmp_rev_gc_30_tmp
select vdt_id as mth, a.sbscrptn_ek_id, 0 as rev_m1, sum(revenue) as rev_m2, 0 as rev_m3
from `data-bi-prd-935c.bi_mart`.fct_cwn_rev_detail_fnl a
join 
(
 select distinct dt, sbscrptn_ek_id
 from `data-bi-prd-935c.bi_mart`.fct_ioh_rgu_NIK_movement
 where tag = 'rgu30_gross_churn' and dt = vdt_id
) b on a.sbscrptn_ek_id = b.sbscrptn_ek_id
where trx_dt_sk_id between (b.dt - interval 30 day) - interval 59 day 
and (b.dt - interval 30 day) - interval 30 day
group by 1,2;

insert into `data-bi-prd-935c.bi_stg`.tmp_rev_gc_30_tmp
select vdt_id as mth, a.sbscrptn_ek_id, 0 as rev_m1, 0 as rev_m2, sum(revenue) as rev_m3
from `data-bi-prd-935c.bi_mart`.fct_cwn_rev_detail_fnl a
join 
(
 select distinct dt, sbscrptn_ek_id
 from `data-bi-prd-935c.bi_mart`.fct_ioh_rgu_NIK_movement
 where tag = 'rgu30_gross_churn' and dt = vdt_id
) b on a.sbscrptn_ek_id = b.sbscrptn_ek_id
where trx_dt_sk_id between (b.dt  - interval 30 day) - interval 89 day 
and (b.dt - interval 30 day) - interval 60 day
group by 1,2;

create or replace table `data-bi-prd-935c.bi_stg`.tmp_rev_gc_30 as
select mth, sbscrptn_ek_id, sum(rev_m1) as rev_m1, sum(rev_m2) as rev_m2, sum(rev_m3) as rev_m3
from `data-bi-prd-935c.bi_stg`.tmp_rev_gc_30_tmp a
group by 1,2;



--*************************
--RGU30 Churn with ARPU
--*************************

--drop table `data-bi-prd-935c.bi_mart`.fct_gc_aon_rev_30_fnl;
--create table `data-bi-prd-935c.bi_mart`.fct_gc_aon_rev_30_fnl
--with (appendonly=true, compresstype=zlib, compresslevel=3) AS
delete from `data-bi-prd-935c.bi_mart`.fct_gc_aon_rev_30_fnl where dt = vdt_id;
insert into `data-bi-prd-935c.bi_mart`.fct_gc_aon_rev_30_fnl
select a.*,
case when (rev_m1 + rev_m2 + rev_m3) = 0 then (rev_m1 + rev_m2 + rev_m3)
else (rev_m1 + rev_m2 + rev_m3)/(cnt_m1 + cnt_m2 + cnt_m3) end as churn_arpu
from
(
 select a.*,
 coalesce(b.rev_m1,0) as rev_m1,
 coalesce(b.rev_m2,0) as rev_m2,
 coalesce(b.rev_m3,0) as rev_m3,
 case when coalesce(b.rev_m1,0) = 0 then 0 else 1 end as cnt_m1,
 case when coalesce(b.rev_m2,0) = 0 then 0 else 1 end as cnt_m2,
 case when coalesce(b.rev_m3,0) = 0 then 0 else 1 end as cnt_m3
 from `data-bi-prd-935c.bi_stg`.tmp_gc_aon_rev_30_2 a
 left outer join `data-bi-prd-935c.bi_stg`.tmp_rev_gc_30 b on a.sbscrptn_ek_id = b.sbscrptn_ek_id and date_trunc(a.dt,month) = date_trunc(b.mth,month)
 where a.dt = vdt_id
) a;


