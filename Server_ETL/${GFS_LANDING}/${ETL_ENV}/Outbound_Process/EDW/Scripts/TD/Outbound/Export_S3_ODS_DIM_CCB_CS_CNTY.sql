ALTER SESSION SET AWSAuth =  '${AWSAUTH}'; 
ALTER SESSION SET AWSEndpoint  = '${AWSENDPOINT}';  

EXPORT TO PARQUET(directory='s3://prd-datamart-vertica-outbound-bc/temp_export/${BUSINESSDATE}/P_OB_S3_ODS_DIM_CCB_CS_CNTY_D')
   OVER(PARTITION BY DATA_DT)
   AS
    select
    file_id,
    file_name,
    cnty_code,
    cnty_desc,
    ntnt_desc,
    crtd_dttm,
    crtd_by,
    last_chng_dttm,
    last_chng_by,
    execution_id,
    load_date,
    load_user,
    process_name
    from (
    select
    file_id,
    file_name,
    cnty_code,
    cnty_desc,
    ntnt_desc,
    crtd_dttm,
    crtd_by,
    last_chng_dttm,
    last_chng_by,
    execution_id,
    load_date,
    load_user,
    process_name,
    TO_CHAR(file_date,'YYYYMMDD') AS DATA_DT
    from  
    dtpvto.dim_ccb_cs_cnty
    WHERE file_date  =  DATE'${BUSINESS_DATE}' 
    ) a;



