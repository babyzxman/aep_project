ALTER SESSION SET AWSAuth =  '${AWSAUTH}';

ALTER SESSION SET AWSEndpoint  = '${AWSENDPOINT}';   

EXPORT TO PARQUET(directory='s3://prd-datamart-vertica-outbound-bc/temp_export/${BUSINESS_DATE}/P_OB_S3_DIM_SSPND_RSN_D',
                ifDirExists='append')
   OVER(PARTITION BY DATA_DT) AS
   SELECT 
	FROM (SELECT * ,'${BUSINESSDATE}' as  DATA_DT
			FROM DTPVTA.DIM_SSPND_RSN)A ;