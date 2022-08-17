-- ======================================================================================================================
-- Script Name    : Transform_OLAP_FIN_FIN_HOUR_SALE_PROSERM_001.sql
-- Project        :
-- Area           : Profile
-- Source table   : DTPVTT.HOUR_NET_ADD_SUBR
--                : DTPVTA.DIM_SUBR_FRST_USG_CELL_SITE
--                : DTPVTA.MAST_DMS_PRTNR_INFO
--                : DTPVTA.MAST_DMS_PRTNR_HRCY
-- Target table   : DTPVTA.CLSTR_DAIL_NET_ADD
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
-- 15-01-2021   Sunisa N.              Create Version 1.0
-- 27-05-2022   Sunisa N.              Modify add condition EVENT_DATE for tunning
-- 23-07-2022   Watcharin KO.          Change VoltageSecureAccess To SecureAccess
-- 2022-08-17 : Nattawoot K.           Change SecureAccess to VoltageSecureAccess
-- ======================================================================================================================
------------------------------------
-- Get prepaid subscriber
------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_SBSCRPN_PRP
 ON COMMIT PRESERVE ROWS AS
(
SELECT DAY_ID
      ,SBSCRPN_ID
FROM  ${DB_AGG}.HOUR_NET_ADD AS NDD
WHERE DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-1))+1  AND DATE '${DATE_DATE}'
AND   ACCT_TYPE_CD = 0
) SEGMENTED BY HASH (DAY_ID,SBSCRPN_ID) ALL NODES;

INSERT INTO VOL_SBSCRPN_PRP
SELECT 
       HRY.DAY_ID
      ,HRY.SBSCRPN_ID
FROM 
(
SELECT CAST(SUBR.SWON_DTTM AS DATE) AS DAY_ID
    ,(SUBR.CUST_NUMB||public.VoltageSecureProtect(SUBSTRING(public.VoltageSecureAccess(SUBR.SUBR_NUMB USING PARAMETERS format='ALPHANUMERIC', config_dfs_path='/voltagesecure/conf'),3) USING PARAMETERS format='NUMERIC', config_dfs_path='/voltagesecure/conf'))::INT AS SBSCRPN_ID
--      ,(SUBR.CUST_NUMB||${DB_BASE}.SECUREACCESS('Numeric',SUBSTRING(${DB_BASE}.SECUREACCESS('Alphanumeric', SUBR.SUBR_NUMB),3)))::INT AS SBSCRPN_ID
FROM  ${DB_ODS}.STREAM_SWITCH_ON_OFF AS SUBR
WHERE CAST(SUBR.SWON_DTTM AS DATE) = DATE '${DATE_DATE}'
AND   SUBR.EVENT_DATE = DATE '${DATE_DATE}'
AND   SUBR.EVENT_TYPE ='Switch On'
AND   SUBR.TELP_TYPE  = 'P'
LIMIT 1 OVER (PARTITION BY SUBR.CUST_NUMB||SUBR.SUBR_NUMB ORDER BY SUBR.EVENT_DTTM DESC)
) HRY
LEFT  JOIN VOL_SBSCRPN_PRP DLY
ON    HRY.SBSCRPN_ID = DLY.SBSCRPN_ID
WHERE DLY.SBSCRPN_ID IS NULL;

SELECT 'TOTAL GA',COUNT(1) FROM VOL_SBSCRPN_PRP ;
------------------------------------
-- Validate source 
------------------------------------
SELECT CASE WHEN COUNT(*) > 0 THEN THROW_ERROR('ERR: SOURCE HOUR_NET_ADD IS NOT COMPLETE.') END
FROM
(
SELECT GREG_DT_DT
FROM  ${DB_AGG}.GREG_DT
WHERE GREG_DT_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-1))+1  AND DATE '${DATE_DATE}'
AND   GREG_DT_DT NOT IN (
                         SELECT DAY_ID
                         FROM VOL_SBSCRPN_PRP
                         GROUP BY 1
                        )
) VLD;

------------------------------------
-- Get sale proserm
------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_SALE_PROSERM
  ON COMMIT PRESERVE ROWS AS
(
SELECT  REVN.DAY_ID 
       ,REVN.HOUR_ID  
       ,REVN.SBSCRPN_ID
       ,SUM(CAST(ZEROIFNULL(REVN.CHARGE_IN_MAIN_AMNT*100)/107 AS DECIMAL(38,4))) AS REVN_AMNT
       ,SUM(CAST(ZEROIFNULL(REVN.CHARGE_IN_MAIN_AMNT*7)/107 AS DECIMAL(38,4))) AS VAT_AMNT
FROM  ${DB_COMMON}.FINANCE_A_PRE_REVENUE_HOURLY AS REVN
INNER JOIN VOL_SBSCRPN_PRP AS SUBR
ON    REVN.SBSCRPN_ID = SUBR.SBSCRPN_ID
WHERE REVN.DAY_ID =  DATE '${DATE_DATE}'
AND   REVN.SRVC_GRUP IN ('CHARGE','RETURN' )
AND   REVN.SRVC_TYPE IN ('Recurring Subscription' , 'Onetime Subscription' , 'Flexy Subscription','Package Partial Charge')
GROUP BY 1,2,3
) SEGMENTED BY HASH (DAY_ID,HOUR_ID,SBSCRPN_ID) ALL NODES;

SELECT 'TOTAL PROSERM',MAX(HOUR_ID) AS MAX_HOUR_ID ,SUM(REVN_AMNT) AS REVN_AMNT ,SUM(VAT_AMNT) AS VAT_AMNT  FROM VOL_SALE_PROSERM ;

------------------------------------
-- Validate Source
------------------------------------
SELECT  CASE WHEN COUNT(*) = 0 THEN THROW_ERROR('ERR: SOURCE HOURLY IS NOT READY. WAIT FOR PROCESS IFIN_CHRG_A_PRE_REVENUE_HOURLY_<LAST_HOUR> COMPLETED AND RERUN THIS PROCESS.') END
FROM
(
SELECT MAX(HOUR_ID) AS MAX_HOUR_ID  FROM VOL_SALE_PROSERM 
) VLD
WHERE COALESCE(MAX_HOUR_ID,0) >= ${HOUR_KEY} - 3 ;

------------------------------------
-- Validate target
------------------------------------
SELECT CASE WHEN COUNT(*) > 0 THEN THROW_ERROR('ERR: TARGET HOUR_SALE_PROSERM IS NOT READY.') END
FROM
(
SELECT GREG_DT_DT
FROM  ${DB_AGG}.GREG_DT
WHERE GREG_DT_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-1))+1  AND DATE '${DATE_DATE}'-1
AND   GREG_DT_DT NOT IN (
                         SELECT DAY_ID
                         FROM ${DB_AGG}.HOUR_SALE_PROSERM
                         GROUP BY 1
                        )
) VLD;

CREATE LOCAL TEMPORARY TABLE VOL_ACTV_FRST
  ON COMMIT PRESERVE ROWS AS
(
SELECT 
      TGT.SBSCRPN_ID
FROM  ${DB_AGG}.HOUR_SALE_PROSERM AS TGT
INNER JOIN VOL_SALE_PROSERM AS TMP
ON    TGT.SBSCRPN_ID =TMP.SBSCRPN_ID
WHERE TGT.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-1))+1  AND DATE '${DATE_DATE}'-1
GROUP BY 1
) SEGMENTED BY HASH (SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       DAY_ID
      ,HOUR_ID
      ,SBSCRPN_ID
      ,PROSERM_FRST_FLAG
      ,PROSERM_REVN_AMNT
      ,BUSINESS_DATE
)
SELECT 
       TMP.DAY_ID 
      ,TMP.HOUR_ID 
      ,TMP.SBSCRPN_ID
      ,CASE WHEN TGT.SBSCRPN_ID IS NULL AND ROW_NUMBER() OVER(PARTITION BY TMP.SBSCRPN_ID ORDER BY CAST(TO_CHAR(TMP.DAY_ID,'YYYYMMDD')||TMP.HOUR_ID AS INT) ASC) = 1 
            THEN 'Y'
            ELSE 'N'
       END AS FRST_ACTV_FLAG
      ,CAST(TMP.REVN_AMNT AS DECIMAL(38,4)) AS PROSERM_AMNT
      ,CAST('${DATE_DATE}' AS DATE) AS BUSINESS_DATE
FROM  VOL_SALE_PROSERM AS TMP
LEFT  JOIN VOL_ACTV_FRST AS TGT
ON    TMP.SBSCRPN_ID = TGT.SBSCRPN_ID
WHERE TMP.REVN_AMNT > 0 ;

