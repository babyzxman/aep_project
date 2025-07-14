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
EXPORT /*+LABEL (DIM_PROFILE_ACCT)*/
        TO PARQUET(directory='s3://prd-datamart-vertica-outbound-bc/ob_datasync/task1/EDMACS/DIM_PROFILE_ACCT',ifDirExists='append')
   OVER(PARTITION BY DATA_DT)
   AS
   select 
         CUST_ACCT_KEY
        ,LAST_INV_MTH
        ,CUST_ACCT_TYPE_KEY        ,CUST_SUB_CTGRY
        ,CUST_SUB_CTGRY_DESC        ,COMPANY_GRP
        ,ACCT_PRIORITY        ,ACCT_NBR
        ,ACCT_TYPE        ,ACCT_SUB_TYPE        ,ACCT_OPEN_DT
        ,VIP_FLAG
        ,FIRST_OVERDUE_DT        ,CUR_BILL_CYCLE
        ,REMAINING_DAY_BEFORE_END_BILL
        ,PAY_OVERDUE        ,OVERDUE_1M_FLAG        ,OVERDUE_2M_FLAG        ,OVERDUE_3M_FLAG
        ,NAD_1M_FLAG        ,NAD_2M_FLAG        ,NAD_3M_FLAG
        ,AR_BAL        ,DCB_AR_BAL
        ,MOST_PMNT_MTHD        ,MOST_PMNT_CHNL        ,LAST_PMNT_MTHD
        ,LAST_PMNT_CHNL        ,CREDIT_LIMIT
        ,BILL_LANG        ,BILL_CCAATT_CD
        ,BILL_PRVNC_KEY        ,BILL_TDS_GMD        ,BILL_TDS_RGM
        ,BILL_TDS_PRVNC        ,BILL_TDS_DSTRCT
        ,BILL_TDS_SUB_DSTRCT        ,BILL_HOP_NM
        ,SOURCE  ,SNAP_DT       
   from (
    SELECT
        CUST_ACCT_KEY
        ,LAST_INV_MTH
        ,CUST_ACCT_TYPE_KEY        ,CUST_SUB_CTGRY
        ,CUST_SUB_CTGRY_DESC        ,COMPANY_GRP
        ,ACCT_PRIORITY        ,ACCT_NBR
        ,ACCT_TYPE        ,ACCT_SUB_TYPE        ,ACCT_OPEN_DT
        ,VIP_FLAG
        ,FIRST_OVERDUE_DT        ,CUR_BILL_CYCLE
        ,REMAINING_DAY_BEFORE_END_BILL
        ,PAY_OVERDUE        ,OVERDUE_1M_FLAG        ,OVERDUE_2M_FLAG        ,OVERDUE_3M_FLAG
        ,NAD_1M_FLAG        ,NAD_2M_FLAG        ,NAD_3M_FLAG
        ,AR_BAL        ,DCB_AR_BAL
        ,MOST_PMNT_MTHD        ,MOST_PMNT_CHNL        ,LAST_PMNT_MTHD
        ,LAST_PMNT_CHNL        ,CREDIT_LIMIT
        ,BILL_LANG        ,BILL_CCAATT_CD
        ,BILL_PRVNC_KEY        ,BILL_TDS_GMD        ,BILL_TDS_RGM
        ,BILL_TDS_PRVNC        ,BILL_TDS_DSTRCT
        ,BILL_TDS_SUB_DSTRCT        ,BILL_HOP_NM
        ,SOURCE        ,SNAP_DT       
        ,TO_CHAR(SNAP_DT ,'YYYYMMDD') as  DATA_DT from EDMACS.DIM_PROFILE_ACCT where SNAP_DT = DATE'${BUSINESSDATE}' ) a ;