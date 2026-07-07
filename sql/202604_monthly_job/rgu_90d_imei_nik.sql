declare vdt_id date default '2026-04-10';

--- Temp Table
CREATE OR REPLACE TABLE `data-bi-prd-935c.bi_stg`.last_imei_20260410_tmp as
SELECT msisdn, dt_id, imei
FROM 
( SELECT msisdn, dt_id, imei,
  ROW_NUMBER() OVER (PARTITION BY msisdn ORDER BY dt_id DESC) ranks 
  FROM `data-dtp-prd-aa1a.smy.ar_cst_dly_smy`
  WHERE dt_id between timestamp(date_trunc(vdt_id,month)) and timestamp(vdt_id)
    AND imei IS NOT NULL
	AND length(imei) >= 14
    AND imei NOT LIKE '%000000000000%'
) x
WHERE ranks = 1 ;

CREATE OR REPLACE TABLE `data-bi-prd-935c.bi_stg`.last_nik_20260410_tmp as
SELECT msisdn, dt_id, nik 
FROM 
( SELECT msisdn, dt_id, nik,
  ROW_NUMBER() OVER (PARTITION BY msisdn ORDER BY dt_id DESC) ranks 
  FROM `data-dtp-prd-aa1a.smy.ar_cst_dly_smy`
  WHERE dt_id between timestamp(date_trunc(vdt_id,month)) and timestamp(vdt_id)
    AND nik IS NOT NULL
    AND length(nik) = 16
) x
WHERE ranks = 1 ;
  
--- Insert
delete from `data-bi-prd-935c.bi_mart`.last_imei_nik_mly where mth_id = date_trunc(vdt_id,month);
insert into  `data-bi-prd-935c.bi_mart`.last_imei_nik_mly 
SELECT coalesce(a.msisdn,b.msisdn) msisdn, imei, a.dt_id AS imei_dt,
nik, b.dt_id AS nik_dt, timestamp(current_datetime('+7')) AS ppn_dttm, date_trunc(vdt_id,month) AS mth_id 
FROM `data-bi-prd-935c.bi_stg`.last_imei_20260410_tmp a
FULL OUTER JOIN `data-bi-prd-935c.bi_stg`.last_nik_20260410_tmp b
ON a.msisdn = b.msisdn ;

--- Drop Temp Table
DROP TABLE `data-bi-prd-935c.bi_stg`.last_imei_20260410_tmp;
DROP TABLE `data-bi-prd-935c.bi_stg`.last_nik_20260410_tmp;

-- RGU 90D Subs
CREATE TABLE `data-bi-prd-935c.bi_stg`.rgs_90r_govt as
SELECT msisdn, max(actvn_dt) AS actvn_dt,
min(dt_id) AS dt_min, max(dt_id) AS dt_max, 
sum(CASE WHEN dt_id BETWEEN last_day(vdt_id,month) - interval 30 day AND last_day(vdt_id,month) THEN total_rev ELSE 0 END) tot_rev_m0,
sum(CASE WHEN dt_id BETWEEN last_day(vdt_id,month) - interval 60 day AND last_day(vdt_id,month) - interval 31 day THEN total_rev ELSE 0 END) tot_rev_m1,
sum(CASE WHEN dt_id BETWEEN last_day(vdt_id,month) - interval 90 day AND last_day(vdt_id,month) - interval 61 day THEN total_rev ELSE 0 END) tot_rev_m2
FROM `data-bi-prd-935c.bi_mart`.rgs_nogovt_dly 
WHERE dt_id >= date_trunc(vdt_id - interval 2 month,month) AND dt_id <= last_day(vdt_id,month) 
  AND (flag_status = 'Active 2' OR ifnull(total_rev,0)>0)
GROUP BY msisdn ;


-- RGU 90D HVC
CREATE OR REPLACE TABLE `data-bi-prd-935c.bi_stg`.rgs_90r_govt_hvc AS
SELECT x.*, 
CASE WHEN subs_l3m = 0 THEN 'd.Non RGE'
     WHEN tot_l3m_rev/subs_l3m <= 30000  THEN 'c.<=30K'
     WHEN tot_l3m_rev/subs_l3m <= 100000 THEN 'b.30K-100K'
     WHEN tot_l3m_rev/subs_l3m >  100000 THEN 'a.>100K'
END arpu,
CASE WHEN subs_l3m = 0 THEN 0
     ELSE (tot_l3m_rev/subs_l3m)
END avg_rev
FROM (	 
SELECT a.*, 
(tot_rev_m0+tot_rev_m1+tot_rev_m2) tot_l3m_rev,
( (CASE WHEN tot_rev_m0 > 0 THEN 1 ELSE 0 END) +
  (CASE WHEN tot_rev_m1 > 0 THEN 1 ELSE 0 END) +
  (CASE WHEN tot_rev_m2 > 0 THEN 1 ELSE 0 END) ) subs_l3m
FROM `data-bi-prd-935c.bi_stg`.rgs_90r_govt a ) x ;

-- RGU 90D Site
CREATE TABLE `data-bi-prd-935c.bi_stg`.rgs_90r_govt_site as
SELECT p.*, a.site_id, ifnull(a.site_id, ifnull(b.site_id, c.site_id)) AS site_id2
FROM `data-bi-prd-935c.bi_stg`.rgs_90r_govt p
LEFT JOIN
( SELECT msisdn, site_id FROM `data-bi-prd-935c.bi_mart`.all_90d_fav_loc_dly 
  WHERE dt_id = last_day(vdt_id,month) ) a
ON p.msisdn = a.msisdn 
LEFT JOIN
( SELECT msisdn, site_id FROM `data-bi-prd-935c.bi_mart`.all_90d_fav_loc_dly 
  WHERE dt_id = last_day(vdt_id - interVal 2 month,month) ) b
ON p.msisdn = b.msisdn 
LEFT JOIN
( SELECT msisdn, site_id FROM `data-bi-prd-935c.bi_mart`.all_90d_fav_loc_dly 
  WHERE dt_id = last_day(vdt_id,month) + interval 2 day ) c
  ON p.msisdn = c.msisdn;


delete from `data-bi-prd-935c.bi_mart.rgu_90d_imei_nik` where dt_id = last_day(vdt_id,month);
INSERT into `data-bi-prd-935c.bi_mart.rgu_90d_imei_nik` 
SELECT a.msisdn, a.actvn_dt, a.dt_min, a.dt_max, c.first_rgu, 
a.tot_rev_m0, a.tot_rev_m1, a.tot_rev_m2, 
coalesce(p.imei,q.imei,r.imei) imei, coalesce(p.nik,q.nik,r.nik) nik,
a.svc_class_code, a.site_id2 site_id, timestamp(current_datetime('+7')) ppn_dttm, last_day(vdt_id,month) dt_id
FROM `data-bi-prd-935c.bi_stg`.rgs_90r_govt_site a
LEFT JOIN `data-bi-prd-935c.bi_mart`.last_imei_nik_mly p
ON a.msisdn = p.msisdn AND p.mth_id = date_trunc(vdt_id,month)
LEFT JOIN `data-bi-prd-935c.bi_mart`.last_imei_nik_mly q
ON a.msisdn = q.msisdn AND q.mth_id = date_trunc(vdt_id - interval 1 month,month)
LEFT JOIN `data-bi-prd-935c.bi_mart`.last_imei_nik_mly r
ON a.msisdn = r.msisdn AND r.mth_id = date_trunc(vdt_id - interval 2 month,month)
LEFT JOIN biadm.umr_first_rgs_govt c
ON a.msisdn = c.msisdn AND c.mth_id = date_trunc(vdt_id,month) ;