DECLARE v_dt DATE DEFAULT @vdt_id;
DECLARE v_mth DATE DEFAULT DATE_TRUNC(v_dt, MONTH);
DECLARE v_report_dt STRING DEFAULT FORMAT_DATE('%d', v_dt);



--delete
delete from `data-bi-prd-935c.bi_mart.pre_ref_retailer_hirarki`
where mth_id = v_mth
;

-- Insert
insert into `data-bi-prd-935c.bi_mart.pre_ref_retailer_hirarki`
select 
  v_mth mth
  ,case
      when
        (
        case 
          when (case when upper(a.se_name) like '%MPTHREE%' then 'MP3' else upper(a.se_name) end) like '%DSF%' then 'DSF'
          when (case when upper(a.se_name) like '%MPTHREE%' then 'MP3' else upper(a.se_name) end)='MP3' then 'MP3'
          else a.mp3_name 
        end 
        ) like '%KIOSK%' then 'SDP'
      else (
        case 
          when (case when upper(a.se_name) like '%MPTHREE%' then 'MP3' else upper(a.se_name) end) like '%DSF%' then 'DSF'
          when (case when upper(a.se_name) like '%MPTHREE%' then 'MP3' else upper(a.se_name) end)='MP3' then 'MP3' 
          else 'DSE'
        end 
        )
    end groupin
  ,a.retailer_qrcode outlet_id
  ,a.retailer_outlet_name outlet_name
  ,b.ts_name
  ,c.circle circle_hierarchy
  ,c.hor region_hierarchy
  ,c.hos area_hierarchy
  ,bm_location branch_hierarchy
  ,d.circle circle_nbs
  ,d.hor region_nbs
  ,d.hos area_nbs
  ,d.branch branch_nbs
  ,a.ret_reg_date
  ,a.mp3_name
  ,a.mp3_partnerid
  ,SPLIT(d.kec_unik, '|')[OFFSET(1)] kabupaten
  ,SPLIT(d.kec_unik, '|')[OFFSET(0)] kecamatan
  , ret_type
  ,b.ts_id
  ,b.hoo_name
from `data-dtptechm-prd-c7ca.dwh.retailer_hierarchy` a
left join
  `data-bi-prd-935c.bi_mart.angie_hrchy_dim_hst` b
  on a.retailer_qrcode = b.partner_qr_cd 
  and b.hrchy_type = 'Retailer'
  and mth = v_mth
left join
  (
    select 
      DISTINCT
      circle,
      region hor,
      area hos,
      mc_ts,
    from `data-bi-prd-935c.bi_snd.pre_ref_hirarki_territory_ioh`
    where parse_date('%Y%m',cast(mth as string)) = v_mth
    and brand = '3ID'
  ) c
  on b.ts_id = c.mc_ts
left join
  (
    select 
      a.id,
      b.circle,
      b.region hor,
      b.area hos,
      b.branch,
      a.kec_unik
    from `data-bi-prd-935c.bi_snd.pre_ref_lowlevel_mth_3id` a
    left join `data-bi-prd-935c.bi_snd.pre_ref_hirarki_territory_ioh` b
      on a.kec_unik = b.kecamatan
      and b.brand = '3ID'
      and parse_date('%Y%m',cast(b.mth as string)) = v_mth
    where mth_id = v_mth
    and a.flag = 'OUTLET-NBS'
  ) d
  on a.retailer_qrcode = d.id
where 
  periode_data = v_dt
and trx_type='Owner'
and b.rsh_name not in ('EDWIN WAHYUDIN','POOL RSH','RSH CIGNIFY','RSH TEST')
and b.roh_name not in ('DOH CIGNIFY','DOH POOL','DOH THREE STORE')
and a.retailer_qrcode not in ('08931111143','08931111132','08931111117')
-- and ret_type in ('A','B')
;


