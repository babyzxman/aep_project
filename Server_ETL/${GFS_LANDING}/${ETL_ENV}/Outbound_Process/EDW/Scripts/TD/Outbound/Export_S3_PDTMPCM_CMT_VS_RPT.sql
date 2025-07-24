
ALTER SESSION SET AWSAuth =  '${AWSAUTH}';
 
ALTER SESSION SET AWSEndpoint  = '${AWSENDPOINT}';  
 
EXPORT TO PARQUET(directory='s3://prd-datamart-vertica-outbound-bc/temp_export/${BUSINESS_DATE}/P_OB_S3_PDTMPCM_CMT_VS_RPT_D',
                ifDirExists='append')
   OVER(PARTITION BY DATA_DT)
   AS
    SELECT
    MSISDN,
    ATTEMPTS,
    DATETIME_CALL,
    STATUS,
    DURATION,
    CAMP_CODE
    FROM (
    SELECT
        VoltageSecureProtect(
            CASE
                WHEN MSISDN LIKE '0%' THEN CONCAT('66', SUBSTR(MSISDN, 2))
                WHEN LENGTH(MSISDN) = 9 THEN CONCAT('66', MSISDN)
                ELSE MSISDN
            END USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf'
        ) AS MSISDN,
        ATTEMPTS,
        DATETIME_CALL,
        STATUS,
        DURATION,
        CAMP_CODE,
        TO_CHAR(DATE(CREATE_DATE), 'YYYYMMDD') AS DATA_DT
        from DTPVTA_PRIVATE.PDTMPCM_CMT_VS_REPORT
        WHERE DATE(CREATE_DATE)  =  DATE'${BUSINESS_DATE}'
    ) a ;
