declare vdt_id date default @vdt_id;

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
