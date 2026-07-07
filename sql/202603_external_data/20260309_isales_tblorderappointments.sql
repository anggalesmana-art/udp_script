DECLARE  vdt_id DATE DEFAULT @vdt_id;

delete from `data-bi-prd-935c.bi_ext.isales_tblorderappointments`  where SAFE_CAST(createdon as date) = vdt_id;
EXECUTE IMMEDIATE FORMAT("""
insert into `data-bi-prd-935c.bi_ext.isales_tblorderappointments` 
SELECT *
FROM EXTERNAL_QUERY(
  "data-bi-prd-935c.asia-southeast2.data-bi-isales-prd",
  '''
  SELECT * FROM ftth.tblorderappointments WHERE CAST(createdon as date) = "%s"
  '''
)
""", CAST(vdt_id AS string)
);