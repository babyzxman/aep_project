/* #######################################################################
#  Project       :  DTAC - AEP
#  Script        :  Transform_OLAP_IIC_IC_CALLER_ABNORMAL_MSISDN_001.sql
#  Team          :  BI
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Impala for Preparing T3
#  Target Table  :  DTPHTC.IC_CALLER_ABNORMAL_MSISDN
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Kanokwan R.           2023-05-05         Initial Version
#  2.0       Naruebej H.           2024-05-15         dash_fb_mktshare_locn Project
######################################################################## */

SET MEM_LIMIT=10gb;

------------STEP 1 CREATE TEMP TABLE : TEMP_IC_CALLER_ABNORMAL
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_IC_CALLER_ABNORMAL;

CREATE TABLE ${DB_STAGE}.TEMP_IC_CALLER_ABNORMAL AS (
SELECT NAIU.ORIGNG_SRVC_NUM_VAL AS MSISDN
      ,COUNT(DISTINCT NAIU.TRMNTNG_NMBR) AS CNT_B_MSISDN
	  
FROM  ${DB_COMMON}.IC_USAGE_DAILY NAIU
INNER JOIN DTPV2HTB.NTWK  NTWK
ON NAIU.TRNST_INTRCONN_NTWK_CD = NTWK.NTWK_CD

INNER JOIN DTPV2HTB.NTWK AS CO
ON NAIU.ORIGNG_NTWK_CD = CO.NTWK_CD

LEFT  JOIN DTPV2HTB.NTWK AS CI
ON NAIU.TRMNG_OPTR_ID = CI.NTWK_CD

WHERE NAIU.SRVC_TYPE_CD = 0    /*Voice*/
AND   NAIU.NTWK_ACTY_START_DT = DATE_ADD(CAST('${DATE_DATE}' AS TIMESTAMP), INTERVAL -1 DAY)
AND   NOT(NTWK.NTWK_SRC_CD = '0041' AND NAIU.ACCT_ID IS NULL)
AND   NOT((CO.NTWK_SRC_CD = '0099' AND CI.NTWK_SRC_CD = '0099')
          OR (CO.NTWK_SRC_CD = '0099' AND CI.NTWK_SRC_CD = '0041')
          OR (CO.NTWK_SRC_CD = '0041' AND CI.NTWK_SRC_CD = '0099')
          OR (CO.NTWK_SRC_CD = '0041' AND CI.NTWK_SRC_CD = '0041')) /*'0099' DTAC, '0041' DTN(Domestic), '0048' DTNFIXED */
AND   CO.NTWK_SRC_CD IN ('0001','0004','0042','0041','0099','0002','0012','0043')
AND   NAIU.SBSCRPN_ID IS NOT NULL  /*Defect NAIU.SBSCRPN_ID is not correct*/
AND   NAIU.ORIGNG_SRVC_NUM_VAL NOT IN (SELECT MSISDN FROM DTPV2HTB.EXCLUDE_IC_MSISDN)
AND   NAIU.TRMNTNG_NMBR NOT IN (SELECT MSISDN FROM DTPV2HTB.EXCLUDE_IC_MSISDN)
/* Exclude call from INN and some mobile numbers */
AND   NOT(NAIU.INCMNG_OUTGNG_IND = 'Outgoing' AND NAIU.ACCT_ID = 683596439)
GROUP BY 1
HAVING COUNT(DISTINCT NAIU.TRMNTNG_NMBR) >= 100
) ;

REFRESH ${DB_STAGE}.TEMP_IC_CALLER_ABNORMAL;

alter table ${DB_COMMON}.ic_caller_abnormal_msisdn drop if exists partition (business_date='${DATE_DATE}');

REFRESH ${DB_COMMON}.ic_caller_abnormal_msisdn;

------------STEP 2 INSERT INTO TARGET TABLE : IC_CALLER_ABNORMAL_MSISDN
INSERT INTO ${DB_COMMON}.ic_caller_abnormal_msisdn
(      MSISDN
      ,START_DATE
      ,END_DATE
      ,BUSINESS_DATE
      ,PROCESS_NAME 
      ,EXECUTION_ID 
      ,DW_LAST_UPDATE_TIME 
)
SELECT A.MSISDN
      ,Cast(DATE_ADD(CAST('${DATE_DATE}' AS DATE), INTERVAL -1 DAY) AS string) AS START_DATE
      ,'9999-12-31' AS END_DATE
      ,CAST('${DATE_DATE}' AS VARCHAR(10)) AS BUSINESS_DATE
      ,CAST('IIC_IC_CALLER_ABNORMAL_MSISDN'  AS VARCHAR(600)) AS PROCESS_NAME 
      ,CAST('${EXECUTION_ID}' AS BIGINT) AS EXECUTION_ID 
      ,CURRENT_TIMESTAMP() AS DW_LAST_UPDATE_TIME 
	  
FROM  ${DB_STAGE}.TEMP_IC_CALLER_ABNORMAL A
LEFT  JOIN ${DB_COMMON}.IC_CALLER_ABNORMAL_MSISDN B
ON    A.MSISDN = B.MSISDN
WHERE B.MSISDN IS NULL;