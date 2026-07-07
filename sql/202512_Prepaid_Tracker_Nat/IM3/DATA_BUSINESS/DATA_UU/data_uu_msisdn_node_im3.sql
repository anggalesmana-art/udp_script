declare vdt_id date default @vdt_id;
--declare vdt_id date default '2026-03-01';

delete from `data-bi-prd-935c.bi_mart.data_uu_msisdn_node_im3` where dt_id = vdt_id;

INSERT INTO `data-bi-prd-935c.bi_mart.data_uu_msisdn_node_im3` 
WITH uu AS 
( SELECT DISTINCT msisdn FROM `data-bi-prd-935c.bi_mart.ggsn_rg_dly` 
WHERE DATE(dt_id) = vdt_id AND rating_group NOT IN ('23111', '55003', '70091') 
AND subs_flag LIKE 'Prepaid%%' AND SUBSTRING(msisdn,1,5) 
IN ('62814','62815','62816','62855','62856','62857','62858') ), 
ggsn AS 
( SELECT DATE(a.recordopeningtime) AS dt_id, 'IM3' AS brand, CAST(a.msisdn AS STRING) AS sbscrptn_ek_id, CAST(a.msisdn AS STRING) AS msisdn, a.rating_group, a.node_id, SUM(COALESCE(a.volume_downlink,0) + COALESCE(a.volume_uplink,0)) / POWER(1024,2) AS vol_mb 
FROM `data-dtp-prd-aa1a.smy.ggsn_hourly_summary` a 
WHERE DATE(recordopeningtime) = vdt_id 
AND (COALESCE(a.volume_downlink,0) + COALESCE(a.volume_uplink,0)) > 0 AND rating_group NOT IN ('23111', '55003', '70091') GROUP BY ALL 
) 
SELECT a.dt_id, a.brand, a.sbscrptn_ek_id, a.msisdn, a.rating_group, a.node_id, a.vol_mb 
FROM ggsn a INNER JOIN uu b ON a.msisdn = b.msisdn; 