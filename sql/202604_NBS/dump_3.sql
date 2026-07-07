declare vdt_id date default date('{{ vdt_id }}');

select organization_id,
  latitude,
  longitude,
  b.pt_nm,
  b.area
from `data-bi-prd-935c.dev_flite.apdev_tmp_ind_outlet_hirarki` a
  join (
    select distinct area,
      case
        when pt_nm like 'PT-HU%U' then 'PT-HU U'
        else pt_nm
      end pt_nm
    from `data-bi-prd-935c.bi_mart.ref_site`
  ) b on a.partner_territory = b.pt_nm
where cast(latitude as decimal) between -90 and 90
  and cast(longitude as decimal) between -180 and 180
  and job_dt = vdt_id;