truncate table `data-bi-prd-935c.bi_ext.isales_tbl_users` ;
insert into `data-bi-prd-935c.bi_ext.isales_tbl_users` 
SELECT *
FROM EXTERNAL_QUERY(
  "data-bi-prd-935c.asia-southeast2.data-bi-isales-prd",
  "SELECT * FROM `indosat_salestools`.tbl_users" 
);