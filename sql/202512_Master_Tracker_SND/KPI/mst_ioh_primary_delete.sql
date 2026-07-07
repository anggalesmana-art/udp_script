declare vdt_id date default @vdt_id;
-- mst_ioh_primary

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'primary_trad' and dt_id = vdt_id and brand = 'IM3';

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'primary_nontrad' and dt_id = vdt_id and brand = 'IM3';

DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
WHERE kpi = 'primary_trad' AND dt_id = vdt_id and brand = '3ID';