ALTER SESSION SET AWSAuth =  '${AWSAUTH}';
ALTER SESSION SET AWSEndpoint  = '${AWSENDPOINT}';  
EXPORT TO PARQUET(directory='s3://prd-datamart-vertica-outbound-bc/temp_export/${BUSINESSDATE}/P_OB_S3_DIM_M_PTRO_MSG_PTRN_D',
                ifDirExists='append')
   OVER(PARTITION BY DATA_DT)
   AS
   select
FILE_ID,FILE_NAME,Pattern_ID,Name,Actual_Name,FILE_DATE,EXECUTION_ID,LOAD_DATE,LOAD_USER,PROCESS_NAME
 
   from 
   (select *,TO_CHAR(FILE_DATE ,'YYYYMMDD') as  DATA_DT from dtpvto.dim_def_master_ptro_message_pattern where BUSINESS_DATE = DATE'${BUSINESSDATE}' ) a ;