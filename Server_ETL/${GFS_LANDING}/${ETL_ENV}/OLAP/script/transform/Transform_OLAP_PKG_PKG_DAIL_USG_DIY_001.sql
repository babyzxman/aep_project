-- ======================================================================================================================
-- Script Name    : Transform_OLAP_PKG_PKG_DAIL_USG_DIY_001.sql
-- Project        :
-- Area           : Package
-- Source table   : DTPVTO.DIM_PKG_SPLMNTRY
--                  DTPVTO.SBSCRPN_LOGIC
--                  DTPVTA.DIM_PROD_DIY
--                  DTPVTA.DIM_PROD_DIY
--                  DTPVTA.DIM_CALL_TYPE
-- Target table   : DTPVTA.DAIL_USG_DIY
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
-- 23/07/2021   Sunisa N.              Create Version 1.0
-- 15/11/2021   Tanasart T.            Add condition BUSINESS_DATE on table FCT_USG_DAIL
--======================================================================================================================
-- GET DIY SUBR
--------------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TMP_DIY_SUBR
 ON COMMIT PRESERVE ROWS AS
SELECT SL.SUBR_ID
      ,DPS.PKG_CD
      ,DPS.PKG_SNRO_ID
      ,DPS.PKG_START_DT
      ,DPS.PKG_END_DT
FROM  ${DB_AGG}.DIM_PKG_SPLMNTRY AS DPS
INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
ON    DPS.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
INNER JOIN ${DB_AGG}.DIM_PROD_DIY AS DIY
ON    DPS.PKG_CD = DIY.PKG_CD
AND   DPS.PKG_SNRO_ID = DIY.PKG_SNRO_ID
AND   DIY.PKG_SNRO_ID > 0 --Flexy package
WHERE DATE '${DATE_DATE}' BETWEEN CAST(DPS.PKG_START_DT AS DATE) AND CAST(DPS.PKG_END_DT AS DATE)
LIMIT 1 OVER(PARTITION BY SL.SUBR_ID,DPS.PKG_CD ORDER BY DPS.PKG_START_DT)
SEGMENTED BY HASH (SUBR_ID,PKG_CD) ALL NODES;

---------------------------------------------------------------------------------------------------------
-- GET DIY USAGE
---------------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TMP_DIY_USAG
 ON COMMIT PRESERVE ROWS AS
SELECT
     FUD.DT
    ,FUD.SUBR_ID
    ,DP.PKG_CD
    ,SUBR.PKG_SNRO_ID AS PKG_SNRO_ID
    ,DIY.PKG_DESC AS PKG_NM
    ,CAST(SUM(CASE WHEN UPPER(DCT.CALL_TYPE_CAT) = 'VOICE' AND FUD.ONNET_OFFNET_IND = 'Onnet' THEN FUD.SUM_OF_MOU ELSE 0.00 END) AS DECIMAL(18,4)) AS VC_ONNET_MOU
    ,CAST(SUM(CASE WHEN UPPER(DCT.CALL_TYPE_CAT) = 'VOICE' AND FUD.ONNET_OFFNET_IND = 'Offnet' THEN FUD.SUM_OF_MOU ELSE 0.00 END) AS DECIMAL(18,4)) AS VC_OFFNET_MOU
    ,CAST(SUM(FUD.SUM_OF_ACTL_VOL)/(1024*1024.0000) AS DECIMAL(18,4)) AS DATA_MB
FROM  ${DB_AGG}.FCT_USG_DAIL AS FUD
INNER JOIN ${DB_AGG}.DIM_CALL_TYPE AS DCT
ON    FUD.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID
INNER JOIN ${DB_AGG}.DIM_PROD AS DP
ON    FUD.PROD_ID = DP.PROD_ID
AND   DP.DIY_PKG_FLAG = 'Y'
LEFT JOIN TMP_DIY_SUBR AS SUBR
ON   FUD.SUBR_ID = SUBR.SUBR_ID
AND  DP.PKG_CD = SUBR.PKG_CD
LEFT JOIN ${DB_AGG}.DIM_PROD_DIY AS DIY
ON   SUBR.PKG_CD = DIY.PKG_CD
AND  SUBR.PKG_SNRO_ID = DIY.PKG_SNRO_ID
WHERE FUD.DT = DATE '${DATE_DATE}'
AND FUD.BUSINESS_DATE BETWEEN DATE '${DATE_DATE}' AND DATE '${DATE_DATE}' +3
GROUP BY 1,2,3,4,5
SEGMENTED BY HASH (SUBR_ID,PKG_CD) ALL NODES;

---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
---------------------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(     
       DT
      ,SUBR_ID
      ,PKG_CD
      ,PKG_SNRO_ID
      ,PKG_NM
      ,VC_ONNET_MOU
      ,VC_OFFNET_MOU
      ,DATA_MB
      ,BUSINESS_DATE
)
SELECT 
       DT
      ,SUBR_ID
      ,PKG_CD
      ,PKG_SNRO_ID
      ,PKG_NM
      ,VC_ONNET_MOU
      ,VC_OFFNET_MOU
      ,DATA_MB
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM  TMP_DIY_USAG ;

