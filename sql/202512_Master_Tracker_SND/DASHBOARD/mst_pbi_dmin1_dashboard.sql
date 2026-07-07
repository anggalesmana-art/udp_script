-- DECLARE v_dt DATE DEFAULT PARSE_DATE('%Y%m%d', '20251214');
-- DECLARE v_dt DATE DEFAULT PARSE_DATE('%Y%m%d', FORMAT_DATE('%Y%m%d', DATE_SUB(CURRENT_DATE(), INTERVAL 2 DAY)));
DECLARE v_dt DATE default @vdt_id;
DECLARE v_dt_month_start DATE default DATE_TRUNC(v_dt, MONTH);
DECLARE v_dt_m1 DATE default DATE_SUB(v_dt, INTERVAL 1 MONTH);
DECLARE v_dt_month_start_m1 DATE default DATE_TRUNC(v_dt_m1, MONTH);
DECLARE v_dt_m2 DATE default DATE_SUB(v_dt, INTERVAL 2 MONTH);
DECLARE v_dt_month_start_m2 DATE default DATE_TRUNC(v_dt_m2, MONTH);
DECLARE v_dt_m1_eom DATE default LAST_DAY(v_dt_m1);
DECLARE v_dt_m2_eom DATE default LAST_DAY(v_dt_m2);
DECLARE v_dt_yyyymm INT64 default CAST(FORMAT_DATE('%Y%m', v_dt) AS INT64);
DECLARE v_report_mth STRING default FORMAT_DATE('%Y%m', v_dt);
DECLARE v_report_dt STRING default FORMAT_DATE('%Y%m%d', v_dt);

-- create or replace table `data-bi-prd-935c.bi_dash`.pbi_mart_dmin1_dashboard as

truncate table `data-bi-prd-935c.bi_dash`.pbi_mart_dmin1_dashboard;

insert into `data-bi-prd-935c.bi_dash`.pbi_mart_dmin1_dashboard
with  b as  ( 
              select 
                id,
                nm,
                flag,
                kec_unik,
                'IM3' brand
              from `data-bi-prd-935c.bi_snd.pre_ref_lowlevel_mth_im3`
              where cast(mth as string) = v_report_mth
              union all
              select 
                id,
                id_name,
                flag,
                kec_unik,
                '3ID' brand
              from `data-bi-prd-935c.bi_snd.pre_ref_lowlevel_mth_3id`
              where format_date('%Y%m',mth_id) = v_report_mth
              and flag in ('SITE','OUTLET-NBS')
            ),
      c as  (      
              select 
                  *
              from `data-bi-prd-935c.bi_snd.pre_ref_hirarki_territory_ioh` p
              where mth = cast(v_report_mth as int)
            ),
      ref_3id_primary as  ( 
                            select  distinct 
                                    a.id pt_id,
                                    c.circle, 
                                    c.region, 
                                    c.area, 
                                    c.branch,
                                    c.mc_ts
                            from `data-bi-prd-935c.bi_snd.pre_ref_lowlevel_mth_3id` a
                            left join ( select distinct pt_id, mc_ts, branch, area, region, circle from c ) c
                            on c.pt_id = a.id
                            where format_date('%Y%m',mth_id) = v_report_mth
                            and flag in ('PARTNER')
                          )

select 
    v_report_dt as_of_dt,
    c.circle,
    c.region,
    c.area,
    c.branch,
    c.mc_ts,
    c.pt_id,
    c.kecamatan,
    (case
        when xx.kpi in ('quro','quro_pjp') then 'QURO'
        when xx.kpi in ('osa') then 'OSA'
        when xx.kpi in ('surv_m2') then 'M2S'
        when xx.kpi in ('trade_supply') then 'Trade Supply'
        when xx.kpi in ('secondary_trad') then 'Secondary'
        when xx.kpi in ('RGUGA_Trade','rgu_ga_trad') then 'RGUGA-Trad'
        when xx.kpi in ('sso_pjp','sso_pjp_dly') then 'SSO'
        when xx.kpi in ('trade_demand') then 'Trade Demand'
        when xx.kpi in ('primary_trad') then 'Primary'
        when xx.kpi in ('uro_pjp','uro_all') then 'URO'
        when xx.kpi in ('tertiary_trad') then 'Tertiary B#'
        when xx.kpi in ('qsso_m0','qsso') then 'QSSO'
        when xx.kpi in ('tot_rev_mtd','tot_rev_all') then 'Prepaid Revenue'
        when xx.kpi in ('stock_with_outlet') then 'Stock Outlet'
        when xx.kpi in ('rguga_fwa','RGUGA-FWA') then 'RGUGA-FWA'
    end) parameter,
	xx.brand,
	sum(case when mthf = 'mtd' then xx.amount end) mtd,
	sum(case when mthf = 'lmtd' then xx.amount end) lmtd
from 
  (
    select
      level_value id,
      brand,
      kpi,
      (case
          when format_date('%Y%m',dt_id) = format_date('%Y%m',v_dt) then 'mtd'
          when format_date('%Y%m',dt_id) = format_date('%Y%m',v_dt_m1) then 'lmtd'
          when format_date('%Y%m',dt_id) = format_date('%Y%m',v_dt_m2) then 'llmtd'
      end) mthf,
      sum(case 
                when lower(time_flag)='mtd' and dt_id in (v_dt,v_dt_m1) then 
                  case 
                    when level in ('site','site_id') then
                      case
                        when a.kpi in 
                                    (
                                      'tot_rev_mtd',
                                      'RGUGA_Trade',
                                      'surv_m2',
                                      'qsso_m0',
                                      'qsso',
                                      'quro',
                                      'quro_pjp',
                                      'uro_all',
                                      'uro_pjp',
                                      'rgu_ga_trad',
                                      'sso_pjp',
                                      'stock_with_outlet',
                                      'surv_m2',
                                      'rguga_fwa',
                                      'RGUGA-FWA'
                                    ) then cast(a.values as numeric)
                        when a.kpi in 
                                    (
                                      -- 'secondary_trad',
                                      'tertiary_trad',
                                      -- 'trade_supply',
                                      'trade_demand'
                                    ) then cast(a.values as numeric)/1.11
                      end
                    when level in ('outlet','partner') then
                      case
                        when a.kpi in 
                                    (
                                      'osa',
                                      'stock_with_outlet',
                                      'quro_pjp'
                                    ) then cast(a.values as numeric)
                        when a.kpi in 
                                    (
                                      'primary_trad',
                                      'secondary_trad',
                                      'trade_supply'
                                    ) then cast(a.values as numeric)/1.11
                      end
                    end
                when time_flag='dly' and level in ('site','site_id') and a.kpi in ('tot_rev_all','sso_pjp_dly') then cast(a.values as numeric)
        end) amount
    FROM `data-bi-prd-935c.bi_mart.ioh_snd_master_kpi_detail` a
    where 
      (
        (dt_id between v_dt_month_start and v_dt) 
        or (dt_id between v_dt_month_start_m1 and v_dt_m1)
      )
    and (
          a.kpi in (
                    --RGUGA TRAD
                      'rgu_ga_trad', --IM3
                      'RGUGA_Trade', --3ID
                    --STOCK OUTLET
                      'stock_with_outlet',
                    --OSA
                      'osa',
                    --SECONDARY
                      'secondary_trad',
                    --TRADE SUPPLY
                      'trade_supply',
                    --TRADE DEMAND
                      'trade_demand',
                    --TERTIARY B#
                      'tertiary_trad',
                    --QURO
                      'quro', --IM3
                      'quro_pjp', --3ID
                    --QSSO
                      'qsso', --IM3
                      'qsso_m0', --3ID
                    --SSO
                      'sso_pjp', --IM3
                      'sso_pjp_dly', --3ID
                    --PREPAID REVENUE
                      'tot_rev_all', --IM3
                      'tot_rev_mtd', --3ID
                    --PRIMARY
                      -- 'primary_trad',
                    --M2S
                      'surv_m2',
                    --URO
                      'uro_pjp', --IM3
                      'uro_all', --3ID
                    --FWA
                      'rguga_fwa', --IM3
                      'RGUGA-FWA' --3ID
                  )
    or  ( brand = 'IM3' and kpi = 'primary_trad')
    )
    GROUP BY ALL
  ) xx
left join b
on xx.id = b.id
and xx.brand = b.brand
left join c
on b.kec_unik = c.kecamatan
and b.brand = c.brand
where xx.mthf in ('mtd','lmtd')
group by all

union all 

select 
    v_report_dt as_of_dt,
    c.circle,
    c.region,
    c.area,
    c.branch,
    c.mc_ts,
    c.pt_id,
    null kecamatan,
    (case
        when xx.kpi in ('quro','quro_pjp') then 'QURO'
        when xx.kpi in ('osa') then 'OSA'
        when xx.kpi in ('surv_m2') then 'M2S'
        when xx.kpi in ('trade_supply') then 'Trade Supply'
        when xx.kpi in ('secondary_trad') then 'Secondary'
        when xx.kpi in ('RGUGA_Trade','rgu_ga_trad') then 'RGUGA-Trad'
        when xx.kpi in ('sso_pjp','sso_pjp_dly') then 'SSO'
        when xx.kpi in ('trade_demand') then 'Trade Demand'
        when xx.kpi in ('primary_trad') then 'Primary'
        when xx.kpi in ('uro_pjp','uro_all') then 'URO'
        when xx.kpi in ('tertiary_trad') then 'Tertiary B#'
        when xx.kpi in ('qsso_m0','qsso') then 'QSSO'
        when xx.kpi in ('tot_rev_mtd','tot_rev_all') then 'Prepaid Revenue'
        when xx.kpi in ('stock_with_outlet') then 'Stock Outlet'
        when xx.kpi in ('rguga_fwa','RGUGA-FWA') then 'RGUGA-FWA'
    end) parameter,
	xx.brand,
	sum(case when mthf = 'mtd' then xx.amount end) mtd,
	sum(case when mthf = 'lmtd' then xx.amount end) lmtd
from 
  (
    select
      level_value id,
      brand,
      kpi,
      (case
          when format_date('%Y%m',dt_id) = format_date('%Y%m',v_dt) then 'mtd'
          when format_date('%Y%m',dt_id) = format_date('%Y%m',v_dt_m1) then 'lmtd'
          when format_date('%Y%m',dt_id) = format_date('%Y%m',v_dt_m2) then 'llmtd'
      end) mthf,
      sum(case 
                when lower(time_flag)='mtd' and dt_id in (v_dt,v_dt_m1) then 
                  case 
                    when level in ('site','site_id') then
                      case
                        when a.kpi in 
                                    (
                                      'tot_rev_mtd',
                                      'RGUGA_Trade',
                                      'surv_m2',
                                      'qsso_m0',
                                      'qsso',
                                      'quro',
                                      'quro_pjp',
                                      'uro_all',
                                      'uro_pjp',
                                      'rgu_ga_trad',
                                      'sso_pjp',
                                      'stock_with_outlet',
                                      'surv_m2',
                                      'rguga_fwa',
                                      'RGUGA-FWA'
                                    ) then cast(a.values as numeric)
                        when a.kpi in 
                                    (
                                      -- 'secondary_trad',
                                      'tertiary_trad',
                                      -- 'trade_supply',
                                      'trade_demand'
                                    ) then cast(a.values as numeric)/1.11
                      end
                    when level in ('outlet','partner') then
                      case
                        when a.kpi in 
                                    (
                                      'osa',
                                      'stock_with_outlet',
                                      'quro_pjp'
                                    ) then cast(a.values as numeric)
                        when a.kpi in 
                                    (
                                      'primary_trad',
                                      'secondary_trad',
                                      'trade_supply'
                                    ) then cast(a.values as numeric)/1.11
                      end
                    end
                when time_flag='dly' and level in ('site','site_id') and a.kpi in ('tot_rev_all','sso_pjp_dly') then cast(a.values as numeric)
        end) amount
    FROM `data-bi-prd-935c.bi_mart.ioh_snd_master_kpi_detail` a
    where 
      (
        (dt_id between v_dt_month_start and v_dt) 
        or (dt_id between v_dt_month_start_m1 and v_dt_m1)
      )
    and ( brand = '3ID' and kpi = 'primary_trad')
    GROUP BY ALL
  ) xx
left join ref_3id_primary c
on xx.id = c.pt_id
where xx.mthf in ('mtd','lmtd')
group by all;

delete from `data-bi-prd-935c.bi_dash`.pbi_mart_dmin1_dashboard_hist
where as_of_dt = v_report_dt;
insert into  `data-bi-prd-935c.bi_dash`.pbi_mart_dmin1_dashboard_hist
select * from `data-bi-prd-935c.bi_dash`.pbi_mart_dmin1_dashboard
where as_of_dt = v_report_dt;