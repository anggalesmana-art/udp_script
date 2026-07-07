declare vdt_id date default @vdt_id; 

create or replace table `data-bi-prd-935c.bi_mart`.tmp_inj_vo_foss_{{ vdt_id }} as
select voucher_sn, organization_id, product_name, dt_id, priority, 'IM3' brand
    from 
(
select 
    sno as voucher_sn, dealer as organization_id, 
    program_name as product_name,  dt_id, 4 as priority,
    row_number() over(partition by sno order by dt_id desc) rn
from `data-bi-prd-935c.bi_mart.foss_vo_mth` 
where mth_id = date_trunc(vdt_id,month)
)a 
where rn = 1;


--temp tagging vo salmo
create or replace table `data-bi-prd-935c.bi_mart`.tmp_inj_vo_salmo_{{ vdt_id }} as
select voucher_sn, channel, organization_id, product_name, amount_debit, main_price, dt_id, 2 as priority, brand
from (
select bill_number voucher_sn, channel, organization_id, product_name, amount_debit, main_price, dt_id, brand,
row_number() over(partition by bill_number
      , case
        when lower(channel) in ('direct') then 'DSF'
        when lower(channel) in ('traditional') then 'Traditional'
        else 'modern' end
     order by completion_date desc, amount_debit desc) rn
from `data-bi-prd-935c.bi_mart`.sellout_salmo_dly
  where dt_id between date_trunc(vdt_id,month) and vdt_id
    and (lower(transaction_type) like '%voucher%' or lower(transaction_type) like '%unlock%')
) a
where rn=1
;

--temp tagging vo tag
create or replace table `data-bi-prd-935c.bi_mart`.tmp_inj_vo_tag_{{ vdt_id }} as
select serial_number,organization_id,date(dt_id) dt_id, dt_time, 1 as priority, brand
from (
select serial_number, id_outlet organization_id,dt_id,`datetime` dt_time, brand,
row_number() over(partition by serial_number order by `datetime` desc) rn
from `data-dtp-prd-aa1a.stg`.mobo_indosat_voucher_tagging
where date(dt_id) between date_trunc(vdt_id,month) and vdt_id
) a
where rn=1;

--temp tagging vo ori
create or replace table `data-bi-prd-935c.bi_mart`.tmp_inj_vo_ori_sellin_{{ vdt_id }} as
select sno,organization_id,dt_sellin dt_id,'SELLIN' tag_type, 3 as priority, brand
from `data-bi-prd-935c.bi_mart`.foss_vo_ori_sellin_mth
where mth_id=date_trunc(vdt_id,month)
and organization_id is not null and dt_sellin is not null
;

--temp table tagging mtd
create or replace table `data-bi-prd-935c.bi_mart`.tmp_vo_tagging_{{ vdt_id }} as
select sno,organization_id,dt_id,tag_type,date_trunc(vdt_id,month) mth_id, brand
from (
select sno,organization_id,dt_id,tag_type, brand, 
row_number() over(partition by sno, brand order by priority asc) rn
from (
select sno,organization_id,dt_id,tag_type, priority, brand
from `data-bi-prd-935c.bi_mart`.tmp_inj_vo_ori_sellin_{{ vdt_id }}
union all
select serial_number,organization_id,dt_id,'TAGGING' tag_type, priority, brand
from `data-bi-prd-935c.bi_mart`.tmp_inj_vo_tag_{{ vdt_id }}
union all
select voucher_sn,organization_id,dt_id,'INJECT' tag_type, priority, brand
from `data-bi-prd-935c.bi_mart`.tmp_inj_vo_salmo_{{ vdt_id }}
union all 
select voucher_sn,organization_id,dt_id,'ALLOC' tag_type, priority, brand
from `data-bi-prd-935c.bi_mart`.tmp_inj_vo_foss_{{ vdt_id }}) a
) a
where rn=1;

--insert vo tagging
delete from `data-bi-prd-935c.bi_mart`.vo_tagging where mth_id = date_trunc(vdt_id,month);

insert into `data-bi-prd-935c.bi_mart`.vo_tagging
--create table `data-bi-prd-935c.bi_mart`.vo_tagging as
select sno,organization_id,dt_id,tag_type, date_trunc(vdt_id,month) mth_id, brand
from (
select sno,organization_id,dt_id,tag_type, brand, row_number() over(partition by sno order by dt_id desc nulls last) rn
from (
select * from `data-bi-prd-935c.bi_mart`.vo_tagging
where mth_id=date_trunc(vdt_id - interval 1 month,month)
union all
select * from `data-bi-prd-935c.bi_mart`.tmp_vo_tagging_{{ vdt_id }}) a) a
where rn=1;

--with FDV

delete from `data-bi-prd-935c.bi_mart`.seratus_uro_inject_detail_trx_fdv where dt_id between date_trunc(vdt_id,month) and vdt_id;

insert into `data-bi-prd-935c.bi_mart`.seratus_uro_inject_detail_trx_fdv
--create table `data-bi-prd-935c.bi_mart`.seratus_uro_inject_detail_trx_fdv as
select a.organization_id,b_msisdn,trx_type,amount_debit,main_price,a.transaction_id,
case when a.b_msisdn=b.msisdn and a.transaction_id=b.transaction_id then 'NEW' else 'OLD' end flag_sp,a.dt_id, a.brand
from
(
  select dt_id,organization_id,b_msisdn,'SP' trx_type,cast(amount_debit as numeric) amount_debit,cast(main_price as numeric) main_price,
  transaction_id, brand
  from `data-bi-prd-935c.bi_mart`.sellout_salmo_dly
  where dt_id between date_trunc(vdt_id,month) and vdt_id 
  and (lower(transaction_type) like '%package%' or lower(transaction_type) like '%reload%' 
      or lower(transaction_type) like '%frc%' or lower(transaction_type) like '%pulsa%'
      )
  and lower(channel)='traditional'
union all
  select date(transactiondate),b.organization_id,concat('62',pm_red_msisdn) b_msisdn,'VOUCHER' trx_type,mobo_inj_sales_price,mobo_inj_main_price,
  mobo_trx_id, brand
  from `data-dtp-prd-aa1a.sor`.fdv_mobo_pm_join_match a
  left join (select sno,organization_id from `data-bi-prd-935c.bi_mart`.vo_tagging
  where mth_id=date_trunc(vdt_id,month)) b
  on a.pm_voucher_sn=b.sno
  where date(transactiondate) between date_trunc(vdt_id,month)
  and vdt_id and category='MOBO' and pm_voucher_status = 'U'
union all
  select date(transactiondate),b.organization_id,concat('62',pm_red_msisdn) b_msisdn,'VOUCHER' trx_type,cast(mobo_inj_sales_price as numeric)mobo_inj_sales_price ,cast(mobo_inj_main_price as numeric)mobo_inj_main_price,
  mobo_trx_id, brand
  from `data-dtp-prd-aa1a.sor`.fdv_mobo_pm_join_match_3id a
  left join (select sno,organization_id from `data-bi-prd-935c.bi_mart`.vo_tagging
  where mth_id=date_trunc(vdt_id,month)) b
  on a.pm_voucher_sn=b.sno
  where date(transactiondate) between date_trunc(vdt_id,month)
  and vdt_id and category='MOBO' and pm_voucher_status = 'U'
union all
  select date(transactiondate),b.organization_id,concat('62',pm_red_msisdn) b_msisdn,'VOUCHER RLD' trx_type,mobo_inj_sales_price,mobo_inj_main_price,
  mobo_trx_id, brand
  from `data-dtp-prd-aa1a.sor`.fdv_mobo_pm_join_match_reload a
  left join (select sno,organization_id from `data-bi-prd-935c.bi_mart`.vo_tagging
  where mth_id=date_trunc(vdt_id,month)) b
  on a.pm_voucher_sn=b.sno
  where date(transactiondate) between date_trunc(vdt_id,month)
  and vdt_id and category='MOBO' and pm_voucher_status = 'U'
union all
  select parse_date('%Y%m%d',transactiondate),b.organization_id,concat('62',pm_red_msisdn) b_msisdn,'VOUCHER ORI' trx_type,
  inj_sales_price,inj_main_price,inj_trx_id,brand
  from `data-dtp-prd-aa1a.smy`.smy_dv_redemption a
  join (select sno,organization_id from `data-bi-prd-935c.bi_mart`.vo_tagging
  where mth_id=date_trunc(vdt_id,month)) b
  on a.pm_voucher_sn=b.sno
  where parse_date('%Y%m%d',transactiondate) between date_trunc(vdt_id,month) and vdt_id and pm_voucher_status = 'U'
  and prc_dt between timestamp(date_trunc(vdt_id,month)) and timestamp(vdt_id + interval 1 month)
) a
left join 
(
  select msisdn,organization_id,transaction_id from `data-bi-prd-935c.bi_mart`.first_inj_mth
  where mth_id=date_trunc(vdt_id,month)
) b 
on a.b_msisdn=b.msisdn and a.transaction_id=b.transaction_id
join 
  (
    select outlet_code, brand from `data-dtp-prd-aa1a.stg`.mobi_master_hierarchy_feed
    where dt_id between timestamp(vdt_id - interval 30 day)
    and timestamp(vdt_id + interval 1 day) and channel='Traditional' group by 1,2
  ) c 
on a.organization_id=c.outlet_code and a.brand=c.brand;

DROP TABLE IF EXISTS `data-bi-prd-935c.bi_mart`.tmp_inj_vo_salmo_{{ vdt_id }};
DROP TABLE IF EXISTS `data-bi-prd-935c.bi_mart`.tmp_inj_vo_tag_{{ vdt_id }};
DROP TABLE IF EXISTS `data-bi-prd-935c.bi_mart`.tmp_inj_vo_ori_sellin_{{ vdt_id }};
DROP TABLE IF EXISTS `data-bi-prd-935c.bi_mart`.tmp_vo_tagging_{{ vdt_id }};
DROP TABLE IF EXISTS `data-bi-prd-935c.bi_mart`.tmp_inj_vo_foss_{{ vdt_id }};
