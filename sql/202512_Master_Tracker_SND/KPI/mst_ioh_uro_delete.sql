declare vdt_id date default @vdt_id;

-- mst_ioh_uro

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id = vdt_id and kpi in('total_uro','uro_pjp') and brand ='IM3';

    DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE kpi IN ('uro_pjp') AND dt_id = vdt_id and brand = '3ID';

  DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE kpi IN ('uro_all') AND dt_id = vdt_id and brand = '3ID';