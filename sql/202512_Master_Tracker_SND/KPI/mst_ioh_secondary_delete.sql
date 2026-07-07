declare vdt_id date default @vdt_id;
-- secondary 

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'secondary_trad' and brand = 'IM3' and dt_id = vdt_id;

DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
WHERE kpi = 'secondary_trad' AND dt_id = vdt_id AND level = 'site_id' and time_flag='mtd' and brand = '3ID';

DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
WHERE kpi = 'secondary_trad' AND dt_id = vdt_id AND level = 'outlet' and time_flag='mtd' and brand = '3ID';