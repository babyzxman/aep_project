-- ======================================================================================================================
-- Script Name    : Transform_OLAP_DASH_DASH_DAIL_PERF_PP_AP_001.sql
-- Project        :
-- Area           : Dashboard
-- Source table   : 
-- Target table   : DTPVTA_DASH.DAIL_PERF_PP_AP
--
-- VARIABLE {DB_RUNNING}   -> VERTICA
-- VARIABLE {DB_STAGE}     -> DTPVTT
-- VARIABLE {DB_ODS}       -> DTPVTO
-- VARIABLE {DB_AGG}       -> DTPVTA
-- VARIABLE {DB_TRG}       -> DTPVTC
-- VARIABLE {DB_COMMON}    -> DTPVTC
-- VARIABLE {DB_BASE}      -> DTPVTB
-- VARIABLE {DB_AGG_DASH}  -> DTPVTA_DASH
--
-- Author         : Sunisa N.
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 28-10-2021   Sunisa N.              Create Version 1.0
-- ======================================================================================================================

-----------------------------------------------------------
-- CLEAR DATA --
-----------------------------------------------------------
--DELETE FROM ${DB_AGG_DASH}.DAIL_PERF_PP_AP
--WHERE  DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-2))+1 AND LAST_DAY(DATE '${DATE_DATE}');

SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PP_AP',LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}', -2))+1,DATE '${DATE_DATE}','true');

-----------------------------------------------------------
-- INSERT TO TARGET TABLE
-----------------------------------------------------------
INSERT INTO ${DB_AGG_DASH}.DAIL_PERF_PP_AP
(
       DAY_ID
      ,SIM_TYPE
      ,CHANNEL
      ,SALE_CHANNEL
      ,ZONE_EN    
      ,CLSTR_NM
      ,PROVINCE_EN
      ,AMPHUR_EN
      ,TUMBON_EN
      ,DTR_CD
      ,RTR_CD
      ,FRST_AP_FLAG
      ,FRST_AP_AMNT
      ,AP_FLAG
      ,AP_AMNT
      ,BUSINESS_DATE
      ,EXECUTION_ID
      ,PROCESS_NAME
      ,DW_LAST_UPDATE_TIME
)
SELECT
       AP.AP_DT AS DAY_ID
      ,CASE WHEN GA.SIM_TYPE IN ('Cambodia', 'Myanmar') THEN 'Migrant SIM' 
            WHEN GA.SIM_TYPE IN ('Tourist') THEN 'Tourist SIM' 
       ELSE 'Mass SIM' END AS SIM_TYPE
      ,GA.CHANNEL
      ,GA.SALE_CHANNEL
      ,COALESCE(GA.ZONE_EN ,'unknown') AS ZONE_EN    
      ,COALESCE(GA.CLSTR_NM,'unknown') AS CLSTR_NM
      ,COALESCE(GA.PROVINCE_EN,'unknown') AS PROVINCE_EN
      ,COALESCE(GA.AMPHUR_EN,'unknown') AS AMPHUR_EN
      ,COALESCE(GA.TUMBON_EN,'unknown') AS TUMBON_EN
      ,GA.DTR_CD
      ,GA.RTR_CD
      ,SUM(AP.FRST_AP_FLAG) AS FRST_AP_FLAG
      ,SUM(CASE WHEN AP.FRST_AP_FLAG  = 1 THEN AP.AP_AMNT ELSE 0 END) AS FRST_AP_AMNT
      ,SUM(1) AS AP_FLAG
      ,SUM(AP.AP_AMNT) AS AP_AMNT
      ,DATE'${DATE_DATE}' AS BUSINESS_DATE
      ,'${EXECUTION_ID}' AS EXECUTION_ID
      ,'${PROCESS_NAME}' AS PROCESS_NAME
      ,CURRENT_TIMESTAMP AS DW_LAST_UPDATE_TIME
FROM   ${DB_AGG_DASH}.DAIL_PP_SUBR_AP AS AP
INNER  JOIN ${DB_AGG_DASH}.DAIL_PP_SUBR_GA AS GA
ON     AP.SUBR_ID = GA.SUBR_ID
WHERE  AP.AP_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-2))+1 AND LAST_DAY(DATE '${DATE_DATE}')

GROUP BY 1,2,3,4,5,6,7,8,9,10,11
;

