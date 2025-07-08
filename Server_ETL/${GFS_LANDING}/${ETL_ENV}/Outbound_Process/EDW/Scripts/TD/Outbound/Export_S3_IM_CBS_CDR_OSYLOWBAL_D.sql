ALTER SESSION SET AWSAuth =  '${AWSAUTH}'; ALTER SESSION SET AWSEndpoint  = '${AWSENDPOINT}';
EXPORT TO PARQUET(directory='s3://prd-datamart-vertica-outbound-bc/temp_export/${BUSINESS_DATE}/P_OB_S3_IM_CBS_CDR_OSYLOWBAL_D',
                ifDirExists='append')
   OVER(PARTITION BY DATA_DT)
   AS
   SELECT
	file_id,
	file_name,
	original_filename,
	msisdn,
	senddate,
	account_type,
	thresholdx,
	file_date,
	execution_id,
	load_date,
	load_user,
	comp_cd,
	process_name,
	load_date_p,
	file_date_p,
	hour_key_p
  FROM ( SELECT
	file_id,
	file_name,
	original_filename,
	msisdn,
	senddate,
	account_type,
	thresholdx,
	file_date,
	execution_id,
	load_date,
	load_user,
	comp_cd,
	process_name,
	load_date_p,
	file_date_p,
	hour_key_p,
	TO_CHAR(file_date_p ,'YYYYMMDD') as  DATA_DT 
  FROM DTPVTO.DWO_CBS_CDR_OSYLOWBAL 
  WHERE file_date_p  =  DATE'${BUSINESS_DATE}'
  ) a;