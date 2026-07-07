--- Temp MTD
declare vdt_id date default @vdt_id;
CREATE OR REPLACE TABLE `data-bi-prd-935c.bi_stg`.rgs_m1s_{{ vdt_id }}_jaya AS
SELECT site_id, channel_grp, count(1) rgu_ga,
sum(CASE WHEN a.msisdn = c.msisdn THEN 1 ELSE 0 END) subs
FROM `data-bi-prd-935c.bi_mart`.rgs_ga_90d_dly_govt a
LEFT JOIN `data-bi-prd-935c.bi_mart`.rgs_ga_channel_mth_govt b  
ON a.msisdn = b.msisdn AND b.month_id = date(date_trunc(vdt_id - interval 1 month,month)) -- M-1
LEFT JOIN `data-bi-prd-935c.bi_mart`.rgs_mtd_govt c
on a.msisdn = c.msisdn AND c.dt_id = vdt_id
WHERE date_trunc(a.dt_id,month) = date(date_trunc(vdt_id - interval 1 month,month)) -- M-1
  AND (churn_back = 'NO' or recycled = 'YES')
GROUP BY 1, 2 ;

CREATE OR REPLACE TABLE `data-bi-prd-935c.bi_stg`.rgs_m2s_{{ vdt_id }}_jaya AS
SELECT site_id, channel_grp, count(1) rgu_ga,
sum(CASE WHEN a.msisdn = c.msisdn THEN 1 ELSE 0 END) subs
FROM `data-bi-prd-935c.bi_mart`.rgs_ga_90d_dly_govt a
LEFT JOIN `data-bi-prd-935c.bi_mart`.rgs_ga_channel_mth_govt b  
ON a.msisdn = b.msisdn AND b.month_id = date(date_trunc(vdt_id - interval 2 month,month)) -- M-2
LEFT JOIN `data-bi-prd-935c.bi_mart`.rgs_mtd_govt c
on a.msisdn = c.msisdn AND c.dt_id = vdt_id
WHERE date_trunc(a.dt_id,month) = date(date_trunc(vdt_id - interval 2 month,month)) -- M-2
  AND (churn_back = 'NO' or recycled = 'YES')
GROUP BY 1, 2 ;

CREATE OR REPLACE TABLE `data-bi-prd-935c.bi_stg`.rgs_25mb_{{ vdt_id }}_jaya AS
SELECT site_id, channel_grp, count(1) rgu_ga,
sum(CASE WHEN a.msisdn = c.msisdn THEN 1 ELSE 0 END) subs
FROM `data-bi-prd-935c.bi_mart`.rgs_ga_90d_dly_govt a
LEFT JOIN `data-bi-prd-935c.bi_mart`.rgs_ga_channel_mth_govt b  
ON a.msisdn = b.msisdn AND b.month_id = date_trunc(vdt_id,month) 
LEFT JOIN 
( SELECT msisdn, (d_vol/1024/1024) vol_mb
  FROM `data-bi-prd-935c.bi_mart`.voice_data_user_mtd
  WHERE dt_id = vdt_id
    AND (d_vol/1024/1024) >= 25
) c
ON a.msisdn = c.msisdn
WHERE a.dt_id BETWEEN date(date_trunc(vdt_id,month)) AND vdt_id
  AND (churn_back = 'NO' or recycled = 'YES')
GROUP BY 1, 2 ;

--- Insert
delete from `data-bi-prd-935c.bi_mart`.rgs_m1s_m2s_mtd_jaya where dt_id = vdt_id;
insert into `data-bi-prd-935c.bi_mart`.rgs_m1s_m2s_mtd_jaya
SELECT 'GA M-1' kpi, site_id, channel_grp, rgu_ga,
timestamp(current_datetime('+7')) ppn_dttm, vdt_id dt_id FROM `data-bi-prd-935c.bi_stg`.rgs_m1s_{{ vdt_id }}_jaya
UNION ALL
SELECT 'M1S' kpi, site_id, channel_grp, subs,
timestamp(current_datetime('+7')) ppn_dttm, vdt_id dt_id FROM `data-bi-prd-935c.bi_stg`.rgs_m1s_{{ vdt_id }}_jaya
UNION ALL
SELECT 'GA M-2' kpi, site_id, channel_grp, rgu_ga,
timestamp(current_datetime('+7')) ppn_dttm, vdt_id dt_id FROM `data-bi-prd-935c.bi_stg`.rgs_m2s_{{ vdt_id }}_jaya
UNION ALL
SELECT 'M2S' kpi, site_id, channel_grp, subs,
timestamp(current_datetime('+7')) ppn_dttm, vdt_id dt_id FROM `data-bi-prd-935c.bi_stg`.rgs_m2s_{{ vdt_id }}_jaya
UNION ALL
SELECT 'GA MTD' kpi, site_id, channel_grp, rgu_ga,
timestamp(current_datetime('+7')) ppn_dttm, vdt_id dt_id FROM `data-bi-prd-935c.bi_stg`.rgs_25mb_{{ vdt_id }}_jaya
UNION ALL
SELECT 'GA 25MB' kpi, site_id, channel_grp, subs,
timestamp(current_datetime('+7')) ppn_dttm, vdt_id dt_id FROM `data-bi-prd-935c.bi_stg`.rgs_25mb_{{ vdt_id }}_jaya
;
--INVALIDATE METADATA `data-bi-prd-935c.bi_mart`.rgs_m1s_m2s_mtd_jaya ;

--- Drop Temp
DROP TABLE `data-bi-prd-935c.bi_stg`.rgs_m1s_{{ vdt_id }}_jaya ;
DROP TABLE `data-bi-prd-935c.bi_stg`.rgs_m2s_{{ vdt_id }}_jaya ;
DROP TABLE `data-bi-prd-935c.bi_stg`.rgs_25mb_{{ vdt_id }}_jaya ;