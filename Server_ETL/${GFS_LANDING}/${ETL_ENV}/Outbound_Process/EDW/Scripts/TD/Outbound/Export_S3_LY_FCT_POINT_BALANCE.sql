--table EDMACS.LY_FCT_POINT_BALANCE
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
EXPORT /*+LABEL (LY_FCT_POINT_BALANCE)*/
        TO PARQUET(directory='s3://prd-datamart-vertica-outbound-bc/ob_datasync/task1/EDMACS/LY_FCT_POINT_BALANCE',ifDirExists='append')
   OVER(PARTITION BY DATA_DT)
   AS 
   select
   AS_OF_DT,CUST_KEY,IDNT_NBR,LOYALTY_CUST_ID,REWARD_SEGMENT,CUST_AGING,TRUEID_MEMBER,POINT_BAL,POINT_IND,YAU_IND,MAU_IND,SOURCE,VC_DATA_DT,VC_LOAD_DT
FROM (select *,TO_CHAR(VC_DATA_DT ,'YYYYMMDD') as  DATA_DT from EDMACS.LY_FCT_POINT_BALANCE where VC_DATA_DT = DATE'${BUSINESSDATE}' ) a ;