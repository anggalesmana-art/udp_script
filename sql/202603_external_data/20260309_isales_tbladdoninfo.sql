truncate table `data-bi-prd-935c.bi_ext.isales_tbladdoninfo` ;
insert into `data-bi-prd-935c.bi_ext.isales_tbladdoninfo` 
SELECT *
FROM EXTERNAL_QUERY(
  "data-bi-prd-935c.asia-southeast2.data-bi-isales-prd",
  "SELECT * FROM ftth.tbladdoninfo" 
);