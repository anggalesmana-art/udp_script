-- RGU-GA
DECLARE vdt_id DATE DEFAULT @vdt_id;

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