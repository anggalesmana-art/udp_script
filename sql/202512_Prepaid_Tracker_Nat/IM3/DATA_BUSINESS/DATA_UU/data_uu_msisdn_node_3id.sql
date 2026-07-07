declare vdt_id date default @vdt_id;
--declare vdt_id date default '2026-03-01';

delete from `data-bi-prd-935c.bi_mart.data_uu_msisdn_node_3id`  where dt_id= vdt_id;

INSERT INTO `data-bi-prd-935c.bi_mart.data_uu_msisdn_node_3id` 
WITH uu AS ( 
  SELECT DISTINCT sbscrptn_ek_id FROM `data-bi-prd-935c.bi_mart.project_ioh_data_user_daily` 
WHERE DATE(load_dt_sk_id) = vdt_id ), 
ggsn AS ( 
  SELECT a.created_dt_sk_id AS dt_id, '3ID' AS Brand, sbscrptn_ek_id, a.sbscrptn_msisdn AS msisdn, a.gprs_rating_grp_nm AS rating_group, a.node_id, 
  SUM((COALESCE(a.downlink_vol,0)+COALESCE(a.uplink_vol,0)))/POWER(1024,2) AS vol_mb 
  FROM `data-dtptechm-prd-c7ca.dwh.gprs_usage_fct` a 
  WHERE DATE(created_dt_sk_id) = vdt_id AND (COALESCE(a.downlink_vol,0)+COALESCE(a.uplink_vol,0))>0 GROUP BY ALL 
  ) 
  SELECT a.dt_id, a.brand, CAST(a.sbscrptn_ek_id AS STRING), a.msisdn, a.rating_group, a.node_id, a.vol_mb 
  FROM ggsn a INNER JOIN uu b ON CAST(a.sbscrptn_ek_id AS STRING) = b.sbscrptn_ek_id;