declare vdt_id date default @vdt_id;

delete from `data-bi-prd-935c.bi_mart`.seratus_uro_inject_detail where dt_id between date_trunc(vdt_id,month) and vdt_id;
insert into `data-bi-prd-935c.bi_mart`.seratus_uro_inject_detail
select b.site_id,a.organization_id,sum(amount_debit) amt,sum(main_price) main_price,count(1) hits,product_name,trx_type,a.dt_id
from
(select dt_id,organization_id,product_name,
case when lower(transaction_type) like '%package%' then 'MOBO Package'
when lower(transaction_type) like '%reload%' then 'MOBO Reload' end trx_type,
cast(amount_debit as numeric) amount_debit,cast(main_price as numeric) main_price
from `data-bi-prd-935c.bi_mart`.sellout_salmo_dly --ifrs
where dt_id between date_trunc(vdt_id,month) and vdt_id
and (lower(transaction_type) like '%package%' or lower(transaction_type) like '%reload%') and lower(channel)='traditional'
union all
select date(transactiondate),mobo_inj_outlet_id,mobo_inj_pack_name,'FDV Redeem' trx_type,mobo_inj_sales_price,mobo_inj_main_price
from `data-dtp-prd-aa1a.sor`.fdv_mobo_pm_join_match
where date(transactiondate) between date_trunc(vdt_id,month) and vdt_id
and category='MOBO' and pm_voucher_status = 'U'
-- and substring(concat('62',pm_red_msisdn), 1,5) in ('62857','62858','62856','62815','62816','62855','62814')
and concat('62',pm_red_msisdn) not in ('6289673984079','6289673982458','6289673956518','6289673945191','6289673984391') 
--and substr(case when substr(pm_red_msisdn,1,2)!='62' then concat('62',pm_red_msisdn) else pm_red_msisdn end,1,5) in ('62857','62858','62856','62815','62816','62855','62814')
union all
select date(transactiondate),mobo_inj_outlet_id,mobo_inj_pack_name,'FDV Reload' trx_type,mobo_inj_sales_price,mobo_inj_main_price
from `data-dtp-prd-aa1a.sor`.fdv_mobo_pm_join_match_reload
where date(transactiondate) between date_trunc(vdt_id,month) and vdt_id
and category='MOBO' and pm_voucher_status = 'U'
union all
select parse_date('%Y%m%d',transactiondate),inj_outlet_id,inj_pack_name,'Voucher Ori' trx_type,inj_sales_price,inj_main_price
from `data-dtp-prd-aa1a.smy`.smy_dv_redemption
where parse_date('%Y%m%d',transactiondate) between date_trunc(vdt_id,month) and vdt_id and prc_dt between timestamp(date_trunc(vdt_id,month)+interval 1 day) and timestamp(vdt_id + interval 1 day)
and pm_voucher_status = 'U'
union all
select inj_dt,organization_id,product_name,'SP Ori' trx_type,amount_debit,main_price 
from `data-bi-prd-935c.bi_mart`.first_inj_sp_data_mth
where mth_id=date_trunc(vdt_id,month) and inj_dt between date_trunc(vdt_id,month) and vdt_id
and REGEXP_CONTAINS(organization_id, r'^[0-9]+$')) a
left join (select * from
(select site_id,area,sales_area,sales_cluster,micro_cluster,organization_id,organization_name,
ROW_NUMBER() OVER (partition by organization_id ORDER BY dt_id desc nulls last) AS rn
from `data-bi-prd-935c.bi_mart`.outlet_loc_ns
where dt_id between date_trunc(vdt_id,month) and vdt_id) a
where rn=1) b on a.organization_id=b.organization_id
join (select outlet_code from `data-dtp-prd-aa1a.stg`.mobi_master_hierarchy_feed
where dt_id between timestamp(vdt_id - interval 30 day) and timestamp(vdt_id + interval 1 day)
and channel='Traditional' group by 1) d on a.organization_id=d.outlet_code
group by 1,2,6,7,8;


delete from `data-bi-prd-935c.bi_mart.ret_uro_quro_indicator_dly`
where trx_dt_sk_id = vdt_id;
INSERT INTO `data-bi-prd-935c.bi_mart.ret_uro_quro_indicator_dly` with hrchy as(
    select cast(angie_hrchy_sk_id as string) as angie_hrchy_sk_id,
      partner_id,
      cast(partner_qr_cd as string) partner_qr_cd
    from `data-bi-prd-935c.bi_mart.angie_hrchy_dim_hst`
    where mth = date_trunc(vdt_id, month)
  ),
  lms as(
    select booking_date,
      callplan,
      outlet_msisdn_tag,
      outlet_id_tag,
      vouchersrlnum
    from(
        select date(bookingdatetime) booking_date,
          callplan,
          retailermsisdn outlet_msisdn_tag,
          cast(retailerqrcode as string) outlet_id_tag,
          vouchersrlnum,
          row_number () over(
            partition by vouchersrlnum
            order by bookingdatetime desc
          ) rn
        from `data-dtptechm-prd-c7ca`.stg.stg_lms_booking_info lms
        where date(bookingdatetime, 'Asia/Jakarta') between DATE_TRUNC(DATE_SUB(vdt_id, INTERVAL 1 MONTH), MONTH)
          and vdt_id
          and lms.status not in ('REJECTED')
          and lms.reqtype in ('VOUCHER')
      ) tag
    where rn = 1
  )
select AB.trx_dt_sk_id,
  cast(AB.angie_hrchy_sk_id as string) angie_hrchy_sk_id,
  AB.partner_qr_cd,
  (
    CASE
      WHEN ret_uro_amt >= 20000 THEN 'Y'
      ELSE 'N'
    END
  ) as RET_URO_IND,
  (
    CASE
      WHEN RET_QURO_CNT >= 5 THEN 'Y'
      ELSE 'N'
    END
  ) as RET_QURO_IND,
  ret_uro_amt,
  CURRENT_DATETIME() as created_dtm
FROM(
    select trx_dt_sk_id,
      angie_hrchy_sk_id,
      partner_qr_cd,
      SUM(ret_uro_amt) ret_uro_amt,
      SUM(
        CASE
          WHEN ret_quro_amt >= 5000 THEN 1
          ELSE 0
        END
      ) as RET_QURO_CNT
    FROM(
        select vdt_id trx_dt_sk_id,
          angie_hrchy_sk_id,
          transaction_id,
          partner_qr_cd,
          sum(
            case
              when category in (
                'FRC',
                'FRC_PULSA',
                'ADDON_PULSA',
                'ADDON',
                'RITA_PULSA',
                'RITA_TOPUP',
                'MARKUP_RITA',
                'RITA',
                'RITA_VAS_VOUCHER_GAMES',
                'VOUCHER'
              ) then gross_revenue
              else 0
            end
          ) as ret_uro_amt,
          sum(
            case
              when category in (
                'RITA_PULSA',
                'RITA_TOPUP',
                'MARKUP_RITA',
                'RITA',
                'RITA_VAS_VOUCHER_GAMES',
                'VOUCHER'
              ) then gross_revenue
              else 0
            end
          ) as ret_quro_amt
        from (
            select cast(trx_dt_sk_id as date) as trx_dt_sk_id,
              cast(rb.angie_channel_sk_id as string) as angie_hrchy_sk_id,
              cast(partner_qr_cd as string) partner_qr_cd,
              process_nm as category,
              transaction_id,
              SUM(
                CASE
                  WHEN process_nm IN (
                    'FRC_PULSA',
                    'ADDON_PULSA',
                    'RITA_TOPUP',
                    'RITA_PULSA',
                    'UNLOCK_PULSA'
                  ) THEN unearned
                  ELSE gross_revenue
                END
              ) as gross_revenue
            from `data-dtptechm-prd-c7ca.dwh.revenue_base` rb
              left join hrchy on cast(rb.angie_channel_sk_id as string) = hrchy.angie_hrchy_sk_id
            where cast(trx_dt_sk_id as date) >= DATE_TRUNC(vdt_id, MONTH)
              and cast(trx_dt_sk_id as date) <= vdt_id
              and rb.revenue_src_ctgry = 'Ret'
              and process_nm IN (
                'FRC',
                'FRC_PULSA',
                'ADDON_PULSA',
                'ADDON',
                'RITA_PULSA',
                'RITA_TOPUP',
                'MARKUP_RITA',
                'RITA',
                'UNLOCK_PULSA',
                'UNLOCK',
                'MARKUP_UNLOCK',
                'RITA_VAS_VOUCHER_GAMES'
              )
            group by 1,
              2,
              3,
              4,
              5
            UNION ALL
            select vdt_id as trx_dt_sk_id,
              case
                when lms.outlet_id_tag is null then coalesce(
                  cast(ori.angie_hrchy_sk_id as string),
                  cast(vms.angie_hrchy_sk_id as string)
                )
              end angie_hrchy_sk_id,
              case
                when booking_date <= CAST(inuse_dtm AS DATE) then cast(
                  coalesce(
                    lms.outlet_id_tag,
                    ori.partner_qr_cd,
                    hrchy.partner_qr_cd
                  ) as string
                )
                else cast(
                  coalesce(ori.partner_qr_cd, hrchy.partner_qr_cd) as string
                )
              end partner_qr_cd,
              'VOUCHER' as category,
              sid_number,
              sum(
                case
                  when coalesce(vms.pulsa, 0) > 0 then (vms.gross_revenue - vms.pulsa) + vms.pulsa + vms.markup
                  else coalesce(vms.gross_revenue, 0) + coalesce(vms.markup, 0)
                end
              ) as gross_revenue
            from `data-dtptechm-prd-c7ca.dwh.vms_voucher_status_dim` vms
              left join (
                select serial_no,
                  angie_hrchy_sk_id,
                  partner_qr_cd
                From `data-dtptechm-prd-c7ca.dwh.ori_product_datamart` a
                  left join hrchy b on a.retailer_id = b.partner_id
                where REGEXP_CONTAINS(distribution_type, 'Sold from')
                  and inventory_position = 'Retailer'
                  and cast(date_id as date) <= vdt_id --	and date_id <= 20230131
                group by all
              ) ori on vms.sid_number = ori.serial_no
              left join lms on vms.sid_number = lms.vouchersrlnum
              left join hrchy on hrchy.angie_hrchy_sk_id = coalesce(
                ori.angie_hrchy_sk_id,
                cast(vms.angie_hrchy_sk_id as string)
              )
            where create_dtm <= '9999-12-01'
              and serial_status_id = 'SRS05'
              and CAST(inuse_dtm AS DATE) >= DATE_TRUNC(vdt_id, MONTH)
              and CAST(inuse_dtm AS DATE) <= vdt_id
            group by 1,
              2,
              3,
              4,
              5
          ) A
        group by 1,
          2,
          3,
          4
      ) XX
    group by 1,
      2,
      3
  ) AB;


delete from `data-bi-prd-935c.bi_mart`.seratus_q_uro_fdv_mtd
where dt_id = vdt_id;
insert into `data-bi-prd-935c.bi_mart`.seratus_q_uro_fdv_mtd
select a.organization_id,
  organization_name,
  region,
  area,
  sales_area,
  sales_cluster,
  micro_cluster,
  site_id,
  new_1st_inject,
  new_2nd_inject,
  old_sp_inject,
  new_2nd_vou_inject,
  old_vou_inject,
  hits_5k,
case
    when old_sp_inject + new_2nd_inject >= 5 then 1
    else 0
  end q_uro_sp,
  case
    when old_sp_inject + new_2nd_inject + new_2nd_vou_inject + old_vou_inject >= 5
    and old_sp_inject + new_2nd_inject < 5 then 1
    else 0
  end q_uro_fdv,
  hits,
  amt,
  vdt_id dt_id
from (
    select mth,
      organization_id,
      organization_name,
      region,
      area,
      sales_area,
      sales_cluster,
      micro_cluster,
      site_id,
      sum(
        case
          when flag_sp = 'NEW'
          and hits_5k = 1 then 1
          else 0
        end
      ) new_1st_inject,
      sum(
        case
          when flag_sp = 'NEW'
          and trx_type = 'SP'
          and hits_5k > 1 then 1
          else 0
        end
      ) new_2nd_inject,
      sum(
        case
          when flag_sp = 'OLD'
          and trx_type = 'SP'
          and hits_5k >= 1 then hits_5k
          else 0
        end
      ) old_sp_inject,
      sum(
        case
          when flag_sp = 'NEW'
          and trx_type like 'VOUCHER%'
          and hits_5k > 1
          and micro_cluster = micro_cluster_fav then 1
          else 0
        end
      ) new_2nd_vou_inject,
      sum(
        case
          when flag_sp = 'OLD'
          and trx_type like 'VOUCHER%'
          and hits_5k >= 1
          and micro_cluster = micro_cluster_fav then hits_5k
          else 0
        end
      ) old_vou_inject,
      sum(hits_5k) hits_5k,
      sum(hits) hits,
      sum(amt) amt
    from (
        select date_trunc(vdt_id, month) mth,
          a.organization_id,
          b_msisdn,
          flag_sp,
          trx_type,
          organization_name,
          b.region,
          b.area,
          b.sales_area,
          b.sales_cluster,
          b.micro_cluster,
          b.site_id,
          c.site_id site_fav,
          c.micro_cluster micro_cluster_fav,
          sum(
            case
              when main_price >= 5000 then 1
              else 0
            end
          ) hits_5k,
          count(transaction_id) hits,
          sum(amount_debit) amt
        from `data-bi-prd-935c.bi_mart`.seratus_uro_inject_detail_trx_fdv a
          left join (
            select *
            from (
                select site_id,
                  region,
                  area,
                  sales_area,
                  sales_cluster,
                  micro_cluster,
                  organization_id,
                  organization_name,
                  ROW_NUMBER() OVER (
                    partition by organization_id
                    ORDER BY dt_id desc
                  ) AS rn
                from `data-bi-prd-935c.bi_mart`.outlet_loc_ns
                where dt_id between date_trunc(vdt_id, month)
                  and vdt_id
              ) a
            where rn = 1
          ) b on a.organization_id = b.organization_id
          left join (
            select a.site_id,
              msisdn,
              b.micro_cluster
            from `data-bi-prd-935c.bi_mart`.all_90d_fav_loc_dly a
              join `data-bi-prd-935c.bi_mart`.ref_site b on a.site_id = b.site_id --join (select * from `data-bi-prd-935c.bi_mart`.ref_site_mth
              --where month_id=substr(vdt_id,1,6)) b on a.site_id=b.site_id
            where dt_id = vdt_id
          ) c on a.b_msisdn = c.msisdn
        where dt_id between date_trunc(vdt_id, month)
          and vdt_id
        group by 1,
          2,
          3,
          4,
          5,
          6,
          7,
          8,
          9,
          10,
          11,
          12,
          13,
          14
      ) a
    group by 1,
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      9
  ) a;