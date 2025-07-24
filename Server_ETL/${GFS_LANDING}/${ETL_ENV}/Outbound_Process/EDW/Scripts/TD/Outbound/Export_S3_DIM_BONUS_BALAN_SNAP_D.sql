ALTER SESSION SET UseDepotForReads=0; 
ALTER  SESSION SET S3BucketConfig=
'[
    {
        "bucket": "${AWS_BUCKET_VCDM_OB}",
        "endpoint": "${AWSENDPOINT}",
        "protocol": "${AWS_PROTOCOL_VCDM_OB}" ,
        "enableVirtualAddressing": false
    }
]';
ALTER SESSION SET S3BucketCredentials='[
    {
        "bucket": "${AWS_BUCKET_VCDM_OB}",
        "accessKey": "${AWS_ACCESSKEY_VCDM_OB}",
        "secretAccessKey": "${AWS_SECRETKEY_VCDM_OB}"
    }
]';
ALTER  SESSION SET  AWSCAFile = '/home/dbadmin/Admin/cert/ca-bundle';
EXPORT /*+LABEL (DIM_BONUS_BALANCE_SNAP_D)*/
        TO PARQUET(directory='s3://prd-datamart-vertica-outbound-bc/ob_datasync/task1/EDMACS/DIM_BONUS_BALANCE_SNAP_D',ifDirExists='append')
   OVER(PARTITION BY DATA_DT)
   AS SELECT
   PROD_KEY, PROD_SUB_TYPE, MSISDN, ACCT_ID, BAL_KEY, BAL_TYP_NM, BAL_AMT, BAL_UOM, BAL_RATED, BAL_EFF_DT, BAL_END_DT, LAST_BAL_UPD_DT, AS_OF_DT, "SOURCE",SNAP_DT
	FROM (
	SELECT PROD_KEY, PROD_SUB_TYPE, null as MSISDN, ACCT_ID, BAL_KEY, BAL_TYP_NM, BAL_AMT, BAL_UOM, BAL_RATED, BAL_EFF_DT, BAL_END_DT, LAST_BAL_UPD_DT, AS_OF_DT, "SOURCE", SNAP_DT
	,TO_CHAR(DATA_DT,'YYYYMMDD') AS DATA_DT
	FROM EDMACS.DIM_BONUS_BALANCE_SNAP_D
	WHERE DATA_DT = DATE'${BUSINESS_DATE}'
	) aa;