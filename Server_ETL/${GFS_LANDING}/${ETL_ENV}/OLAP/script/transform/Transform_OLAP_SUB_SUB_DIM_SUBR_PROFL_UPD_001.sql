/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_DIM_SUBR_PROFL_UPD_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_DIM_SUBR_PROFL_UPD
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  Jenjira Leacha
#  Description     :  Subscription Profile Daily
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.DIM_SUBR_PROFL_UPD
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
#  1.0	    Kanokwan R.	        2021-03-09	   Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

-- TEMP_SNP_DAIL_ACTY
CREATE LOCAL TEMPORARY TABLE TEMP_SNP_DAIL_ACTY ON COMMIT PRESERVE ROWS AS 
SELECT SUBR_ID
    ,MIN(CASE WHEN DATA_ACTV_FLG = 'Y' THEN DT ELSE NULL END) AS XDATA_FIRST_ACTV_DT
    ,MIN(CASE WHEN SMS_ACTV_FLG = 'Y' THEN DT ELSE NULL END) AS XSMS_FIRST_ACTV_DT
    ,MIN(CASE WHEN MMS_ACTV_FLG = 'Y' THEN DT ELSE NULL END) AS XMMS_FIRST_ACTV_DT
FROM   ${DB_AGG}.SNP_DAIL_ACTY
WHERE (DATA_ACTV_FLG = 'Y' OR SMS_ACTV_FLG = 'Y' OR MMS_ACTV_FLG = 'Y')
AND DT BETWEEN DATE '${DATE_DATE}' - 1 AND DATE '${DATE_DATE}'
GROUP  BY 1 ;      
             
-- Temp join sub
CREATE LOCAL TEMPORARY TABLE TEMP_SNP_DAIL_ACTY_FLAG ON COMMIT PRESERVE ROWS AS 
SELECT TGT.SUBR_ID
,CASE WHEN COALESCE(DATA_FIRST_ACTV_DT,CAST('9999-12-31 23:59:59' AS TIMESTAMP(0))) > STG.xDATA_FIRST_ACTV_DT THEN STG.xDATA_FIRST_ACTV_DT 
      ELSE TGT.DATA_FIRST_ACTV_DT 
 END AS DATA_FIRST_ACTV_DT
,CASE WHEN COALESCE(SMS_FIRST_ACTV_DT ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(0))) > STG.xSMS_FIRST_ACTV_DT THEN STG.xSMS_FIRST_ACTV_DT  
      ELSE TGT.SMS_FIRST_ACTV_DT 
 END AS SMS_FIRST_ACTV_DT
,CASE WHEN COALESCE(MMS_FIRST_ACTV_DT ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(0))) > STG.xMMS_FIRST_ACTV_DT THEN STG.xMMS_FIRST_ACTV_DT  
      ELSE TGT.MMS_FIRST_ACTV_DT 
 END AS MMS_FIRST_ACTV_DT

FROM ${DB_AGG}.DIM_SUBR_PROFL AS TGT

INNER JOIN TEMP_SNP_DAIL_ACTY AS STG
ON    STG.SUBR_ID = TGT.SUBR_ID

WHERE (COALESCE(TGT.DATA_FIRST_ACTV_DT,CAST('9999-12-31 23:59:59' AS TIMESTAMP(0))) > STG.xDATA_FIRST_ACTV_DT
OR    COALESCE(TGT.SMS_FIRST_ACTV_DT ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(0))) > STG.xSMS_FIRST_ACTV_DT
OR    COALESCE(TGT.MMS_FIRST_ACTV_DT ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(0))) > STG.xMMS_FIRST_ACTV_DT )
;

-- UPDATE
UPDATE DTPVTA.DIM_SUBR_PROFL
SET    DATA_FIRST_ACTV_DT = STG.DATA_FIRST_ACTV_DT
      ,SMS_FIRST_ACTV_DT  = STG.SMS_FIRST_ACTV_DT
      ,MMS_FIRST_ACTV_DT  = STG.MMS_FIRST_ACTV_DT
FROM   TEMP_SNP_DAIL_ACTY_FLAG AS STG
WHERE  ${DB_AGG}.DIM_SUBR_PROFL.SUBR_ID = STG.SUBR_ID;