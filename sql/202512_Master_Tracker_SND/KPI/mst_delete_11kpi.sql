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

-- mst_ioh_primary

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'primary_trad' and dt_id = vdt_id and brand = 'IM3';

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'primary_nontrad' and dt_id = vdt_id and brand = 'IM3';

DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
WHERE kpi = 'primary_trad' AND dt_id = vdt_id and brand = '3ID';

-- mst_ioh_qsso_m0

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'site_qsso_m0' and dt_id = vdt_id and brand = 'IM3';

DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
WHERE kpi IN
(
'qsso_m0'
) 
 AND dt_id = vdt_id and brand = '3ID';

--  mst_ioh_quro?

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi in ('site_5quro', 'quro')
and dt_id = vdt_id and brand = 'IM3';

DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE kpi IN ('quro_all','quro_pjp') AND dt_id = vdt_id and brand = '3ID';

-- mst_ioh_revenue

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id  between date_trunc(vdt_id,month)  and vdt_id and kpi in 
(
'tot_rev_all',
'tot_rev_data',
'tot_rev_mobo',
'tot_rev_organic',
'tot_rev_voice',
'tot_rev_sms',
'tot_rev_vas',
'tot_rev_loan'
)
and brand ='IM3';

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id = vdt_id and kpi in ('tot_rev_data') and brand ='3ID';

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id = vdt_id and kpi in ('tot_rev_non_data') and brand ='3ID';

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id = vdt_id and kpi in ('tot_rev') and brand ='3ID';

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

-- mst_ioh_surv_m2

delete `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'surv_m2' and brand = 'IM3' and dt_id = vdt_id;

    DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE kpi IN ('surv_m2', 'ga_m2') AND dt_id = vdt_id and brand = '3ID';

-- mst_ioh_tertiary

delete `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id = vdt_id and brand = 'IM3' and kpi = 'tertiary_trad';

delete `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id between date_trunc(vdt_id,month) and vdt_id  and brand = 'IM3' and kpi = 'tertiary_trad_dly';

delete `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id between date_trunc(vdt_id,month) and vdt_id  and brand = 'IM3' and kpi = 'tertiary_trad_outlet_dly';

delete `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id = vdt_id and brand = 'IM3' and kpi = 'tertiary_nontrad';

delete `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id = vdt_id and brand = 'IM3' and kpi in (
'tertiary_b_outer_reload',
'tertiary_b_inner_vouredeem',
'tertiary_b_outer_datapack',
'tertiary_b_inner',
'tertiary_b_inner_datapack',
'tertiary_b_outer',
'tertiary_b_outer_vouredeem',
'tertiary_b_inner_sp_usg',
'tertiary_b_outer_sp_usg',
'tertiary_b_inner_reload'
);

delete `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id = vdt_id and brand = 'IM3' and kpi in(
'tertiary_b_reload',
'tertiary_b_spmobo',
'tertiary_b_redeem',
'tertiary_b_vouori',
'tertiary_b_spdata',
'tertiary_b_spzero'
);

delete `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id = vdt_id and brand = 'IM3' and kpi in(
'tertiary_outlet');
delete `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id between date_trunc(vdt_id,month) and vdt_id  and brand = 'IM3' and kpi in(
'tertiary_outlet_dly'
);

delete `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id between date_trunc(vdt_id,month) and vdt_id  and brand = 'IM3' and kpi in(
'tertiary_sp_dly','tertiary_saldo_dly','tertiary_vou_dly','tertiary_other_dly'
);

DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail    
WHERE kpi = 'tertiary_trad' AND dt_id =vdt_id AND level = 'site_id' AND time_flag = 'mtd' and brand = '3ID';   
 
DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail    
WHERE kpi = 'tertiary_trad' AND dt_id =vdt_id AND level = 'outlet' AND time_flag = 'mtd' and brand = '3ID';  

-- mst_ioh_trade_demand

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'trade_demand' and dt_id = vdt_id and brand = 'IM3';

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi in ('trade_demand_outer','trade_demand_inner') and dt_id = vdt_id and brand = 'IM3';

DELETE
FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
WHERE kpi in
(
    'trade_demand'
)
AND dt_id = vdt_id AND level = 'site_id' AND time_flag = 'mtd' and brand = '3ID';

DELETE
FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
WHERE kpi in
(
    'trade_demand'
)
AND dt_id = vdt_id AND level = 'outlet' AND time_flag = 'mtd' and brand = '3ID';

-- mst_ioh_trade_supply

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi in ('trade_supply', 'site_trade_supply')
and dt_id = vdt_id and brand in ('IM3','3ID');

DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
WHERE lower(kpi) IN ('trade_supply') AND dt_id = vdt_id and level='site_id' and brand = '3ID';

-- mst_ioh_uro

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id = vdt_id and kpi in('total_uro','uro_pjp') and brand ='IM3';

    DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE kpi IN ('uro_pjp') AND dt_id = vdt_id and brand = '3ID';

  DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE kpi IN ('uro_all') AND dt_id = vdt_id and brand = '3ID';