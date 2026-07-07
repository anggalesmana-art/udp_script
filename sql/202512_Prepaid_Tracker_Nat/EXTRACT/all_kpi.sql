declare vdt_id1 date default @vdt_id1;
declare vdt_id2 date default @vdt_id2;
select brand, sum(metric) metric, kpi_id, dt_id
from `data-bi-prd-935c.bi_mart.kpi_national_tracker_dly`
WHERE dt_id between vdt_id1 and vdt_id2
  and 
  (kpi_id like 'ACQ%' or kpi_id like 'CRN%' or kpi_id like 'DAT%' or kpi_id like 'DIG%' or kpi_id like 'DST%' or kpi_id like 'FBS%' 
    or kpi_id like 'RLD%' or kpi_id like 'REV0%' or kpi_id like 'SLS%' or kpi_id like 'SUB%')
group by brand, kpi_id, dt_id
