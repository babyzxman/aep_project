-- ======================================================================================================================
-- Script Name    : Transform_OLAP_DASH_DASH_DAIL_PP_SUBR_REVN_001.sql
-- Project        :
-- Area           : 
-- Source table   : 
-- Target table   : DTPVTA_DASH.DAIL_PP_SUBR_REVN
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
-- Prepaid Revenue #SOS
------------------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TEMP_SUBR_PP_SOS ON COMMIT PRESERVE ROWS AS 
(
SELECT
      REVN.REVN_DT AS DAY_ID
     ,REVN.SUBR_ID
     ,SUM(CAST(REVN.CHRG_AMT AS DECIMAL(38,6))) AS REVN_FEE_JAIDEE
FROM  ${DB_AGG}.FCT_DAIL_REVN_DETL AS REVN
WHERE REVN.REVN_PROD_LVL3 = 'Jaidee Haiyuem Fee'
AND   REVN.SUBR_TYPE = 'Prepaid'
AND   REVN.REVN_DT BETWEEN DATE '${DATE_DATE}'-2 AND DATE '${DATE_DATE}'
GROUP BY 1, 2
);



------------------------------------------------------------------------------------------
-- REVENUE TOPPING
------------------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TEMP_SUBR_PP_TOPPING ON COMMIT PRESERVE ROWS AS 
(
SELECT 
       TOPPING.DT AS DAY_ID
      ,TOPPING.SUBR_ID  
      ,SUM(CASE WHEN TOPPING.PKG_GRP = 'VOICE' THEN CAST(TOPPING.REVN_AMT AS DECIMAL(20,4)) ELSE 0 END) AS REVN_TOPPING_VC_AMNT
      ,SUM(CASE WHEN TOPPING.PKG_GRP IN ('COMBO', 'DATA') THEN CAST(TOPPING.REVN_AMT AS DECIMAL(20,4)) ELSE 0 END) AS REVN_TOPPING_DATA_AMNT

FROM  ${DB_AGG}.FCT_DAIL_TOPPING AS TOPPING
WHERE UPPER(TOPPING.PKG_NM) NOT LIKE '%INSTALLMENT%'
AND   UPPER(TOPPING.PKG_NM) NOT LIKE '%DV_FINANCING%'
AND   TOPPING.REVN_AMT <> 0
AND   TOPPING.ACCT_TYPE = 'Prepaid'
AND   TOPPING.DT BETWEEN DATE '${DATE_DATE}'-2 AND DATE '${DATE_DATE}'
GROUP BY 1, 2
);
 

 
------------------------------------------------------------------------------------------
-- UPDATE  
------------------------------------------------------------------------------------------

UPDATE ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN AS TGT
SET 
     REVN_FEE_JAIDEE_AMNT = SRC.REVN_FEE_JAIDEE_AMNT
    ,REVN_FEE_VC_AMNT     = SRC.REVN_FEE_VC_AMNT
    ,REVN_FEE_DATA_AMNT      = SRC.REVN_FEE_DATA_AMNT
    ,OTHER_REVN = COALESCE(TGT.REVN_AMNT_AFTER_SHARING, 0) - COALESCE(TGT.VC_USG_REVN_AMNT, 0) - COALESCE(TGT.DATA_USG_REVN_AMNT, 0) - COALESCE(TGT.CPA_DOB_REVN_AMNT, 0) - COALESCE(TGT.IRIDD_USG_REVN_AMNT, 0) - COALESCE(TGT.TOURIST_SIM_REVN_AMNT, 0) - COALESCE(TGT.OTHER_SIM_REVN_AMNT, 0) - COALESCE(SRC.REVN_FEE_JAIDEE_AMNT, 0) - COALESCE(SRC.REVN_FEE_VC_AMNT, 0) - COALESCE(SRC.REVN_FEE_DATA_AMNT, 0)  
FROM 
(
SELECT 
      PP_REVN.REVN_DT
     ,PP_REVN.SUBR_ID 
     -- SOS FEE REVENUE
     ,(CAST((CAST(COALESCE(SOS.REVN_FEE_JAIDEE,0) AS DECIMAL(20,4)) * (100.000000 - CAST(PP_SHARE.INDI_NON_CPA AS DECIMAL(20,4))) / 100.000000)AS DECIMAL(20,4))) AS REVN_FEE_JAIDEE_AMNT
     -- VOICE FEE REVENUE
     ,(CAST((CAST(COALESCE(TOPPING.REVN_TOPPING_VC_AMNT,0) AS DECIMAL(20,4)) * (100.000000 - CAST(PP_SHARE.INDI_NON_CPA AS DECIMAL(20,4))) / 100.000000)AS DECIMAL(20,4))) AS REVN_FEE_VC_AMNT
     -- DATA FEE REVENUE
     ,(CAST((CAST(COALESCE(TOPPING.REVN_TOPPING_DATA_AMNT,0) AS DECIMAL(20,4)) * (100.000000 - CAST(PP_SHARE.INDI_NON_CPA AS DECIMAL(20,4))) / 100.000000)AS DECIMAL(20,4))) AS REVN_FEE_DATA_AMNT       
      
FROM  ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN AS PP_REVN
LEFT  JOIN ${DB_AGG}.MAPP_REV_PP_SHARE AS PP_SHARE 
ON    PP_REVN.REVN_DT BETWEEN PP_SHARE.START_DATE AND PP_SHARE.END_DATE
LEFT  JOIN TEMP_SUBR_PP_SOS AS SOS 
ON    PP_REVN.SUBR_ID = SOS.SUBR_ID 
AND   PP_REVN.REVN_DT = SOS.DAY_ID
LEFT  JOIN TEMP_SUBR_PP_TOPPING AS TOPPING
ON    PP_REVN.SUBR_ID = TOPPING.SUBR_ID 
AND   PP_REVN.REVN_DT = TOPPING.DAY_ID
WHERE PP_REVN.REVN_DT BETWEEN DATE '${DATE_DATE}'-2 AND DATE '${DATE_DATE}'
) SRC
WHERE TGT.SUBR_ID = SRC.SUBR_ID
AND   TGT.REVN_DT = SRC.REVN_DT
AND   TGT.REVN_DT BETWEEN DATE '${DATE_DATE}'-2 AND DATE '${DATE_DATE}'
;

