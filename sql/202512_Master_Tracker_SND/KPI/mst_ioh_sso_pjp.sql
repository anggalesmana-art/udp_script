   declare vdt_id date default @vdt_id;

--IM3

---------------- sso &  sso_pjp ----------------
-- delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi in ('sso_pjp', 'sso_all') and brand = 'IM3' and dt_id = vdt_id;
insert into `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail 
with 
ga as (
    select *  from 
            (
                select a.msisdn, a.dt_id ga_dt, a.site_id, organization_id, flag_quality, main_price_acm2, flag_sp,channel_grp
                 from `data-bi-prd-935c.bi_mart`.rgs_ga_90d_dly_govt a
                join (select *
                        from `data-bi-prd-935c.bi_mart`.rgs_ga_channel_mth_govt 
                        where ga_dt between date_trunc(vdt_id,month) and vdt_id 
                      )b
                on a.msisdn = b.msisdn and a.dt_id = b.ga_dt
                where dt_id between date_trunc(vdt_id,month) and vdt_id 
                and (churn_back = 'NO' or recycled = 'YES')
            )x 
        ),
pjp as ( select 
            distinct id_outlet
        from `data-bi-prd-935c.bi_snd.pre_ref_outlet_mapping_im3`
        where parse_date('%Y%m%d',concat(cast(mth_id as string),'01')) = date_trunc(vdt_id,month)
        ),
nbs as (
        select * from 
        (
        select *, 
        ROW_NUMBER() OVER (partition by organization_id, date_trunc(dt_id,month) ORDER BY dt_id desc) AS rn 
        from  `data-bi-prd-935c.bi_mart`.outlet_loc_ns 
        where date_trunc(dt_id,month) = date_trunc(vdt_id,month)
        )a
        where rn = 1
        )
-- SSO PJP
select 'IM3' brand, 'site' level, id as level_value, 
    sum(cast(sso as numeric)) value, 
    'mtd' as time_flag, 
     timestamp(current_datetime('+7')) as insert_date,
    'sso_pjp' as kpi_id, 
    vdt_id as dt_id
from
(
    select site_id id, count(distinct organization_id) sso 
    from
    (
        select a.organization_id, b.site_id
        from ga a 
            left join nbs b   
        on a.organization_id=b.organization_id
            join pjp c 
        on a.organization_id=c.id_outlet
    )a
    group by 1
)a
group by 1,2,3,5,6,7,8
------- 
union all 
-- SSO 
select 'IM3' brand, 'site' level, id as level_value, 
    sum(cast(sso as numeric)) value, 
    'mtd' as time_flag, 
     timestamp(current_datetime('+7')) as insert_date,
    'sso_all' as kpi_id, 
    vdt_id as dt_id
from
(
    select site_id id, count(distinct organization_id) sso 
    from
    (
        select a.organization_id, b.site_id
        from ga a 
            left join nbs b   
        on a.organization_id=b.organization_id
    )a
    group by 1
)a
group by 1,2,3,5,6,7,8
;


---------------- sso_pjp_outlet ----------------
-- delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi in ('sso_pjp_outlet') and brand = 'IM3' and dt_id = vdt_id;

insert into `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail 
with 
ga as (
    select *  from 
            (
                select a.msisdn, a.dt_id ga_dt, a.site_id, organization_id, flag_quality, main_price_acm2, flag_sp,channel_grp
                 from `data-bi-prd-935c.bi_mart`.rgs_ga_90d_dly_govt a
                join (select *
                        from `data-bi-prd-935c.bi_mart`.rgs_ga_channel_mth_govt 
                        where ga_dt between date_trunc(vdt_id,month) and vdt_id 
                      )b
                on a.msisdn = b.msisdn and a.dt_id = b.ga_dt
                where dt_id between date_trunc(vdt_id,month) and vdt_id 
                and (churn_back = 'NO' or recycled = 'YES')
            )x 
        ),
pjp as ( select 
            distinct id_outlet
        from `data-bi-prd-935c.bi_snd.pre_ref_outlet_mapping_im3`
        where parse_date('%Y%m%d',concat(cast(mth_id as string),'01')) = date_trunc(vdt_id,month)
        )
-- SSO OUTLET
select 'IM3' brand, 'outlet' level, organization_id as level_value, 
    count(organization_id)  value, 
    'mtd' as time_flag, 
     timestamp(current_datetime('+7')) as insert_date,
    'sso_pjp_outlet' as kpi_id, 
    vdt_id as dt_id
from
(
        select distinct a.organization_id
        from ga a 
            join pjp c 
        on a.organization_id=c.id_outlet
)a
group by 1,2,3,5,6,7,8
;

--------------------------------------
------------- DSSO -------------------
--------------------------------------

-- delete from  `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where dt_id = vdt_id and kpi = 'sso_daily' and brand = 'IM3';
insert into `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail  
select 
    'IM3' brand, 'site' level, site_id as level_value, 
    cast(sum(amount) as numeric) value, 
    'mtd' as time_flag, 
    timestamp(current_datetime('+7')) as insert_date,
    'sso_daily' as kpi_id, 
    vdt_id as dt_id
from
    (
        --ver 2
        select
            dt_id,  
            site_id,
            'SSO_Daily' parameter,
            count(organization_id) amount
        from
            (
                select 
                    a.dt_id,
                    b.organization_id,
                    loc_ns.site_id,
                    count(a.msisdn) cnt
                from `data-bi-prd-935c.bi_mart`.rgs_ga_90d_dly_govt a
                join `data-bi-prd-935c.bi_mart`.rgs_ga_channel_mth_govt b
                    on a.msisdn = b.msisdn
                    and a.dt_id = b.ga_dt
                left join 
                    (
                        select * from
                            (
                                select
                                    dt_id,
                                    a.site_id,
                                    concat(kecamatan_nm,'|',kabkot_nm) kec_unik,
                                    organization_id,
                                    organization_name,
                                    ROW_NUMBER() OVER (partition by organization_id, date_trunc(dt_id,month) ORDER BY dt_id desc) AS rn 
                                from
                                    `data-bi-prd-935c.bi_mart`.outlet_loc_ns a
                                left join
                                    `data-bi-prd-935c.bi_mart`.ref_site b
                                    on a.site_id = b.site_id
                                where
                                    (
                                        (date_trunc(dt_id,month) = date_trunc(vdt_id,month) and a.dt_id <= vdt_id)  
                                    )
                            ) a 
                        where rn = 1
                    ) loc_ns
                    on b.organization_id = loc_ns.organization_id 
                    and b.month_id = date_trunc(loc_ns.dt_id,month)
                where 
                    (
                        (date_trunc(a.dt_id,month) = date_trunc(vdt_id,month) and a.dt_id <= vdt_id)  
                    )
                and (churn_back = 'NO' OR recycled = 'YES')
                -- and flag_quality = 'a. >=10K' 
                -- and b.main_price_acm2 >= 10000
                group by 1,2,3
            ) a 
        join
            (
                select  distinct parse_date('%Y%m',cast(mth_id as string)) mth_id, id_outlet
                from `data-bi-prd-935c.bi_snd.pre_ref_outlet_mapping_im3`
                where parse_date('%Y%m',cast(mth_id as string)) = (date_trunc(vdt_id,month))
                and mth_id is not null
            ) pjp
            on a.organization_id = pjp.id_outlet
            and date_trunc(dt_id,month) = pjp.mth_id
        group by 1,2,3
    )a 
group by 1,2,3,5,6,7,8
;


--3ID

--- depends on GA jobs 

-- DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
-- WHERE kpi IN ('sso_pjp_dly') AND dt_id = vdt_id and brand = '3ID';


INSERT INTO `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
SELECT '3ID' as brand,
'site_id' level,
x.site_id level_value,
COUNT(DISTINCT a.book_qrcode_final) value,
'dly' time_flag,
timestamp(current_datetime('+7')) insert_date,
'sso_pjp_dly' kpi,
vdt_id dt_id
FROM `data-bi-prd-935c.bi_mart`.snd_rgu_ga_new_detail a
INNER JOIN (
    SELECT
        parse_date('%Y%m%d',concat(cast(mth_id as string),'01')) AS mth_id,
        retailer_qrcode AS qr_code,
        mp3_name AS partner_name,
        branch,
        se_partnerid AS dse_code
    FROM `data-bi-prd-935c.bi_snd.pre_ref_outlet_mapping_3id` b
    WHERE parse_date('%Y%m%d',concat(cast(mth_id as string),'01')) = date_trunc(vdt_id,month)
) b ON date_trunc(a.load_dt_sk_id,month) = b.mth_id AND a.book_qrcode_final = b.qr_code
LEFT JOIN `data-bi-prd-935c.bi_mart`.stg_v_map_tgt_ret_details_hist x ON a.load_dt_sk_id = x.dt AND a.book_qrcode_final = x.ret_qr_cd
WHERE a.load_dt_sk_id= vdt_id 
GROUP BY 1,2,3,5,7,8;



INSERT INTO `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
SELECT '3ID' as brand,
'outlet' level,
a.book_qrcode_final level_value,
COUNT(DISTINCT a.book_qrcode_final) value,
'dly' time_flag,
timestamp(current_datetime('+7')) insert_date,
'sso_pjp_dly' kpi,
vdt_id  dt_id
FROM `data-bi-prd-935c.bi_mart`.snd_rgu_ga_new_detail a
INNER JOIN (
    SELECT
        parse_date('%Y%m%d',concat(cast(mth_id as string),'01')) AS mth_id,
        retailer_qrcode AS qr_code,
        mp3_name AS partner_name,
        branch,
        se_partnerid AS dse_code
    FROM `data-bi-prd-935c.bi_snd.pre_ref_outlet_mapping_3id` b
    WHERE parse_date('%Y%m%d',concat(cast(mth_id as string),'01')) = date_trunc(vdt_id,month)
) b ON date_trunc(a.load_dt_sk_id,month) = b.mth_id AND a.book_qrcode_final = b.qr_code
LEFT JOIN `data-bi-prd-935c.bi_mart`.stg_v_map_tgt_ret_details_hist x ON a.load_dt_sk_id = x.dt AND a.book_qrcode_final = x.ret_qr_cd
WHERE a.load_dt_sk_id= vdt_id
GROUP BY 1,2,3,5,7,8;

--   DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
--     WHERE kpi IN ('sso_all') AND dt_id = vdt_id and brand = '3ID';
  
    INSERT INTO `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail   
    SELECT '3ID' as brand,
    'site_id' level,
    x.site_id level_value,
    COUNT(DISTINCT a.book_qrcode_final) value,
    'mtd' time_flag,
    CURRENT_TIMESTAMP() insert_date,
    'sso_all' kpi,
    vdt_id dt_id 
    FROM `data-bi-prd-935c.bi_mart.snd_rgu_ga_new_detail` a 
    LEFT JOIN `data-bi-prd-935c.bi_mart.stg_v_map_tgt_ret_details_hist` x ON a.load_dt_sk_id = x.dt AND a.book_qrcode_final = x.ret_qr_cd  
    WHERE a.load_dt_sk_id >= DATE_TRUNC(vdt_id, MONTH) AND a.load_dt_sk_id <= vdt_id
    GROUP BY 1,2,3,5,7,8;

 -- SSO PJP
    INSERT INTO `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail   
    SELECT '3ID' as brand,
    'outlet' level,
    a.book_qrcode_final level_value,
    COUNT(DISTINCT a.book_qrcode_final) value,
    'mtd' time_flag,
    CURRENT_TIMESTAMP() insert_date,
    'sso_all' kpi,
    vdt_id dt_id 
    FROM `data-bi-prd-935c.bi_mart.snd_rgu_ga_new_detail` a 
    LEFT JOIN `data-bi-prd-935c.bi_mart.stg_v_map_tgt_ret_details_hist` x ON a.load_dt_sk_id = x.dt AND a.book_qrcode_final = x.ret_qr_cd  
    WHERE a.load_dt_sk_id  >= DATE_TRUNC(vdt_id, MONTH) AND a.load_dt_sk_id <= vdt_id
    GROUP BY 1,2,3,5,7,8;

    -- DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    -- WHERE kpi IN ('sso_all_dly') AND dt_id = vdt_id and brand = '3ID';
    
  
 
  -- SSO PJP
    INSERT INTO `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail   
    SELECT '3ID' as brand,
    'site_id' level,
    x.site_id level_value,
    COUNT(DISTINCT a.book_qrcode_final) value,
    'dly' time_flag,
    CURRENT_TIMESTAMP() insert_date,
    'sso_all_dly' kpi,
    vdt_id dt_id 
    FROM `data-bi-prd-935c.bi_mart.snd_rgu_ga_new_detail` a 
    LEFT JOIN `data-bi-prd-935c.bi_mart.stg_v_map_tgt_ret_details_hist` x ON a.load_dt_sk_id = x.dt AND a.book_qrcode_final = x.ret_qr_cd  
    WHERE a.load_dt_sk_id= vdt_id
    GROUP BY 1,2,3,5,7,8;

 -- SSO PJP
    INSERT INTO `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail   
    SELECT '3ID' as brand,
    'outlet' level,
    a.book_qrcode_final level_value,
    COUNT(DISTINCT a.book_qrcode_final) value,
    'dly' time_flag,
    CURRENT_TIMESTAMP() insert_date,
    'sso_all_dly' kpi,
    vdt_id dt_id 
    FROM `data-bi-prd-935c.bi_mart.snd_rgu_ga_new_detail` a 
    LEFT JOIN `data-bi-prd-935c.bi_mart.stg_v_map_tgt_ret_details_hist` x ON a.load_dt_sk_id = x.dt AND a.book_qrcode_final = x.ret_qr_cd  
    WHERE  a.load_dt_sk_id= vdt_id
    GROUP BY 1,2,3,5,7,8;

    -- ========== URO PJP and SSO PJP KPIs ==========
    -- DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
    -- WHERE kpi IN ('sso_pjp') AND dt_id = vdt_id and brand = '3ID';
    
    -- SSO PJP
    INSERT INTO `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail   
    SELECT '3ID' as brand,
    'site_id' level,
    x.site_id level_value,
    COUNT(DISTINCT a.book_qrcode_final) value,
    'mtd' time_flag,
    CURRENT_TIMESTAMP() insert_date,
    'sso_pjp' kpi,
    vdt_id dt_id 
    FROM `data-bi-prd-935c.bi_mart.snd_rgu_ga_new_detail` a 
    INNER JOIN (
        SELECT 
            parse_date('%Y%m',cast(mth_id as string)) AS mth_id,
            retailer_qrcode AS qr_code,
            mp3_name AS partner_name,
            branch,
            se_partnerid AS dse_code
        FROM `data-bi-prd-935c.bi_snd.pre_ref_outlet_mapping_3id` b
        WHERE parse_date('%Y%m',cast(mth_id as string)) = DATE_TRUNC(vdt_id, MONTH)
    ) b ON DATE_TRUNC(a.load_dt_sk_id, MONTH) = b.mth_id AND a.book_qrcode_final = b.qr_code
    LEFT JOIN `data-bi-prd-935c.bi_mart.stg_v_map_tgt_ret_details_hist` x ON a.load_dt_sk_id = x.dt AND a.book_qrcode_final = x.ret_qr_cd  
    WHERE a.load_dt_sk_id >= DATE_TRUNC(vdt_id, MONTH) AND a.load_dt_sk_id <= vdt_id
    GROUP BY 1,2,3,5,7,8;

 -- SSO PJP
    INSERT INTO `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail   
    SELECT '3ID' as brand,
    'outlet' level,
    a.book_qrcode_final level_value,
    COUNT(DISTINCT a.book_qrcode_final) value,
    'mtd' time_flag,
    CURRENT_TIMESTAMP() insert_date,
    'sso_pjp' kpi,
    vdt_id dt_id 
    FROM `data-bi-prd-935c.bi_mart.snd_rgu_ga_new_detail` a 
    INNER JOIN (
        SELECT 
            parse_date('%Y%m',cast(mth_id as string)) AS mth_id,
            retailer_qrcode AS qr_code,
            mp3_name AS partner_name,
            branch,
            se_partnerid AS dse_code
        FROM `data-bi-prd-935c.bi_snd.pre_ref_outlet_mapping_3id` b
        WHERE parse_date('%Y%m',cast(mth_id as string)) = DATE_TRUNC(vdt_id, MONTH)
    ) b ON DATE_TRUNC(a.load_dt_sk_id, MONTH) = b.mth_id AND a.book_qrcode_final = b.qr_code
    LEFT JOIN `data-bi-prd-935c.bi_mart.stg_v_map_tgt_ret_details_hist` x ON a.load_dt_sk_id = x.dt AND a.book_qrcode_final = x.ret_qr_cd  
    WHERE a.load_dt_sk_id >= DATE_TRUNC(vdt_id, MONTH) AND a.load_dt_sk_id <= vdt_id
    GROUP BY 1,2,3,5,7,8;