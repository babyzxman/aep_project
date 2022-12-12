-- ======================================================================================================================
-- Script Name    : Transform_OLAP_DASH_DASH_DAIL_PERF_PP_REVN_001.sql
-- Project        :
-- Area           : Dashboard
-- Source table   : 
-- Target table   : DTPVTA_DASH.DAIL_PERF_PP_REVN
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
-- 01-06-2022   Sunisa N.              Modify condition for SIM_TYPE
-- 07-06-2022   Sunisa N.              Add column MOST_USED_XXXX
-- 06-12-2022   Watcharin KO.          Add columns OTH_REVN_AMNT , OTHER_SIM_REVN_AMNT_PROJECT300 , OTHER_SIM_REVN_AMNT_OTHER , 
--                                                     REVN_FEE_SMS_AMNT , REVN_FEE_IDD_AMNT , REVN_FEE_IR_AMNT , REVN_FEE_OTHE_AMNT
-- ======================================================================================================================
 
-----------------------------------------------------------
-- CLEAR DATA --
-----------------------------------------------------------
--DELETE FROM ${DB_AGG_DASH}.DAIL_PERF_PP_REVN
--WHERE DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}', -2))+1 AND DATE '${DATE_DATE}';

SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PP_REVN',LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}', -2))+1,DATE '${DATE_DATE}','true');

-----------------------------------------------------------
-- INSERT TO TARGET TABLE
-----------------------------------------------------------
INSERT INTO ${DB_AGG_DASH}.DAIL_PERF_PP_REVN
(
       DAY_ID
      ,SUBR_TYPE
      ,SIM_TYPE
      ,CHANNEL
      ,SALE_CHANNEL
      ,ZONE_EN
      ,CLSTR_NM
      ,PROVINCE_EN
      ,AMPHUR_EN
      ,TUMBON_EN
      ,MOST_USED_ZONE_EN
      ,MOST_USED_CLSTR_NM
      ,MOST_USED_PROVINCE_EN
      ,MOST_USED_AMPHUR_EN
      ,MOST_USED_TUMBON_EN
      ,RTR_CD
      ,DTR_CD
      ,NSUBR
      ,REVN_AMNT_AFTER_SHARING
      ,VC_USG_REVN_AMNT
      ,DATA_USG_REVN_AMNT
      ,IRIDD_USG_REVN_AMNT
      ,SMS_USG_REVN_AMNT
      ,MMS_USG_REVN_AMNT
      ,OTH_REVN_AMNT
      ,FEE_REVN_AMNT
      ,CPA_DOB_REVN_AMNT
      ,CPA_REVN_AMNT
      ,DOB_REVN_AMNT
      ,EXPR_BLNC_REVN_AMNT
      ,PRELOAD_BONS_REVN_AMNT
      ,BONS_IN_MAIN_REVN_AMNT
      ,TOURIST_SIM_REVN_AMNT
      ,OTHER_SIM_REVN_AMNT
      ,OTHER_SIM_REVN_AMNT_PROJECT300
      ,OTHER_SIM_REVN_AMNT_OTHER
      ,REVN_FEE_JAIDEE_AMNT
      ,REVN_FEE_VC_AMNT
      ,REVN_FEE_DATA_AMNT
      ,REVN_FEE_SMS_AMNT
      ,REVN_FEE_IDD_AMNT
      ,REVN_FEE_IR_AMNT
      ,REVN_FEE_OTHER_AMNT
      ,OTHER_REVN
      ,BUSINESS_DATE
      ,EXECUTION_ID
      ,PROCESS_NAME
      ,DW_LAST_UPDATE_TIME
)
SELECT
       REVN_DT AS DAY_ID
      ,SUBR_TYPE
      /*,CASE WHEN SIM_TYPE IN ('Cambodia', 'Myanmar') THEN SIM_TYPE --'Migrant SIM'
            WHEN SIM_TYPE IN ('Tourist') THEN 'Tourist SIM'
       ELSE 'Mass SIM' END AS SIM_TYPE
      */
      ,SIM_TYPE
      ,CHANNEL
      ,SALE_CHANNEL
      ,COALESCE(ZONE_EN ,'unknown') AS ZONE_EN
      ,COALESCE(CLSTR_NM, 'unknown') AS CLSTR_NM
      ,COALESCE(PROVINCE_EN , 'unknown') AS PROVINCE_EN
      ,COALESCE(AMPHUR_EN , 'unknown') AS AMPHUR_EN
      ,COALESCE(TUMBON_EN , 'unknown') AS TUMBON_EN
      ,COALESCE(MOST_USED_ZONE_EN,'unknown') AS MOST_USED_ZONE_EN
      ,COALESCE(MOST_USED_CLSTR_NM,'unknown') AS MOST_USED_CLSTR_NM
      ,COALESCE(MOST_USED_PROVINCE_EN,'unknown') AS MOST_USED_PROVINCE_EN
      ,COALESCE(MOST_USED_AMPHUR_EN,'unknown') AS MOST_USED_AMPHUR_EN
      ,COALESCE(MOST_USED_TUMBON_EN,'unknown') AS MOST_USED_TUMBON_EN
      ,RTR_CD
      ,DTR_CD
      ,COUNT(1) AS NSUBR
      ,SUM(REVN_AMNT_AFTER_SHARING) AS REVN_AMNT_AFTER_SHARING
      ,SUM(VC_USG_REVN_AMNT) AS VC_USG_REVN_AMNT
      ,SUM(DATA_USG_REVN_AMNT) AS DATA_USG_REVN_AMNT
      ,SUM(IRIDD_USG_REVN_AMNT) AS IRIDD_USG_REVN_AMNT
      ,SUM(SMS_USG_REVN_AMNT) AS SMS_USG_REVN_AMNT
      ,SUM(MMS_USG_REVN_AMNT) AS MMS_USG_REVN_AMNT
      ,SUM(OTH_REVN_AMNT) AS OTH_REVN_AMNT
      ,SUM(FEE_REVN_AMNT) AS FEE_REVN_AMNT
      ,SUM(CPA_DOB_REVN_AMNT) AS CPA_DOB_REVN_AMNT
      ,SUM(CPA_REVN_AMNT) AS CPA_REVN_AMNT
      ,SUM(DOB_REVN_AMNT) AS DOB_REVN_AMNT
      ,SUM(EXPR_BLNC_REVN_AMNT) AS EXPR_BLNC_REVN_AMNT
      ,SUM(PRELOAD_BONS_REVN_AMNT) AS PRELOAD_BONS_REVN_AMNT
      ,SUM(BONS_IN_MAIN_REVN_AMNT) AS BONS_IN_MAIN_REVN_AMNT
      ,SUM(TOURIST_SIM_REVN_AMNT) AS TOURIST_SIM_REVN_AMNT
      ,SUM(OTHER_SIM_REVN_AMNT) AS OTHER_SIM_REVN_AMNT
      ,SUM(OTHER_SIM_REVN_AMNT_PROJECT300) AS OTHER_SIM_REVN_AMNT_PROJECT300
      ,SUM(OTHER_SIM_REVN_AMNT_OTHER) AS OTHER_SIM_REVN_AMNT_OTHER
      ,SUM(REVN_FEE_JAIDEE_AMNT) AS REVN_FEE_JAIDEE_AMNT
      ,SUM(REVN_FEE_VC_AMNT) AS REVN_FEE_VC_AMNT
      ,SUM(REVN_FEE_DATA_AMNT) AS REVN_FEE_DATA_AMNT
      ,SUM(REVN_FEE_SMS_AMNT) AS REVN_FEE_SMS_AMNT
      ,SUM(REVN_FEE_IDD_AMNT) AS REVN_FEE_IDD_AMNT
      ,SUM(REVN_FEE_IR_AMNT) AS REVN_FEE_IR_AMNT
      ,SUM(REVN_FEE_OTHER_AMNT) AS REVN_FEE_OTHER_AMNT
      ,SUM(OTHER_REVN) AS OTHER_REVN
      ,DATE'${DATE_DATE}' AS BUSINESS_DATE
      ,'${EXECUTION_ID}' AS EXECUTION_ID
      ,'${PROCESS_NAME}' AS PROCESS_NAME
      ,CURRENT_TIMESTAMP AS DW_LAST_UPDATE_TIME
FROM  ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}', -2))+1 AND DATE '${DATE_DATE}'
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17
;


