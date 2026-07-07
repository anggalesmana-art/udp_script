declare vdt_id1 date default @vdt_id1;
declare vdt_id2 date default @vdt_id2;
select brand, sum(metric) metric, kpi_id, dt_id
from `data-bi-prd-935c.bi_mart.kpi_national_tracker_dly`
WHERE dt_id between vdt_id1 and vdt_id2
  and kpi_id like 'DIG%' and brand = 'IM3'
  and date(process_dt) >= '2025-05-01'
group by brand, kpi_id, dt_id
-- union all 
-- select brand, sum(metric) metric, kpi_id, dt_id
-- from `data-bi-prd-935c.bi_mart.kpi_national_tracker_dly`
-- WHERE dt_id between '2025-01-01' and '2025-02-28'
--   and kpi_id like 'DIG%' and brand = 'IM3'
-- group by brand, kpi_id, dt_id
;

