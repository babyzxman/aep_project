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
EXPORT TO PARQUET(directory='s3://prd-datamart-vertica-outbound-bc/ob_datasync/task1/EDMACS/PF_AGG_SUBS_BB_M',
                ifDirExists='append')
   OVER(PARTITION BY DATA_MTH)
   AS
   SELECT
	    SUBS_MTH,
        PROD_KEY,
        CUST_BAGG_KEY,
        ACTV_IND,
        CUR_SUBS_STAT_KEY,
        SUBS_STAT_CD,
        PROD_STAT,
        STAT_DESC,
        CCBS_ACCT_NBR,
        PROD_ID,
        ASSET_NBR,
        PROD_TYPE_CD,
        PROD_GRP,
        SUBS_ACTV_DAY,
        SUBS_FIRST_ACTV_DAY,
        COMPANY_CD,
        KPI_FLAG,
        BU_SUB_CHNL_CD,
        TDS_SUB_CHNL_CD,
        FIRST_TDS_SUB_CHNL_CD,
        PARTNER_CD,
        SUBS_CCAATT_CD,
        PARTNER_CCAATT_CD,
        SRVC_CD,
        MKT_CD,
        CUR_PP_NM,
        SCAB_CD,
        LATITUDE,
        LONGITUDE,
        BLOCK_ID,
        DPD,
        CUST_SIZE,
        ACCT_TYPE_KEY,
        "SOURCE",
        VC_LOAD_DT
  FROM ( SELECT
        SUBS_MTH,
        PROD_KEY,
        CUST_BAGG_KEY,
        ACTV_IND,
        CUR_SUBS_STAT_KEY,
        SUBS_STAT_CD,
        PROD_STAT,
        STAT_DESC,
        CCBS_ACCT_NBR,
        null as PROD_ID,
        null as ASSET_NBR,
        PROD_TYPE_CD,
        PROD_GRP,
        SUBS_ACTV_DAY,
        SUBS_FIRST_ACTV_DAY,
        COMPANY_CD,
        KPI_FLAG,
        BU_SUB_CHNL_CD,
        TDS_SUB_CHNL_CD,
        FIRST_TDS_SUB_CHNL_CD,
        PARTNER_CD,
        SUBS_CCAATT_CD,
        PARTNER_CCAATT_CD,
        SRVC_CD,
        MKT_CD,
        CUR_PP_NM,
        SCAB_CD,
        LATITUDE,
        LONGITUDE,
        BLOCK_ID,
        DPD,
        CUST_SIZE,
        ACCT_TYPE_KEY,
        "SOURCE",
        VC_LOAD_DT,
        cast(VC_DATA_DT as varchar) as DATA_MTH
    FROM EDMACS.PF_AGG_SUBS_BB_M 
    WHERE  VC_DATA_DT = TO_CHAR(DATE'${BUSINESS_DATE}','YYYYMM')
  ) a;