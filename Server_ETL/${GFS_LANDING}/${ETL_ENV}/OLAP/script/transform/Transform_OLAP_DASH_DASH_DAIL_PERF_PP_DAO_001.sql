-- ======================================================================================================================
-- Script Name    : Transform_OLAP_DASH_DASH_DAIL_PERF_PP_DAO_001.sql
-- Project        :
-- Area           : Dashboard
-- Source table   : 
-- Target table   : DTPVTA_DASH.DAIL_PERF_PP_DAO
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

------------------------------------------------------------------------------------------
-- PREPAID GA
------------------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TEMP_PP_SALE_DAO ON COMMIT PRESERVE ROWS AS 
(
SELECT
      SWON_DT AS DAY_ID
     ,CHANNEL
     ,SALE_CHANNEL
     ,COALESCE(ZONE_EN ,'unknown') AS ZONE_EN    
     ,COALESCE(CLSTR_NM, 'unknown') AS CLSTR_NM
     ,COALESCE(PROVINCE_EN , 'unknown') AS PROVINCE_EN
     ,COALESCE(AMPHUR_EN , 'unknown') AS AMPHUR_EN
     ,COALESCE(TUMBON_EN , 'unknown') AS TUMBON_EN
     ,DTR_CD
     ,RTR_CD
     ,SUM(1) AS GROSSADD
     ,SUM(COALESCE(GA.AP1D_ANYPRC_FLAG, 0)) AS AP1D_FLAG
     ,SUM(CASE WHEN GA.SIM_TYPE NOT IN ('Tourist') THEN COALESCE(GA.AP1D_ANYPRC_FLAG, 0) END)  AS AP1D_ANYPRC_EXCL_TOURIST
FROM  ${DB_AGG_DASH}.DAIL_PP_SUBR_GA AS GA
WHERE SWON_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-2))+1 AND LAST_DAY(DATE '${DATE_DATE}')
AND   CHANNEL = 'Retail Sales'
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
) SEGMENTED BY HASH(RTR_CD ,DAY_ID) ALL NODES
;

------------------------------------------------------------------------------------------
-- UNIQ RTRT
------------------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TEMP_PP_SALE_UXO ON COMMIT PRESERVE ROWS AS 
(
SELECT
      DAY_ID
     ,CHANNEL
     ,RTR_CD
     ,SUM(GROSSADD) OVER (PARTITION BY TO_CHAR(DAY_ID,'YYYYYMM'),RTR_CD ORDER BY DAY_ID ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS PREV_UAO
     ,SUM(GROSSADD) OVER (PARTITION BY TO_CHAR(DAY_ID,'YYYYYMM'),RTR_CD ORDER BY DAY_ID ASC) AS CURR_UAO
     ,SUM(AP1D_FLAG) OVER (PARTITION BY TO_CHAR(DAY_ID,'YYYYYMM'),RTR_CD ORDER BY DAY_ID ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS PREV_UQO
     ,SUM(AP1D_FLAG) OVER (PARTITION BY TO_CHAR(DAY_ID,'YYYYYMM'),RTR_CD ORDER BY DAY_ID ASC) AS CURR_UQO
     ,SUM(AP1D_ANYPRC_EXCL_TOURIST) OVER (PARTITION BY TO_CHAR(DAY_ID,'YYYYYMM'),RTR_CD ORDER BY DAY_ID ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS PREV_UQO_EXCL_TOURIST
     ,SUM(AP1D_ANYPRC_EXCL_TOURIST) OVER (PARTITION BY TO_CHAR(DAY_ID,'YYYYYMM'),RTR_CD ORDER BY DAY_ID ASC) AS CURR_UQO_EXCL_TOURIST
FROM  TEMP_PP_SALE_DAO DAO
) SEGMENTED BY HASH(RTR_CD ,DAY_ID) ALL NODES
;

-----------------------------------------------------------
-- CLEAR DATA --
-----------------------------------------------------------
--DELETE FROM ${DB_AGG_DASH}.DAIL_PERF_PP_DAO
--WHERE DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-2))+1 AND DATE '${DATE_DATE}';

SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PP_DAO',LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}', -2))+1,DATE '${DATE_DATE}','true');

-----------------------------------------------------------
-- INSERT TO TARGET TABLE
-----------------------------------------------------------

INSERT INTO ${DB_AGG_DASH}.DAIL_PERF_PP_DAO
(
       DAY_ID 
      ,CHANNEL
      ,SALE_CHANNEL 
      ,ZONE_EN 
      ,CLSTR_NM
      ,PROVINCE_EN
      ,AMPHUR_EN
      ,TUMBON_EN
      ,DTR_CD
      ,RTR_CD
      ,GA_NSUBR
      ,AP_NSUBR
      ,FRST_UAO_FLAG
      ,FRST_UQO_FLAG
      ,FRST_UQO_EXCL_TOURIST_FLAG
      ,BUSINESS_DATE
      ,EXECUTION_ID
      ,PROCESS_NAME
      ,DW_LAST_UPDATE_TIME
)
SELECT
       DAO.DAY_ID
      ,DAO.CHANNEL
      ,DAO.SALE_CHANNEL
      ,DAO.ZONE_EN    
      ,DAO.CLSTR_NM
      ,DAO.PROVINCE_EN
      ,DAO.AMPHUR_EN
      ,DAO.TUMBON_EN
      ,DAO.DTR_CD
      ,DAO.RTR_CD
      ,DAO.GROSSADD
      ,DAO.AP1D_FLAG
      ,CASE WHEN COALESCE(UXO.PREV_UAO,0) < 1 AND UXO.CURR_UAO >= 1 THEN 1 ELSE 0 END AS UAO_FLAG
      ,CASE WHEN COALESCE(UXO.PREV_UQO,0) < 2 AND UXO.CURR_UQO >= 2 THEN 1 ELSE 0 END AS UQO_FLAG
      ,CASE WHEN COALESCE(UXO.PREV_UQO_EXCL_TOURIST,0) < 2 AND UXO.CURR_UQO_EXCL_TOURIST >= 2 THEN 1 ELSE 0 END AS UQO_EXCL_TOURIST_FLAG
      ,DATE'${DATE_DATE}' AS BUSINESS_DATE
      ,'${EXECUTION_ID}' AS EXECUTION_ID
      ,'${PROCESS_NAME}' AS PROCESS_NAME
      ,CURRENT_TIMESTAMP AS DW_LAST_UPDATE_TIME
FROM  TEMP_PP_SALE_DAO AS DAO
LEFT  JOIN TEMP_PP_SALE_UXO AS UXO
ON    DAO.RTR_CD = UXO.RTR_CD
AND   DAO.DAY_ID = UXO.DAY_ID
;
