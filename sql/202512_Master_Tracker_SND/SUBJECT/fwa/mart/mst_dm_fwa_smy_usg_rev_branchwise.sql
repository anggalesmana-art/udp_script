DECLARE vdt_id DATE DEFAULT @vdt_id;

delete from `data-bi-prd-935c.bi_mart.smy_fwa_revenue_branch`
where dt_id = vdt_id;

insert into `data-bi-prd-935c.bi_mart.smy_fwa_revenue_branch`
WITH REVSMYIM3 AS (
  select
    vdt_id dt_id,
    brand,
    a.site_id,
    flag,
    sales_area branch,
    sum(revenue) revenue
  from `data-bi-prd-935c.bi_mart.fwa_revenue_mart` a
  left join `data-bi-prd-935c.bi_mart.ref_site` b
  on a.site_id = b.site_id
  where dt_id = vdt_id
  and brand = 'IM3'
  group by 1,2,3,4,5
),
REVSMY3ID as (
  select
    vdt_id dt_id,
    brand,
    a.site_id,
    flag,
    sales_area branch,
    sum(revenue) revenue
  from `data-bi-prd-935c.bi_mart.fwa_revenue_mart` a
  left join `data-bi-prd-935c.bi_mart.ref_site` b
  on a.site_id = b.site_id
  where dt_id = vdt_id
  and brand = '3ID'
  group by 1,2,3,4,5
)
select * from REVSMYIM3
union all 
select * from REVSMY3ID;