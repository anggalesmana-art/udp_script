declare vdt_id date default @vdt_id;
-- mst_ioh_qsso_m0

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'site_qsso_m0' and dt_id = vdt_id and brand = 'IM3';

DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
WHERE kpi IN
(
'qsso_m0'
) 
 AND dt_id = vdt_id and brand = '3ID';