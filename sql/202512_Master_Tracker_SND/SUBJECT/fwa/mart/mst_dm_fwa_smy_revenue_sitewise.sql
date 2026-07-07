DECLARE vdt_id DATE DEFAULT @vdt_id;

DELETE FROM `data-bi-prd-935c.bi_mart.smy_fwa_revenue_sitewise`
WHERE dt_id = vdt_id;

INSERT INTO `data-bi-prd-935c.bi_mart.smy_fwa_revenue_sitewise`
with usage as (
  select dt_id, brand, coalesce(branch, '') branch, sum(usage_gb) usage_gb from `data-bi-prd-935c.bi_mart.smy_fwa_usage_branch`
  where dt_id  = vdt_id
  group by 1,2,3
),
usage_sitewise as (
  select dt_id, coalesce(site_id, '') site_id, brand, coalesce(branch, '') branch, sum(usage_gb) usage_gb from `data-bi-prd-935c.bi_mart.smy_fwa_usage_branch`
  where dt_id  = vdt_id
  group by 1,2,3,4
),
revenue as (
  select dt_id, brand, coalesce(branch, '') branch, sum(revenue) revenue from `data-bi-prd-935c.bi_mart.smy_fwa_revenue_branch`
  where dt_id  = vdt_id
  group by 1,2,3
),
revenue_type as (
  select dt_id, brand, coalesce(branch, '') branch, sum(revenue) revenue from `data-bi-prd-935c.bi_mart.smy_fwa_revenue_branch`
  where dt_id  = vdt_id
  group by 1,2,3
),
smy as (
  select
    vdt_id dt_id,
    a.brand,
    coalesce(a.branch, b.branch) branch,
    sum(coalesce(revenue, 0)) revenue, 
    sum(coalesce(usage_gb, 0)) usage_gb,
  from revenue a
  full join usage b
  on a.branch = b.branch and a.brand = b.brand and a.dt_id = b.dt_id 
  group by 1,2,3
),
yield as (
  select
    dt_id,
    brand,
    branch,
    revenue,
    usage_gb,
    case
      when usage_gb = 0 then 0
      else revenue/usage_gb
    end yield
  from smy
),
rev_per_site as (
  select
    vdt_id dt_id,
    a.brand,
    site_id,
    a.branch,
    a.usage_gb,
    a.usage_gb*b.yield revenue
  from usage_sitewise a
  full join yield b
  on a.branch = b.branch  and a.brand = b.brand and a.dt_id = b.dt_id
),
fnl as (
  select
    vdt_id dt_id,
    brand,
    site_id,
    sum(usage_gb) usage_gb,
    sum(revenue) revenue 
  from rev_per_site
  group by 1,2,3
)
select * from fnl
where brand is not null;