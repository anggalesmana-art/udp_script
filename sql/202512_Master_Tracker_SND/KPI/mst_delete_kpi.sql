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

-- RGU-GA

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'rgu_ga_trad' and dt_id = vdt_id and brand = 'IM3';

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'rgu_ga_outlet' and dt_id = vdt_id and brand = 'IM3';

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail  where kpi in (
    'rguga_digital_ola',
    'rguga_fwa',
    'rguga_trad_outlet',
    'rguga_digital_online',
    'rguga_digital_modern',
    'rguga_trad_outlet',
    'rguga_trad_dsf'
) and dt_id = vdt_id and brand = 'IM3';

     DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE kpi in ('rgu_ga','RGUGA_Trade','RGUGA-FWA','RGUGA-Digital-Modern','RGUGA-Digital-Online','RGUGA-Digital-OLA') AND dt_id = vdt_id
    and time_flag='dly' and brand = '3ID';

    DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE kpi in ('rgu_ga','RGUGA_Trade','RGUGA-FWA','RGUGA-Digital-Modern','RGUGA-Digital-Online','RGUGA-Digital-OLA') AND dt_id = vdt_id
    and time_flag='mtd' and brand='3ID';

-- secondary 

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'secondary_trad' and brand = 'IM3' and dt_id = vdt_id;

DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
WHERE kpi = 'secondary_trad' AND dt_id = vdt_id AND level = 'site_id' and time_flag='mtd' and brand = '3ID';

DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
WHERE kpi = 'secondary_trad' AND dt_id = vdt_id AND level = 'outlet' and time_flag='mtd' and brand = '3ID';


-- Stock 

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'stock_with_outlet' and dt_id = vdt_id and brand = 'IM3';

  DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE lower(kpi) ='stock_with_outlet' AND dt_id = vdt_id and brand = '3ID';

delete  from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
where kpi in ('stock_saldo_outlet')  and dt_id =  vdt_id and brand = '3ID';
