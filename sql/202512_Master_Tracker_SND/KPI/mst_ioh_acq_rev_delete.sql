DECLARE vdt_id DATE DEFAULT @vdt_id;
-- mst_ioh_acq_rev

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail  where kpi = 'acquisition_revenue'
and dt_id = vdt_id and brand = 'IM3';

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail  where kpi in ('acq_rev_rguga_nontrad','acq_rev_rguga_trad_data','acq_rev_rguga_trad_non_data', 'acq_rev_rguga_trad')
and dt_id = vdt_id and brand = 'IM3';

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail 
where kpi in(
'acq_rev_rguga_trad_hvc',
'acq_rev_rguga_trad_mvc',
'acq_rev_rguga_trad_lvc',
'acq_rev_rguga_trad_noinj',
'acq_rev_rguga_trad_sptryme'
) and dt_id = vdt_id and brand ='IM3';

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail 
where kpi in(
'acq_rev_rguga_trad_sp6gb',
'acq_rev_rguga_trad_sp3gb'
) and dt_id = vdt_id and brand ='IM3';

DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
WHERE lower(kpi) IN (
'acq_rev_rguga_trad',
'acq_rev_rguga_trad_noinj',
'acq_rev_rguga_trad_lvc',
'acq_rev_rguga_trad_mvc',
'acq_rev_rguga_trad_hvc',
'acq_rev_rguga_trad_spdemo',
'acq_rev_rguga_trad_sp3gb',
'acq_rev_rguga_trad_fwa',
'acq_rev_rguga_trad_data',
'acq_rev_rguga_trad_non_data') 
 AND dt_id = vdt_id AND brand = '3ID';

    DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE kpi IN ('acquisition_revenue') AND dt_id = vdt_id and brand = '3ID';