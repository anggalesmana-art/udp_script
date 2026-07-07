declare vdt_id DATE default DATE('{{ vdt_id }}');

delete from `data-bi-prd-935c.bi_mart.outlet_loc_ns_all`
where dt_id = vdt_id;

insert into `data-bi-prd-935c.bi_mart.outlet_loc_ns_all`
select a.organization_id,
  organization_name,
  cast(a.latitude as numeric) as latitude,
  cast(a.longitude as numeric) as longitude,
  organization_grp,
  organization_category,
  channel,
  a.micro_cluster micro_cluster_hirarki,
  a.area area_hirarki,
  loc_flag,
  b.site_id,
  distance_km,
  c.area,
  c.sales_area,
  c.sales_cluster,
  c.micro_cluster,
  date(a.register_dt) as register_dt,
  a.loc_stat_flag,
  region_circle as region,
  circle,
  c.pt_nm,
  a.partner_territory as pt_hirarki,
  cso_code,
  parent_org_id,
  parent_org_nm,
  parent_org_type,
  mpc_nm,
  vdt_id as dt_id
from (
    select *,
      ROW_NUMBER() OVER (
        partition BY organization_id
        order by register_dt desc
      ) rn
    from `data-bi-prd-935c.dev_flite.apdev_tmp_ind_outlet_hirarki`
  ) a
  join (
    select *
    from (
        select *,
          ROW_NUMBER() OVER (
            partition BY organization_id
            order by distance_km
          ) rn
        from `data-bi-prd-935c.bi_stg.nbs_result_all`
      )
    where rn = 1
  ) b on a.organization_id = b.organization_id
  left join (
    select *
    from (
        select site_id,
          area,
          sales_area,
          sales_cluster,
          micro_cluster,
          region_circle,
          circle,
          pt_nm,
          mpc_nm,
          ROW_NUMBER() OVER (
            partition BY site_id
            order by site_id
          ) rn
        from `data-bi-prd-935c.dev_flite.apdev_omn_ref_site_hvs_all`
        where mth_id = DATE_TRUNC(vdt_id, month)
      )
    where rn = 1
  ) c on b.site_id = c.site_id
where a.rn = 1;