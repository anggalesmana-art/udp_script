declare vdt_id date default @vdt_id;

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