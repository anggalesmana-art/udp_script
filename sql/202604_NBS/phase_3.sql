declare vdt_id DATE default DATE('{{ vdt_id }}');
declare vdt_mobi DATE default DATE('{{ vdt_mobi }}');
declare vdt_snap DATE default DATE('{{ vdt_snap }}');
declare vfdotm DATE default DATE_TRUNC(vdt_id, month);

delete from `data-bi-prd-935c.dev_flite.apdev_tmp_ind_outlet_hirarki`
where job_dt = vdt_id;

insert into `data-bi-prd-935c.dev_flite.apdev_tmp_ind_outlet_hirarki` with mobi as (
    select outlet_code,
      outlet_name,
      REGEXP_REPLACE(latitude, r'^,+|,+$', '') as latitude,
      REGEXP_REPLACE(longitude, r'^,+|,+$', '') as longitude,
      organisation_group,
      channel,
      outlet_category,
      micro_cluster_name,
      sub_area_name,
      case
        when partner_territory like 'PT-HU%U' then 'PT-HU U'
        when partner_territory like 'PT%TALIWANG%' then 'PT-TALIWANG'
        when partner_territory like 'PT%ANDOLO%' then 'PT-ANDOOLO'
        when partner_territory like 'PT%KEBAWETAN%' then 'PT-KABAWETAN'
        else partner_territory
      end as partner_territory,
      cso_code,
      mpc_name,
      mpc_short_code
    from (
        select *,
          ROW_NUMBER() OVER (
            partition BY outlet_code
            order by outlet_code
          ) rn
        from `data-dtp-prd-aa1a.stg.mobi_master_hierarchy_feed`
        where DATE(dt_id) = vdt_mobi
          and (
            channel = 'Traditional'
            or channel like 'Outlet%'
          )
          and brand = 'IM3'
      )
    where rn = 1
  ),
  mobi_prev as (
    select outlet_code,
      latitude,
      longitude
    from (
        select outlet_code,
          latitude,
          longitude,
          ROW_NUMBER() OVER (
            partition BY outlet_code
            order by outlet_code
          ) rn
        from `data-dtp-prd-aa1a.stg.mobi_master_hierarchy_feed`
        where DATE(dt_id) = vfdotm
          and (
            channel = 'Traditional'
            or channel like 'Outlet%'
          )
      )
    where rn = 1
  ),
  org_detail as (
    select saldo_mobo_shortcode as organization_id,
      territoryid,
      organization_type,
      DATE(
        PARSE_DATETIME('%d-%b-%Y %H:%M:%S', register_datetime)
      ) as register_dt
    from (
        select *,
          ROW_NUMBER() OVER (
            partition BY saldo_mobo_shortcode
            order by register_datetime desc
          ) rn
        from `data-dtp-prd-aa1a.stg.stg_snapshot_organization_detail`
        where DATE(dt_id) = vdt_snap
          and (
            channel_category = 'Traditional'
            or channel_category like 'Outlet%'
          )
      )
    where rn = 1
  ),
  ref_pt as (
    select distinct case
        when pt_nm like 'PT-HU%U' then 'PT-HU U'
        else pt_nm
      end as pt_nm
    from `data-bi-prd-935c.bi_mart.ref_site`
  )
select a.outlet_name as organization_name,
  a.latitude,
  a.longitude,
  a.organisation_group as organization_grp,
  'Traditional' as channel,
  a.micro_cluster_name as micro_cluster,
  a.sub_area_name as area,
  case
    when a.latitude = ''
    or a.longitude = '' then 'INVALID LATLONG'
    when a.partner_territory = b.pt_nm then 'VALID PT'
    else 'INVALID PT'
  end as loc_flag,
  case
    when a.latitude = c.latitude
    and a.longitude = c.longitude then 'EXISTING SAME'
    when c.outlet_code is null then 'NEW'
    else 'EXISTING MOVE'
  end as loc_stat_flag,
  d.register_dt,
  d.territoryid,
  a.partner_territory,
  a.cso_code,
  a.mpc_short_code as parent_org_id,
  a.mpc_name as parent_org_nm,
  e.organization_type as parent_org_type,
  a.outlet_code as organization_id,
  a.outlet_category as organization_category,
  vdt_id as job_dt
from mobi a
  left join ref_pt b on a.partner_territory = b.pt_nm
  left join mobi_prev c on a.outlet_code = c.outlet_code
  left join org_detail d on a.outlet_code = d.organization_id
  left join org_detail e on a.mpc_short_code = e.organization_id;