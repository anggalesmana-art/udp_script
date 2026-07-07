declare vdt_id date default @vdt_id;

-- mst_ioh_sso_pjp

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi in ('sso_pjp', 'sso_all') and brand = 'IM3' and dt_id = vdt_id;

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi in ('sso_pjp_outlet') and brand = 'IM3' and dt_id = vdt_id;

delete from  `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id = vdt_id and kpi = 'sso_daily' and brand = 'IM3';


DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
WHERE kpi IN ('sso_pjp_dly') AND dt_id = vdt_id and brand = '3ID';

  DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE kpi IN ('sso_all') AND dt_id = vdt_id and brand = '3ID';

    DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE kpi IN ('sso_all_dly') AND dt_id = vdt_id and brand = '3ID';

    DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE kpi IN ('sso_pjp') AND dt_id = vdt_id and brand = '3ID';