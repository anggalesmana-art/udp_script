--IM3
declare vdt_id date default @vdt_id;

-------  TRADE SUPPLY  --------------
--delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi in ('trade_supply')
--and dt_id = vdt_id and level = 'outlet'
--;

--delete from `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail where kpi in ('site_trade_supply')
--and dt_id = vdt_id 
--;

insert into `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
with trade_supply as (
        --SELLIN--
        select
            safe.parse_date('%d-%b-%Y',left(transaction_datetime,11)) dt_id,
            saldomobo_id mpc,
            dest_saldomobo_id outlet,
            distribution_type,
            product_category,
            product_name,
            brand,
            count(*) qty,
            sum(cast(price as numeric)) amt
        from
            `data-dtp-prd-aa1a.stg`.mobii_physical_distribution 
        where
            (
                safe.parse_date('%d-%b-%Y',left(transaction_datetime,11)) between date_trunc(vdt_id,month)
                and vdt_id
                and dt_id between timestamp(date_trunc(vdt_id,month))
                and timestamp(vdt_id + interval 1 month)
            )
            and distribution_type in ('Sell In')
            and (product_category in ('Starter Pack','Voucher') or product_subcategory in ('Starter Pack Ori','Voucher'))
            and (
                    product_name not in ('SF IM3 0 LTE','SP IM3 90D LTE (QN)','SP ZERO IM3 90D')
                    or product_name not like '%TEST%'
                )
            and (saldomobo_id LIKE '%D%' or saldomobo_id LIKE 'SDP%')
            and dest_saldomobo_id not like '%D%' 
        group by
            1,2,3,4,5,6,7
        union all
        --INJECT--
        select 
            safe.parse_date('%Y-%m-%d',left(`datetime`,10)) dt_id,
            a.l1_parent_id,
            a.organization_id,
            'Inj' type,
            (case
                when lower(transaction_type) like '%package%' then 'PAKET'
                when lower(transaction_type) like '%voucher%' then 'VOU'
            end) product_category,
            a.product_name,
            brand,
            count(a.transaction_id) hit,
            sum(cast(case when lower(a.transaction_type) in ('evoucher') then a.amount_debit
                        else a.main_price 
                     end as numeric)) amt
            -- sum(cast(a.main_price as numeric)) amt
        from `data-dtp-prd-aa1a.stg`.ifrs_prepaid_salmo a 
        where 
        safe.parse_date('%Y-%m-%d',left(`datetime`,10)) between date_trunc(vdt_id,month) and  vdt_id 
        and date(process_id) between  date_trunc(vdt_id,month) and  vdt_id + interval 1 month
            and a.status_description = 'Success' 
            and a.transaction_status = 'Completed' 
            and lower(a.channel) like '%traditional%' 
            and lower(a.organization_type) like '%outlet%' 
            and (upper(a.organization_id) not like '%DS%' and upper(a.organization_id) not like '%SF%') 
            and lower(a.transaction_type) in (
'purchase data package','bulk purchase package transaction','vouchercardinjection',
'bulk voucher card injection','evoucher',
'3id top up package','3id frc transaction','3id bulk frc transaction'
,'3id unlock','3id cvm','3id top up pulsa'
)
            and (a.cluster IS NULL OR (UPPER(a.cluster) NOT LIKE '%TEST%' AND UPPER(a.cluster) NOT LIKE '%SEV%')) 
            and upper(a.product_name) not like 'PULSA%'
            -- and coalesce(substring(b_msisdn, 1,5),'') not in ('62895', '62896', '62897', '62898', '62899')
            --- and coalesce(b_msisdn,'') not in ('6289673984079','6289673982458','6289673956518','6289673945191','6289673984391') 
        group by
            1,2,3,4,5,6,7
),
nbs as (
          select site_id, organization_id, organization_name, 'IM3' brand from 
                    (select dt_id, site_id,region, circle, area,sales_area,sales_cluster,
                        micro_cluster,organization_id,organization_name, 
                        ROW_NUMBER() OVER (partition by organization_id ORDER BY dt_id desc) AS rn 
                        from `data-bi-prd-935c.bi_mart`.outlet_loc_ns where date_trunc(dt_id,month)<= date_trunc(vdt_id,month)
            ) a where rn=1 
        union all 
        SELECT site_id, a.ret_qr_cd organization_id, b.partner_shop_nm organization_name, '3ID' brand
                FROM (
                SELECT dt,ret_qr_cd,site_id,row_number() over (partition by ret_qr_cd order by dt desc) rnk
                FROM `data-bi-prd-935c.bi_mart`.stg_v_map_tgt_ret_details_hist
                WHERE site_id <>'' and dt<=vdt_id
                ) a 
        left join (
        select * from `data-bi-prd-935c.bi_mart`.angie_hrchy_dim_hst where hrchy_type='Retailer' and partner_Status='Active' and mth=date_trunc(vdt_id,month)
        ) b 
        on a.ret_qr_cd=b.partner_qr_cd
        WHERE rnk=1
        )
-- TRADE SUPPLY 
select brand, 'outlet' level, outlet as level_value, 
    sum(cast(amt as numeric)) value, 
    'mtd' as time_flag, 
     timestamp(current_datetime('+7')) as insert_date,
    'trade_supply' as kpi_id, 
    vdt_id dt_id
from trade_supply
group by 1,2,3,5,6,7,8
union all 
--- SITE TRADE SUPPLY 
select brand, case when brand = 'IM3' then 'site' else 'site_id' end as level, 
    site_id as level_value, 
    cast(sum(amt) as numeric) value, 
    'mtd' as time_flag, 
     timestamp(current_datetime('+7')) as insert_date,
     case when brand = 'IM3' then 'site_trade_supply'  else 'trade_supply'end  as kpi_id, 
     vdt_id as dt_id
from 
    (
    select a.brand, a.outlet, b.site_id, sum(amt)amt
        from trade_supply a
        left join nbs b 
    on a.outlet=b.organization_id and a.brand=b.brand
    group by 1,2,3
    )a
group by 1,2,3,5,6,7,8
;

--3ID
--- chain snd funnel related 

--DELETE FROM `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
--WHERE lower(kpi) IN ('trade_supply') AND dt_id = vdt_id and level='site_id' and brand = '3ID';

INSERT INTO `data-bi-prd-935c.bi_mart`.ioh_snd_master_kpi_detail
SELECT '3ID' as brand,
'site_id' level,
coalesce(site_id, 'N/A') level_value,
sum(cast(net as numeric))val,
'mtd' time_flag,
timestamp(current_datetime('+7')) insert_date,
lower('trade_supply')kpi,
vdt_id dt_id
FROM
(
    --- 1. Trade Supply Voucher (UNLOCK REGULAR_VOUCHER SUPPLY)
    SELECT vdt_id dt ,partner_qr_cd,site_id,sum(net_Revenue) net
    FROM `data-bi-prd-935c.bi_mart`.dm_snd_voucher a
    LEFT JOIN (SELECT * from `data-bi-prd-935c.bi_mart`.angie_hrchy_dim_hst where hrchy_type='Retailer' and partner_Status='Active' and mth=date_trunc(vdt_id,month) ) b on a.qr_Cd=b.partner_qr_cd
    LEFT OUTER JOIN
    (
        SELECT ret_qr_cd,site_id
        FROM (SELECT dt,ret_qr_cd,site_id,row_number() over (partition by ret_qr_cd order by dt desc) rnk
        FROM `data-bi-prd-935c.bi_mart`.stg_v_map_tgt_ret_details_hist
        WHERE site_id <>'' and dt<=vdt_id) x WHERE rnk=1
    ) c on a.qr_Cd=c.ret_qr_cd
    WHERE sd_type='SUPPLY'
    AND package_type='UNLOCK'
    AND voucher_type in ('REGULAR_VOUCHER','ORI_VOUCHER')
    AND a.dt BETWEEN date_trunc(vdt_id,month) AND vdt_id
    AND upper(bm_location ) NOT IN
    (
        'DVM BM','3 BUSINESS','SIM ONLINE','NA','POOL','3 STORE',
        'SOUTH JAKARTA TEST BM','BSM TRI OFFICIAL STORE'
    )
    GROUP BY 1,2,3

    UNION ALL

    --- 2. Trade Supply RITA (E TOP UP DEMAND/Top Up)
    SELECT vdt_id dt ,a.qr_cd,site_id,sum(net_Revenue)
    FROM `data-bi-prd-935c.bi_mart`.dm_snd_voucher a
    LEFT JOIN (SELECT * from `data-bi-prd-935c.bi_mart`.angie_hrchy_dim_hst where hrchy_type='Retailer' and partner_Status='Active' and mth=date_trunc(vdt_id,month) ) b on a.qr_Cd=b.partner_qr_cd
    LEFT OUTER JOIN
    (
        SELECT ret_qr_cd,site_id
        FROM (SELECT dt,ret_qr_cd,site_id,row_number() over (partition by ret_qr_cd order by dt desc) rnk
        FROM `data-bi-prd-935c.bi_mart`.stg_v_map_tgt_ret_details_hist
        WHERE site_id <>'' and dt<=vdt_id) x WHERE rnk=1
    ) c on a.qr_Cd=c.ret_qr_cd
    WHERE sd_type='DEMAND'
    AND package_type='RITA'
    AND voucher_type='E TOP UP'
    AND a.dt BETWEEN date_trunc(vdt_id,month) AND vdt_id
    AND upper(bm_location ) NOT IN
    (
        'DVM BM','3 BUSINESS','SIM ONLINE','NA','POOL','3 STORE',
        'SOUTH JAKARTA TEST BM','BSM TRI OFFICIAL STORE'
    )
    GROUP BY 1,2,3

    UNION ALL

    --- 3. Trade Supply FRC
    SELECT vdt_id dt ,a.partner_qr_cd,site_id,sum(net_Revenue)
    FROM `data-bi-prd-935c.bi_mart`.dm_snd_demand_frc a
    LEFT JOIN (SELECT * from `data-bi-prd-935c.bi_mart`.angie_hrchy_dim_hst where hrchy_type='Retailer' and partner_Status='Active' and mth=date_trunc(vdt_id,month) ) b on a.partner_qr_cd=b.partner_qr_cd
    LEFT OUTER JOIN
    (
        SELECT ret_qr_cd,site_id
        FROM (SELECT dt,ret_qr_cd,site_id,row_number() over (partition by ret_qr_cd order by dt desc) rnk
        FROM `data-bi-prd-935c.bi_mart`.stg_v_map_tgt_ret_details_hist
        WHERE site_id <>'' and dt<=vdt_id) x WHERE rnk=1
    ) c on a.partner_qr_cd=c.ret_qr_cd
    WHERE sd_type='SUPPLY'
    AND a.dt BETWEEN date_trunc(vdt_id,month) AND vdt_id
    AND upper(bm_location ) NOT IN
    (
        'DVM BM','3 BUSINESS','SIM ONLINE','NA','POOL','3 STORE',
        'SOUTH JAKARTA TEST BM','BSM TRI OFFICIAL STORE'
    )
    GROUP BY 1,2,3
) supply
GROUP BY 1,2,3,5,7,8 ;
