declare vdt_id date default @vdt_id;

-- mst_ioh_surv_m2

delete `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'surv_m2' and brand = 'IM3' and dt_id = vdt_id;

    DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE kpi IN ('surv_m2', 'ga_m2') AND dt_id = vdt_id and brand = '3ID';