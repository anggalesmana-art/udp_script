declare vdt_id date default @vdt_id;
-- Stock 

delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi = 'stock_with_outlet' and dt_id = vdt_id and brand = 'IM3';

  DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    WHERE lower(kpi) ='stock_with_outlet' AND dt_id = vdt_id and brand = '3ID';

delete  from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
where kpi in ('stock_saldo_outlet')  and dt_id =  vdt_id and brand = '3ID';
