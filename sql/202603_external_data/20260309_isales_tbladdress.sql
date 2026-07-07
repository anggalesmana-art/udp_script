DECLARE  vdt_id DATE DEFAULT @vdt_id;

delete from `data-bi-prd-935c.bi_ext.isales_tbladdress`  where SAFE_CAST(createdon as date) = vdt_id;
EXECUTE IMMEDIATE FORMAT("""
insert into `data-bi-prd-935c.bi_ext.isales_tbladdress` 
SELECT *
FROM EXTERNAL_QUERY(
  "data-bi-prd-935c.asia-southeast2.data-bi-isales-prd",
  '''
  SELECT * FROM ftth.tbladdress WHERE CAST(createdon as date) = "%s"
  '''
)
""", CAST(vdt_id AS string)
);