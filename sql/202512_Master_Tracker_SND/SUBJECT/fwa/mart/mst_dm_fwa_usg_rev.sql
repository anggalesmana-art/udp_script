DECLARE vdt_id DATE DEFAULT @vdt_id;

--3ID
delete from `data-bi-prd-935c.bi_mart.fwa_revenue_mart`
where dt_id = vdt_id
and brand = '3ID';

insert into `data-bi-prd-935c.bi_mart.fwa_revenue_mart`

WITH REVENUE3ID AS (
  select 
    date(fct.trx_dt_sk_id) dt_id,
    '3ID' brand,
    b.sbscrptn_msisdn msisdn,
    b.sbscrptn_ek_id,
    sa.call_plan_desc svc_cls_code_cp,
    b.site_id_dly  as site_id,
    case 
      when service_type_name in ('BROADBAND') then 
        case 
          when process_nm = 'SIM_DEMAND' and UPPER(product_name) in ( 'SP FWA S1','SP FWA S1 ORI','SP FWA S2 ORI') then 'FWA SIM'
          when UPPER(product_name) in (
          'BOOSTER 20GB OL', 'BOOSTER HIFI AIR 10GB', 'BOOSTER HIFI AIR 20GB', 'BOOSTER HIFI AIR 50GB', 'BOOSTER HIFI AIR 5GB', 'EVC HIFIAIR 125GB 30D',
          'EVC HIFIAIR 200GB 30D', 'EVC HIFIAIR 500GB 30D', 'FWA 15GB/BULAN', 'HAPPY 90GB (30GB PER BULAN)', 'HAPPY PRO 150GB OL', 'HAPPY PRO 25GB 30 HARI',
            'HAPPY PRO 25GB OL', 'HAPPY PRO 50GB 30 HARI', 'HAPPY PRO 75GB 30 HARI', 'HIFI AIR 125GB 30 HARI', 'HIFI AIR 150GB 30 HARI', 'HIFI AIR 200GB 30 HARI',
            'HIFI AIR 250GB 30 HARI', 'HIFI AIR 25GB 30 HARI', 'HIFI AIR 500GB 30 HARI', 'HIFI AIR 50GB 30 HARI', 'HIFI AIR 75GB 30 HARI', 'HIFI AIR 80GB 30 HARI',
            'MAU BOS15GB', 'MAU BOS20GB', 'MAU BOS5GB', 'MAU HIFIAIR 125GB 30D', 'MAU HIFIAIR 200GB 30D', 'MAU HIFIAIR 20GB EXTRA', 'MAU HIFIAIR 500GB 30D',
            'MAU HIFIAIR 50GB EXTRA', 'MAU HIFIAIR 75GB 30D', 'RITA HIFIAIR 125GB 30D', 'RITA HIFIAIR 200GB 30D', 'RITA HIFIAIR 20GB EXTRA', 'RITA HIFIAIR 500GB 30D',
            'RITA HIFIAIR 50GB EXTRA', 'RITA HIFIAIR 75GB 30D'
            ) then 'FWA PACK'
            when UPPER(product_name) like '%HIFI%AIR%' then 'FWA PACK'
        else 'REGULAR PACK' end
      else 'NON BROADBAND' 
    end as flag,
    source_mapping type,
    process_nm rev_code_prc,
    UPPER(product_name) as rev_code_prc_nm,
    1 validity_package, 
    cast(fct.netrevenue as numeric) revenue,
    current_timestamp() ppn_dtm 
  from (
    select * from `data-bi-prd-935c.bi_mart.fct_cwn_rev_detail`
    where trx_dt_sk_id = vdt_id
  ) fct
  left outer join (
    select * from `data-bi-prd-935c.bi_mart.ioh_subscriber_site_attribs_rolling`
    where date(dt) = vdt_id
  ) b
  on date(fct.trx_dt_sk_id) = date(b.dt) and cast(fct.sbscrptn_ek_id as int) = cast(b.sbscrptn_ek_id as int)
  join `data-dtptechm-prd-c7ca.dwh.sbscrptn_attribs` sa 
  on cast(fct.sbscrptn_ek_id as int) = cast(sa.sbscrptn_ek_id as int) AND (UPPER(sa.promo_desc) like '%FWA%' or UPPER(sa.call_plan_desc) like '%FWA%')      
)
select * from REVENUE3ID;

--IM3
delete from `data-bi-prd-935c.bi_mart.fwa_revenue_mart`
where dt_id = vdt_id
and brand = 'IM3';

insert into `data-bi-prd-935c.bi_mart.fwa_revenue_mart`
WITH REVENUEAFTER AS (
  select
    vdt_id dt_id,
    'IM3' brand,
    msisdn,
    cast(null as string) sbscrptn_ek_id,
    svc_class_code svc_cls_code_cp,
    site_id_favloc site_id,
    flag,
    kpi type,
    rev_code,
    rev_code_nm rev_code_prc_nm,
    validity_final validity_package,
    cast(sales_price as numeric) revenue,
    current_timestamp() ppn_dtm 
  from (
    select 
      a.*,
      case
        when regexp_contains(lower(package_family), 'hifi|air') and kpi!='VAS' then 'FWA DATA PACK'
        when kpi = 'REVENUE SP FWA' then 'FWA SIM'
        when (upper(kpi) not in ('REVENUE SP ZERO', 'REVENUE OLA', 'REVENUE PGI WA') and svc_typ = 'DATA' and regexp_contains(coalesce(lower(revenue_trigger),''),'y4|adjustment') = False and kpi!='ALL PPU') then 'REGULAR PACK'
        else 'NON BROADBAND'
      end as flag
    from `data-dtp-prd-aa1a.sor.fact_revenue_dashboard_extended` a
    where date(a.dt_id) = vdt_id
    and kpi!='MARKUP PULSA'
      and a.svc_class_code in (
      '8157',
      '8153'
    )
  ) a
)
select * from REVENUEAFTER;