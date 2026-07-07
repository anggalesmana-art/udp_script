declare vdt_id date default @vdt_id;
--***
--3ID
--***

--********************
--RGU90 Gross Churn
--********************

--1. Prepare the staging to calculate the aging

--1a. First Usage table
create or replace table `data-bi-prd-935c.bi_stg`.tmp_fu_cb_30 AS
 select sbscrptn_ek_id , case when fu_dt = '9999-12-31' then null else fu_dt end fu_dt from(
 select distinct cast(sbscrptn_ek_id as string) sbscrptn_ek_id,
 least(coalesce(date(first_usage_dt),'9999-12-31'), least(coalesce(parse_date('%Y%m%d',cast(first_billing_usage_dt_sk_id as string)),'9999-12-31'), coalesce(date(any_event_first_usage_date),'9999-12-31'))) as fu_dt
 from `data-dtptechm-prd-c7ca.dwh`.sbscrptn_attribs)a;


--1b. Gross Add table
 create or replace table `data-bi-prd-935c.bi_stg`.tmp_ga_cb_30 as
 select distinct dt as ga_dt, cast(sbscrptn_ek_id as string) sbscrptn_ek_id
 from `data-bi-prd-935c.bi_mart`.fct_ioh_mvmnt_1_detail_dec21
 where tag = 'rgu30_gross_add' and dt between date('2021-10-01') and date('2021-12-31')
 union distinct
 select distinct ga_date as ga_dt, sbscrptn_ek_id
 from `data-bi-prd-935c.bi_mart`.project_ioh_fu_master_v2
 where ga_date >= '2022-01-01' and ga_date <= vdt_id;




create or replace table `data-bi-prd-935c.bi_stg`.tmp_cb_30_favloc
 AS
select distinct dt, sbscrptn_ek_id, site_id_30 as site_id
from `data-bi-prd-935c.bi_mart.ioh_subscriber_site_attribs_rolling`
where dt = vdt_id ;


--Table Summary I

--drop table `data-bi-prd-935c.bi_mart`.fct_cb_aon_rev_30;
--create table `data-bi-prd-935c.bi_mart`.fct_cb_aon_rev_30
-- AS
delete from `data-bi-prd-935c.bi_mart`.fct_cb_aon_rev_30 where dt = vdt_id;
insert into `data-bi-prd-935c.bi_mart`.fct_cb_aon_rev_30
select distinct a.dt, 'RGU30_Churn_Back' as tag,
a.sbscrptn_ek_id,
f.site_id,
case when ga_dt is not null then
 case
      when date_diff(a.dt,ga_dt,day) >= 0 and date_diff(a.dt,ga_dt,day) <= 29 then 'a.<=30D'
	  when date_diff(a.dt,ga_dt,day) >= 30 and date_diff(a.dt,ga_dt,day) <= 59 then 'b.<=60D'
	  when date_diff(a.dt,ga_dt,day) >= 60 and date_diff(a.dt,ga_dt,day) <= 89 then 'c.<=90D'
	  when date_diff(a.dt,ga_dt,day) >= 90 and date_diff(a.dt,ga_dt,day) <= 119 then 'd.<=120D'
	  when date_diff(a.dt,ga_dt,day) >= 120 and date_diff(a.dt,ga_dt,day) <= 179 then 'e.<=180D'
	  when date_diff(a.dt,ga_dt,day) >= 180  then 'f.>180D'
 else 'f.>180D' end 
else
case
      when date_diff(a.dt,fu_dt,day) >= 0 and date_diff(a.dt,fu_dt,day) <= 29 then 'a.<=30D'
	  when date_diff(a.dt,fu_dt,day) >= 30 and date_diff(a.dt,fu_dt,day) <= 59 then 'b.<=60D'
	  when date_diff(a.dt,fu_dt,day) >= 60 and date_diff(a.dt,fu_dt,day) <= 89 then 'c.<=90D'
	  when date_diff(a.dt,fu_dt,day) >= 90 and date_diff(a.dt,fu_dt,day) <= 119 then 'd.<=120D'
	  when date_diff(a.dt,fu_dt,day) >= 120 and date_diff(a.dt,fu_dt,day) <= 179 then 'e.<=180D'
	  when date_diff(a.dt,fu_dt,day) >= 180  then 'f.>180D'
 else 'f.>180D' end
 end as AON_slab,
coalesce(ga_dt, fu_dt) as ga_fu_dt
from `data-bi-prd-935c.bi_mart`.fct_ioh_rgu_NIK_movement a
left outer join `data-bi-prd-935c.bi_stg`.tmp_ga_cb_30 d on a.sbscrptn_ek_id = d.sbscrptn_ek_id
left outer join `data-bi-prd-935c.bi_stg`.tmp_fu_cb_30 e on a.sbscrptn_ek_id = e.sbscrptn_ek_id
left outer join `data-bi-prd-935c.bi_stg`.tmp_cb_30_favloc f on a.sbscrptn_ek_id = f.sbscrptn_ek_id
where a.tag = 'rgu30_churn_back' and a.dt = vdt_id;