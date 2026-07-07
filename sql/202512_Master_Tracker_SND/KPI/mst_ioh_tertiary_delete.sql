declare vdt_id date default @vdt_id;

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