-- ======================================================================================================================
-- Script Name    : Transform_OLAP_FIN_FIN_DAIL_DIGITAL_PROD_USER_001.sql
-- Project        :
-- Area           : Finance
-- Source table   :
-- Target table   : DTPVTA.DAIL_DIGITAL_PROD_USER
--
-- VARIABLE {DB_RUNNING} -> VERTICA
-- VARIABLE {DB_STAGE}   -> DTPVTT
-- VARIABLE {DB_ODS}     -> DTPVTO
-- VARIABLE {DB_AGG}     -> DTPVTA
-- VARIABLE {DB_TRG}     -> DTPVTC
-- VARIABLE {DB_COMMON}  -> DTPVTC
-- VARIABLE {DB_BASE}    -> DTPVTB
--
-- Author         : Sunisa N.
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 24/07/2022   Sunisa N.              Create Version 1.0
--======================================================================================================================

SELECT 
      ,'${DATE_DATE}'::DATE AS DAY_ID
      ,DDP.DIGITAL_PROD  
      ,'ALL' AS CUST_GRP
      ,'ALL' AS USER_TYPE
      ,'ALL' AS DIGITAL_PRTNR_NM
      ,'Paying user' AS REPORT_CAT
      ,COUNT(DISTINCT 
	   CASE WHEN DDP.DAY_ID = DATE '${DATE_DATE}'
	        THEN CASE WHEN DDP.DIGITAL_PROD = 'Gaming Nation'        THEN DDP.USER_ID
                      WHEN DDP.DIGITAL_PROD NOT IN ('Gaming Nation') THEN DDP.SBSCRPN_ID
                 END
       END) AS USER_CNT
      ,COUNT(DISTINCT 
	   CASE WHEN DDP.DIGITAL_PROD = 'Gaming Nation'        THEN DDP.USER_ID
            WHEN DDP.DIGITAL_PROD NOT IN ('Gaming Nation') THEN DDP.SBSCRPN_ID
       END) AS USER_CNT_MTD
FROM  ${DB_AGG}.DAIL_DIGITAL_PROD AS DDP
WHERE DDP.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-1))+1 AND DATE '${DATE_DATE}'
AND   DDP.CHRG_SUCCESS_TXN_CNT > 0
AND   DDP.DIGITAL_PROD IN ('DOB','Gaming Nation')
GROUP BY 1,2,3,4,5,6

UNION ALL

SELECT 
      ,'${DATE_DATE}'::DATE AS DAY_ID
      ,DDP.DIGITAL_PROD 
      ,DDP.ACCT_TYPE_NM AS CUST_GRP
      ,'ALL' AS USER_TYPE
      ,'ALL' AS DIGITAL_PRTNR_NM
      ,'Paying user' AS REPORT_CAT
      ,COUNT(DISTINCT 
	   CASE WHEN DDP.DAY_ID = DATE '${DATE_DATE}'
	        THEN CASE WHEN DDP.DIGITAL_PROD = 'Gaming Nation'        THEN DDP.USER_ID
                      WHEN DDP.DIGITAL_PROD NOT IN ('Gaming Nation') THEN DDP.SBSCRPN_ID
                 END
       END) AS USER_CNT
      ,COUNT(DISTINCT 
	   CASE WHEN DDP.DIGITAL_PROD = 'Gaming Nation'        THEN DDP.USER_ID
            WHEN DDP.DIGITAL_PROD NOT IN ('Gaming Nation') THEN DDP.SBSCRPN_ID
       END) AS USER_CNT_MTD

FROM  ${DB_AGG}.DAIL_DIGITAL_PROD AS DDP
WHERE DDP.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-1))+1 AND DATE '${DATE_DATE}'
AND   DDP.CHRG_SUCCESS_TXN_CNT > 0
AND   DDP.DIGITAL_PROD IN ('DOB','Gaming Nation')
GROUP BY 1,2,3,4,5,6

UNION ALL

SELECT 
      ,'${DATE_DATE}'::DATE AS DAY_ID
      ,DDP.DIGITAL_PROD  
      ,'ALL' AS CUST_GRP
      ,DDP.USER_TYPE
      ,'ALL' AS DIGITAL_PRTNR_NM
      ,'Paying user' AS REPORT_CAT
      ,COUNT(DISTINCT 
	   CASE WHEN DDP.DAY_ID = DATE '${DATE_DATE}'
	        THEN CASE WHEN DDP.DIGITAL_PROD = 'Gaming Nation'        THEN DDP.USER_ID
                      WHEN DDP.DIGITAL_PROD NOT IN ('Gaming Nation') THEN DDP.SBSCRPN_ID
                 END
       END) AS USER_CNT
      ,COUNT(DISTINCT 
	   CASE WHEN DDP.DIGITAL_PROD = 'Gaming Nation'        THEN DDP.USER_ID
            WHEN DDP.DIGITAL_PROD NOT IN ('Gaming Nation') THEN DDP.SBSCRPN_ID
       END) AS USER_CNT_MTD
FROM  ${DB_AGG}.DAIL_DIGITAL_PROD AS DDP
WHERE DDP.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-1))+1 AND DATE '${DATE_DATE}'
AND   DDP.CHRG_SUCCESS_TXN_CNT > 0
AND   DDP.DIGITAL_PROD IN ('DOB')
GROUP BY 1,2,3,4,5,6

UNION ALL

SELECT 
      ,'${DATE_DATE}'::DATE AS DAY_ID
      ,DDP.DIGITAL_PROD  
      ,'ALL' AS CUST_GRP
      ,'ALL' AS USER_TYPE
      ,DDP.DIGITAL_PRTNR_NM
      ,'Paying user' AS REPORT_CAT
      ,COUNT(DISTINCT 
	   CASE WHEN DDP.DAY_ID = DATE '${DATE_DATE}'
	        THEN CASE WHEN DDP.DIGITAL_PROD = 'Gaming Nation'        THEN DDP.USER_ID
                      WHEN DDP.DIGITAL_PROD NOT IN ('Gaming Nation') THEN DDP.SBSCRPN_ID
                 END
       END) AS USER_CNT
      ,COUNT(DISTINCT 
	   CASE WHEN DDP.DIGITAL_PROD = 'Gaming Nation'        THEN DDP.USER_ID
            WHEN DDP.DIGITAL_PROD NOT IN ('Gaming Nation') THEN DDP.SBSCRPN_ID
       END) AS USER_CNT_MTD
FROM  ${DB_AGG}.DAIL_DIGITAL_PROD AS DDP
WHERE DDP.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-1))+1 AND DATE '${DATE_DATE}'
AND   DDP.CHRG_SUCCESS_TXN_CNT > 0
AND   DDP.DIGITAL_PROD IN ('DOB')
GROUP BY 1,2,3,4,5,6

UNION ALL

SELECT 
      ,'${DATE_DATE}'::DATE AS DAY_ID
      ,DDP.DIGITAL_PROD  
      ,DDP.ACCT_TYPE_NM AS CUST_GRP
      ,DDP.USER_TYPE
      ,'ALL' AS DIGITAL_PRTNR_NM
      ,'Paying user' AS REPORT_CAT
      ,COUNT(DISTINCT 
	   CASE WHEN DDP.DAY_ID = DATE '${DATE_DATE}'
	        THEN CASE WHEN DDP.DIGITAL_PROD = 'Gaming Nation'        THEN DDP.USER_ID
                      WHEN DDP.DIGITAL_PROD NOT IN ('Gaming Nation') THEN DDP.SBSCRPN_ID
                 END
       END) AS USER_CNT
      ,COUNT(DISTINCT 
	   CASE WHEN DDP.DIGITAL_PROD = 'Gaming Nation'        THEN DDP.USER_ID
            WHEN DDP.DIGITAL_PROD NOT IN ('Gaming Nation') THEN DDP.SBSCRPN_ID
       END) AS USER_CNT_MTD
FROM  ${DB_AGG}.DAIL_DIGITAL_PROD AS DDP
WHERE DDP.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-1))+1 AND DATE '${DATE_DATE}'
AND   DDP.CHRG_SUCCESS_TXN_CNT > 0
AND   DDP.DIGITAL_PROD IN ('DOB')
GROUP BY 1,2,3,4,5,6

UNION ALL

------------------------------------------
-- External churn
------------------------------------------
SELECT 
      ,'${DATE_DATE}'::DATE AS DAY_ID
      ,'DOB' AS DIGITAL_PROD  
      ,'ALL' AS CUST_GRP
      ,'ALL' AS USER_TYPE
      ,'ALL' AS DIGITAL_PRTNR_NM
      ,'External churn' AS REPORT_CAT
      ,COUNT(DISTINCT CASE WHEN ACTY.DAY_ID = DATE '${DATE_DATE}' THEN ACTY.SBSCRPN_ID END) AS USER_CNT
      ,COUNT(DISTINCT ACTY.SBSCRPN_ID) AS USER_CNT_MTD
FROM  ${DB_AGG}.SNP_DAIL_DIGITAL_PROD_ACTY AS ACTY
WHERE ACTY.DAY_ID = DATE '${DATE_DATE}'
AND   ACTY.DOB_LATEST_ACTY_DT BETWEEN BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-12))+1 AND DATE '${DATE_DATE}'
AND   ACTY.SWTCH_OFF_DTTM BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-1))+1 AND DATE '${DATE_DATE}'
AND   ACTY.SWTCH_OFF_RSN_ANLS_GRP_NM = 'CHURN'
GROUP BY 1,2,3,4,5,6

UNION ALL

------------------------------------------
-- Silent user
------------------------------------------
SELECT 
      ,'${DATE_DATE}'::DATE AS DAY_ID
      ,'DOB' AS DIGITAL_PROD  
      ,'ALL' AS CUST_GRP
      ,'ALL' AS USER_TYPE
      ,'ALL' AS DIGITAL_PRTNR_NM
      ,'Silent user' AS REPORT_CAT 
      ,COUNT(DISTINCT CASE WHEN ACTY.DAY_ID = DATE '${DATE_DATE}' THEN ACTY.SBSCRPN_ID END) AS USER_CNT
      ,COUNT(DISTINCT ACTY.SBSCRPN_ID) AS USER_CNT_MTD
FROM  ${DB_AGG}.SNP_DAIL_DIGITAL_PROD_ACTY AS ACTY
WHERE ACTY.DAY_ID = DATE '${DATE_DATE}'
AND   ACTY.DOB_USER_TYPE = 'Silent'
GROUP BY 1,2,3,4,5,6
;

-----------------------------------------------------------
-- INSERT DATA --
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       DAY_ID
      ,DIGITAL_PROD
      ,CUST_GRP
      ,USER_TYPE
      ,DIGITAL_PRTNR_NM
      ,REPORT_CAT
      ,USER_CNT
      ,USER_CNT_MTD
      ,BUSINESS_DATE
      --,EXECUTION_ID
      --,PROCESS_NAME
      --,DW_LAST_UPDATE_TIME

)
SELECT 
       DAY_ID
      ,DIGITAL_PROD
      ,CUST_GRP
      ,USER_TYPE
      ,DIGITAL_PRTNR_NM
      ,REPORT_CAT
      ,USER_CNT
      ,USER_CNT_MTD
      ,'${DATE_DATE}' AS BUSINESS_DATE

