declare vdt_id date default date('{{ vdt_id }}');

delete from `data-bi-prd-935c.dev_flite.apdev_omn_ref_site_hvs_oa`
where mth_id = DATE_TRUNC(vdt_id, month);

insert into `data-bi-prd-935c.dev_flite.apdev_omn_ref_site_hvs_oa` with site_macro as (
    select site_id,
      bts_status,
      cell_coverage_type,
      longitude,
      latitude
    from (
        select site_id,
          cell_coverage_type,
          longitude,
          latitude,
          micro_cluster,
          pt_im3_name,
          bts_status,
          ROW_NUMBER() OVER (
            partition by site_id
            order by bts_status asc,
              cell_coverage_type asc
          ) as rn
        from (
            select distinct site_id,
              case
                when lower(cell_coverage_type) like '%macro%' then '1.MACRO'
                when lower(cell_coverage_type) like '%ibs%' then '2.IBS'
                when lower(cell_coverage_type) like '%micro%' then '3.MICRO'
                when lower(cell_coverage_type) like '%pico%' then '4.PICO'
                else '5.OTHERS'
              end cell_coverage_type,
              case
                when upper(bts_status) = 'ACTIVE' then '1.ACTIVE'
                when upper(bts_status) = 'PLANNED' then '2.PLAN'
                when upper(bts_status) = 'DEACTIVE' then '3.DEACTIVE'
                else '4.OTHERS'
              end bts_status,
              case
                when pt_im3_name like 'PT-HU%U' then 'PT-HU U'
                when pt_im3_name like 'PT%TALIWANG%' then 'PT-TALIWANG'
                else pt_im3_name
              end pt_im3_name,
              longitude,
              latitude,
              micro_cluster
            from `data-dtp-prd-aa1a.stg.data_lacci_com`
            where date(dt_id) = vdt_id
          ) a
      ) a
    where rn = 1
  ),
  site_addr as (
    select site_id,
      '1.ACTIVE' as bts_status,
      '1.MACRO' as cell_coverage_type
    from `data-bi-prd-935c.bi_mart.total_site_ioh_mth`
    where month_id = date_trunc(vdt_id, month)
      and addressable like '%ADDRESSABLE%SITE%'
      and total_site_im3 = 1
  )
select *
from (
    select a.site_id,
      a.site_nm,
      case
        when a.site_id = '07OGT0160' then cast(b.latitude as string)
        else cast(a.latitude as string)
      end latitude,
      case
        when a.site_id = '07OGT0160' then cast(b.longitude as string)
        else cast(a.longitude as string)
      end longitude,
      a.micro_cluster,
      a.sales_cluster,
      a.sales_area,
      a.area,
      a.region,
      a.java_nonjava,
      a.provinsi_nm,
      a.kabkot_nm,
      a.kabkot_id,
      a.kecamatan_id,
      coalesce(c.bts_status, b.bts_status) bts_status,
      coalesce(c.cell_coverage_type, b.cell_coverage_type) cell_coverage_type,
      circle,
      region_circle,
      case
        when a.pt_nm like 'PT-HU%U' then 'PT-HU U'
        when a.pt_nm like 'PT%TALIWANG%' then 'PT-TALIWANG'
        else a.pt_nm
      end pt_nm,
      a.mpc_nm,
      date_trunc(vdt_id, month) as mth_id
    from `data-bi-prd-935c.bi_mart.ref_site` a
      left join site_macro b -- netgear
      on a.site_id = b.site_id
      left join site_addr c -- site addr
      on a.site_id = c.site_id
    where a.longitude is not null
      and a.site_id not in ('14KND0152')
      and (
        upper(site_nm) not like 'MI_%'
        or upper(site_nm) not like 'SC_%'
        or upper(site_nm) not like 'MB_%'
        or upper(site_nm) not like 'VS_%'
        or upper(site_nm) not like 'US_%'
        or upper(site_nm) not like 'SH_%'
        or upper(site_nm) not like 'NT_%'
        or upper(site_nm) not like '3T_%'
        or upper(site_nm) not like 'PC_%'
        or upper(site_nm) not like 'ND_%'
        or upper(site_nm) not like 'VS_NT_%'
        or upper(site_nm) not like 'IN_%'
        or upper(site_nm) not like 'NB_%'
        or upper(site_nm) not like 'BB_%'
      )
  ) a
where bts_status = '1.ACTIVE'
  and cell_coverage_type = '1.MACRO';