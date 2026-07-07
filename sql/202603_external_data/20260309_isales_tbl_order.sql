DECLARE  vdt_id DATE DEFAULT @vdt_id;

delete from `data-bi-prd-935c.bi_ext.isales_tbl_order`  where updatedon = vdt_id;

EXECUTE IMMEDIATE FORMAT("""
INSERT INTO `data-bi-prd-935c.bi_ext.isales_tbl_order`
SELECT *
FROM EXTERNAL_QUERY(
  "data-bi-prd-935c.asia-southeast2.data-bi-isales-prd",
  '''
  SELECT 
    o.createdon,o.updatedon,o.name,o.nik,o.nokk,o.emailid,o.contactnumber,
    o.sl_code,o.orderid,o.transid,o.customerid,o.billingid,
    o.dateofbirth,o.identitytype,o.nationality,
    o.mothersmaidenname,o.gender,o.country,o.idexpirydate,
    CASE 
        WHEN o.status = 0 THEN 'Open'
        WHEN o.status = 2 THEN 'Active'
        WHEN o.status = 3 THEN 'Failed'
        WHEN o.status = 4 THEN 'Cancel'
        WHEN o.status = 7 THEN 'Verification Pending'
        WHEN o.status = 8 THEN 'Back to Sales'
        WHEN o.status = 9 THEN 'OTP Sent'
        WHEN o.status = 10 THEN 'OTP Failed'
        WHEN o.status = 11 THEN 'Whatsapp Failed'
        WHEN o.status = 12 THEN 'Verification Rejected'
        WHEN o.status = 13 THEN 'Suspend Open'
        WHEN o.status = 14 THEN 'Suspend Inprogress'
        WHEN o.status = 15 THEN 'Suspend Failed'
        WHEN o.status = 16 THEN 'Suspended'
        WHEN o.status = 17 THEN 'Termination Verificaion Pending'
        WHEN o.status = 18 THEN 'Termination Open'
        WHEN o.status = 19 THEN 'Termination Inprogress'
        WHEN o.status = 20 THEN 'Termination Failed'
        WHEN o.status = 21 THEN 'Terminated'
        WHEN o.status = 22 THEN 'Termination Rejected'
        WHEN o.status = 23 THEN 'Consent Pending'
        ELSE 'Unknown status'
    END AS status_text,
    o.channel,o.ftthpackage,o.paymentamount,
    o.plnmeternumber,o.corspemail,o.altcontactnumber,
    o.whatsappnumber,o.propertystatus,o.whatsappverified,
    o.otpdelmode,o.ordernumber,o.kycstatus,o.orderstatusreason,
    o.isprimary,
    CASE 
        WHEN o.paymentstatus = 0 THEN 'payment pending'
        WHEN o.paymentstatus = 2 THEN 'payment complete'
        ELSE 'Unknown status'
    END AS paymentstatus_text,
    o.placeofbirth,o.city,o.province,o.district,
    o.ward,o.commercialname,o.clustername
  FROM ftth.tblorders o
  WHERE CAST(o.updatedon AS DATE) = "%s"
    AND o.status IS NOT NULL
  ORDER BY o.updatedon ASC
  '''
)
""", CAST(vdt_id AS STRING)
);