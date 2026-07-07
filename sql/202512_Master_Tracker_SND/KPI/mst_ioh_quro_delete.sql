declare vdt_id date default @vdt_id;

--  mst_ioh_quro?

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi in ('site_5quro', 'quro')
and dt_id = vdt_id and brand = 'IM3';

DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE kpi IN ('quro_all','quro_pjp') AND dt_id = vdt_id and brand = '3ID';