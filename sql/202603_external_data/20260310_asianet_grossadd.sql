DECLARE observation_date DATE DEFAULT @vdt_id;

CREATE OR REPLACE TABLE `__EXPORT_TABLE__` AS
WITH GROSSADD AS (
  select 
    dt_id,
    pa_date,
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
    count (DISTINCT billing_account) as cnt
  from `data-bi-prd-935c.bi_dm.ftth_cst_gross_add_v1` a
  left join (
    select * from `data-bi-prd-935c.bi_dm.vw_ftth_homepass_circlewise`
  ) b
  on a.site_id = b.ft_site_id
  where a.dt_id = observation_date
  and a.site_id NOT LIKE '%IFT%'
  AND flag like '%2%'
  group by 1,2,3,4,5
  order by 1 asc
)
select * from GROSSADD;