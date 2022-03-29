/*#######################################################################
#  Script          :  Transform_OLAP_ERFL_ERFL_DAIL_HOL_SRC_SUM_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DAIL_HOL_SRC_SUM.sql
#  Team            :  BI
#  Developer       :  .
#  SA              :  
#  Description     :  E-Refill
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.DAIL_HOL_SRC_SUM
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		.	         		  25-01-2021	   Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
/*
-- Set in Pre Validate
MSG="CHECK DATA AVAILABLE IN ${DB_ODS}.DWO_ER_TRANSACTION (${DATA_DATE})"
SELECT TOP 10 * 
FROM  ${DB_ODS}.DWO_ER_TRANSACTION 
WHERE FILE_DATE = DATE'${DATA_DATE}';*/
--------------------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.VOL_DAIL_HOL_SRC_SUM;
CREATE TABLE ${DB_STAGE}.VOL_DAIL_HOL_SRC_SUM AS 
SELECT HOL.FILE_DATE AS DAY_ID
      ,CAST(COALESCE(STV.TRX_TIME, HOL.TRX_TIME) AS DATE) AS TRNS_DATE
      ,UPPER(COALESCE(STV.TRX_TYPE, HOL.TRX_TYPE)) AS TRX_TYPE
      ,UPPER(COALESCE(STV.FROM_TYPE, HOL.FROM_TYPE)) AS FROM_TYPE
      ,UPPER(COALESCE(STV.TO_TYPE, HOL.TO_TYPE)) AS TO_TYPE 
      ,COALESCE(STV.ORIG_CCUNAME, HOL.ORIG_CCUNAME) AS ORIG_CCUNAME 
      ,COUNT(*) AS NCNT
      ,SUM(CASE WHEN COALESCE(STV.TRX_TYPE,HOL.TRX_TYPE) IN ('rtr_topup') THEN COALESCE(STV.TOPUP_PRCE_SELL, HOL.TOPUP_PRCE_SELL)
                WHEN COALESCE(STV.TRX_TYPE,HOL.TRX_TYPE) IN ('withdraw') THEN COALESCE(STV.PRCE_SELL, HOL.PRCE_SELL)                  
                WHEN COALESCE(STV.TRX_TYPE,HOL.TRX_TYPE) IN ('topup_rectify','dtac_rectify') THEN COALESCE(STV.TOPUP_PRCE_SELL, HOL.TOPUP_PRCE_SELL) * (-1)
                WHEN COALESCE(STV.TRX_TYPE,HOL.TRX_TYPE) IN ('withdraw_rectify') THEN COALESCE(STV.PRCE_SELL, HOL.PRCE_SELL) * (-1)
                WHEN COALESCE(STV.TRX_TYPE,HOL.TRX_TYPE) IN ('transfer_rectify') THEN COALESCE(STV.AMOUNT, HOL.AMOUNT) * (-1)
                ELSE COALESCE(STV.AMOUNT, HOL.AMOUNT) END) AS AMNT
FROM  (SELECT * FROM ${DB_ODS}.DWO_ER_TRANSACTION WHERE FILE_DATE = DATE'${DATE_DATE}' ) AS HOL
LEFT  JOIN (SELECT * FROM ${DB_ODS}.DWO_ER_RECTIFY WHERE FILE_DATE = DATE'${DATE_DATE}' ) AS STV
ON    HOL.TRANSID = STV.TRANSID
AND   STV.TRX_TYPE = 'withdraw_rectify'
GROUP BY 1,2,3,4,5,6
;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(      DAY_ID
      ,TRNS_DATE  
      ,TRX_TYPE   
      ,FROM_TYPE  
      ,TO_TYPE  
      ,ORIG_CCUNAME  
      ,NCNT
      ,AMNT
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,BUSINESS_DATE
)
SELECT DAY_ID
      ,TRNS_DATE  
      ,TRX_TYPE   
      ,FROM_TYPE  
      ,TO_TYPE   
      ,ORIG_CCUNAME 
      ,NCNT
      ,AMNT
      ,'${DATE_DATE} 00:00:00':: TIMESTAMP AS REC_START_DT
      ,'9999-12-31 23:59:59'::TIMESTAMP AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,DATE'${DATE_DATE}' AS BUSINESS_DATE
FROM  ${DB_STAGE}.VOL_DAIL_HOL_SRC_SUM;


DROP TABLE IF EXISTS ${DB_STAGE}.VOL_DAIL_HOL_SRC_SUM;
