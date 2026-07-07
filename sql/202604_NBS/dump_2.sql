declare vmthlowest date default date('{{ vmthlowest }}');

select site_id,
  latitude,
  longitude,
  pt_nm,
  area
from `data-bi-prd-935c.dev_flite.apdev_omn_ref_site_hvs_all`
where mth_id = vmthlowest;