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
EXPORT /*+LABEL (DIM_PROFILE_CUST)*/
        TO PARQUET(directory='s3://prd-datamart-vertica-outbound-bc/ob_datasync/task1/EDMACS/DIM_PROFILE_CUST',ifDirExists='append')
   OVER(PARTITION BY DATA_DT)
   AS
    SELECT 
    	CUST_KEY        ,CUST_TYPE_CD
        ,CUST_TYPE_DSCR        ,CUST_ID
        ,CUST_NBR        ,TITLE
        ,FULL_NAME        ,IDNT_NBR
        ,IDNT_NBR_FLAG        ,IDNT_NBR_TYPE
        ,BIRTH_DT        ,AGE
        ,VALID_AGE_FLAG        ,CUST_AGE_GRP
        ,TOL_FLAG        ,TVS_FLAG        ,TOTAL_NO_TOL
        ,TOTAL_NO_TVS        ,TOTAL_NO_PREPAID        ,TOTAL_NO_POSTPAID
        ,REWARD_SEGMENT        ,BLACKLIST_FLAG        ,BLACKLIST_TYPE        ,CUST_CTGRY
        ,CUST_CTGRY_DESC        ,CUST_SEGMENT
        ,GENDER        ,REMAIN_VALUE        ,REMAIN_UOM
        ,REMAIN_GRP        ,REDEEM_VALUE        ,REDEEM_GRP
        ,REDEEM_VALUE_30D        ,REDEEM_GRP_30D        ,REDEEM_VALUE_60D        ,REDEEM_GRP_60D        ,REDEEM_VALUE_90D        ,REDEEM_GRP_90D
        ,REDEEM_UOM        ,CONTACT_POLICY
        ,HAPPINESS_SCORE        ,SOURCE
        ,SNAP_DT      
    FROM (
    SELECT
         CUST_KEY        ,CUST_TYPE_CD
        ,CUST_TYPE_DSCR        ,CUST_ID
        ,CUST_NBR        ,TITLE
        ,null as FULL_NAME        ,null as IDNT_NBR
        ,IDNT_NBR_FLAG        ,IDNT_NBR_TYPE
        ,BIRTH_DT        ,AGE
        ,VALID_AGE_FLAG        ,CUST_AGE_GRP
        ,TOL_FLAG        ,TVS_FLAG        ,TOTAL_NO_TOL
        ,TOTAL_NO_TVS        ,TOTAL_NO_PREPAID        ,TOTAL_NO_POSTPAID
        ,REWARD_SEGMENT        ,BLACKLIST_FLAG        ,BLACKLIST_TYPE        ,CUST_CTGRY
        ,CUST_CTGRY_DESC        ,CUST_SEGMENT
        ,GENDER        ,REMAIN_VALUE        ,REMAIN_UOM
        ,REMAIN_GRP        ,REDEEM_VALUE        ,REDEEM_GRP
        ,REDEEM_VALUE_30D        ,REDEEM_GRP_30D        ,REDEEM_VALUE_60D        ,REDEEM_GRP_60D        ,REDEEM_VALUE_90D        ,REDEEM_GRP_90D
        ,REDEEM_UOM        ,CONTACT_POLICY
        ,HAPPINESS_SCORE        ,SOURCE
        ,SNAP_DT        ,TO_CHAR(SNAP_DT ,'YYYYMMDD') as  DATA_DT from EDMACS.DIM_PROFILE_CUST where SNAP_DT = DATE'${BUSINESSDATE}' ) a ;