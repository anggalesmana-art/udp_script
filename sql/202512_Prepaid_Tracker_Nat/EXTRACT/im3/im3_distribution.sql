declare vdt_id1 date default @vdt_id1;
declare vdt_id2 date default @vdt_id2;
select brand, sum(metric) metric, kpi_id, dt_id
from `data-bi-prd-935c.bi_mart.kpi_national_tracker_dly`
WHERE dt_id between vdt_id1 and vdt_id2
  and kpi_id like 'DST%' and brand = 'IM3'
  and date(process_dt) >= '2025-05-01'
  and kpi_id not in (
    'DST0028',
    'DST0029',
    'DST0030',
    'DST0031',
    'DST0032',
    'DST0033',
    'DST0034',
    'DST0035',
    'DST0036',
    'DST0037',
    'DST0038',
    'DST0039',
    'DST0040',
    'DST0041',
    'DST0042',
    'DST0043',
    'DST0044',
    'DST0045',
    'DST0046',
    'DST0047',
    'DST0048',
    'DST0049',
    'DST0050',
    'DST0051',
    'DST0052',
    'DST0053',
    'DST0054'
  )
group by brand, kpi_id, dt_id
-- union all 
-- select brand, sum(metric) metric, kpi_id, dt_id
-- from `data-bi-prd-935c.bi_mart.kpi_national_tracker_dly`
-- WHERE dt_id between '2025-01-01' and '2025-02-28'
--   and kpi_id like 'DST%' and brand = 'IM3'
--   and kpi_id not in (
--     'DST0028',
--     'DST0029',
--     'DST0030',
--     'DST0031',
--     'DST0032',
--     'DST0033',
--     'DST0034',
--     'DST0035',
--     'DST0036',
--     'DST0037',
--     'DST0038',
--     'DST0039',
--     'DST0040',
--     'DST0041',
--     'DST0042',
--     'DST0043',
--     'DST0044',
--     'DST0045',
--     'DST0046',
--     'DST0047',
--     'DST0048',
--     'DST0049',
--     'DST0050',
--     'DST0051',
--     'DST0052',
--     'DST0053',
--     'DST0054'
--   )
-- group by brand, kpi_id, dt_id
; 