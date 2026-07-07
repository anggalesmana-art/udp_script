DECLARE vdt_id DATE DEFAULT @vdt_id;

-- OSA

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'osa' and dt_id = vdt_id and brand = 'IM3';
delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where brand='IM3' and kpi in ('osa_vou_dly', 'osa_sp_dly', 'osa_saldo_dly') and dt_id between date_trunc(vdt_id,month) and vdt_id;

    DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE kpi = 'osa' AND dt_id = vdt_id 
      AND level = 'outlet' AND time_flag = 'mtd' and brand = '3ID';

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail 
where brand = '3ID' and dt_id = vdt_id and kpi = 'osa_saldo' and time_flag ='dly'
;
