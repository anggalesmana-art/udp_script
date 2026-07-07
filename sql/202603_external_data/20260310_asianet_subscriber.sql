DECLARE observation_date DATE DEFAULT @vdt_id;

CREATE OR REPLACE TABLE `__EXPORT_TABLE__` AS
WITH SUBSCRIBER AS (
  select
    dt_id,
    site_id,
    case
      when site_id = 'AMT15BTL0038' then 'DAERAH ISTIMEWA YOGYAKARTA' 
      when site_id = 'SMT' then 'KOTA TANGERANG SELATAN'
      when site_id = 'Drop Area' then 'SIDOARJO'
      when site_id = 'FTTH Fiberstar' then 'JAKARTA BARAT'
      when site_id = 'IconPlus' then 'KOTA BOGOR'
      else coalesce(kota, upper(kabkot))
    end as kabkot,
    case
      when site_id = 'AMT15BTL0038' then 'B2S' 
      when site_id = 'SMT' then 'ex-MNC'
      when upper(site_id) = 'DROP AREA' then 'ex-MNC'
      when upper(site_id) = 'FTTH FIBERSTAR' then 'ex-MNC'
      when upper(site_id) = 'ICONPLUS' then 'ex-MNC'
      when upper(site_id) = 'DROP AREA' then 'ex-MNC'
      when upper(site_id) = 'TAKE OUT' then 'B2S'
      else scoop_rollback
    end as scoop,
    count (distinct billing_account) active_subs
  from `data-bi-prd-935c.bi_dm.ftth_cumulative_subs` a 
  left join (
    select * from `data-bi-prd-935c.bi_dm.vw_ftth_homepass_circlewise`
  ) b
  on a.site_id = b.ft_site_id
  where a.dt_id = observation_date
  and a.flag_account in ("Active","Suspension-Bucket 1")
  and a.site_id NOT LIKE '%IFT%'
  group by 1,2,3,4
)
select * from SUBSCRIBER;
