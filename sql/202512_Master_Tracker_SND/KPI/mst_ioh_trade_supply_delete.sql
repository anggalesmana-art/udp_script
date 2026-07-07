declare vdt_id date default @vdt_id;

-- mst_ioh_trade_supply

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi in ('trade_supply', 'site_trade_supply')
and dt_id = vdt_id and brand in ('IM3','3ID');

DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
WHERE lower(kpi) IN ('trade_supply') AND dt_id = vdt_id and level='site_id' and brand = '3ID';