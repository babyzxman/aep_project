-- ======================================================================================================================
-- Script Name    : Transform_OLAP_DASH_DASH_DAIL_PP_SUBR_GA_UPD_001.sql
-- Project        :
-- Area           : Dashboard
-- Source table   : 
-- Target table   : DTPVTA_DASH.DAIL_PP_SUBR_GA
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

----------------------------------------------------------------------------------------
-- Prepaid GA IMEI
----------------------------------------------------------------------------------------
/*
CREATE LOCAL TEMP TABLE TEMP_CURR_SBSCRPN_PRP ON COMMIT PRESERVE ROWS AS
(

SELECT 
      DAY_ID
     ,SBSCRPN_ID
     ,SWTCH_ON_DT AS SWON_DT
     ,IMEI
     ,${DB_BASE}.SECUREPROTECT('AlphaNumeric',SUBSTR(${DB_BASE}.SECUREACCESS('AlphaNumeric',IMEI),1,14)) AS IMEI_14DIGIT
FROM  ${DB_COMMON}.SUB_D_PROFILE_SUBSCRIPTION_DAILY AS SUBR
WHERE DAY_ID = DATE '${DATE_DATE}' 
AND   ACCT_TYPE_CD = 0
     
)
SEGMENTED BY HASH(SBSCRPN_ID) ALL NODES
;
*/

CREATE LOCAL TEMP TABLE TEMP_PP_SUBR_IMEI_NUM ON COMMIT PRESERVE ROWS AS 
(

SELECT
       NADD.SUBR_ID
      ,NADD.DAY_ID AS SWON_DT
      ,SUBR.IMEI_14DIGIT AS IMEI_NUM
FROM  ${DB_AGG}.CLSTR_DAIL_NET_ADD AS NADD
INNER JOIN ${DB_AGG}.SNP_SBSCRPN_PRP AS SUBR
ON    NADD.SBSCRPN_ID = SUBR.SBSCRPN_ID 
AND   SUBR.DAY_ID = DATE '${DATE_DATE}' 
WHERE NADD.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-6))+1 AND DATE '${DATE_DATE}'
AND   ZEROIFNULL(NADD.ACTVN) + ZEROIFNULL(NADD.PORT_IN) > 0
AND   NADD.ACCT_TYPE_CD = 0
LIMIT 1 OVER(PARTITION BY NADD.SUBR_ID ORDER BY NADD.SUBR_ID, SUBR.IMEI_14DIGIT DESC)

)
SEGMENTED BY HASH(SUBR_ID,SWON_DT) ALL NODES
;
 
UPDATE ${DB_AGG_DASH}.DAIL_PP_SUBR_GA AS TGT
SET   IMEI = SUBSTR(SRC.IMEI_NUM,1, 14)
     ,DW_LAST_UPDATE_TIME = CURRENT_TIMESTAMP
FROM  TEMP_PP_SUBR_IMEI_NUM AS SRC
WHERE TGT.SWON_DT >= LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-6))+1 
AND   TGT.SUBR_ID = SRC.SUBR_ID
AND   TGT.SWON_DT = SRC.SWON_DT
; 
 
------------------------------------------------------------------------------------------
-- ARC
------------------------------------------------------------------------------------------
/*
CREATE LOCAL TEMP TABLE TEMP_DIM_SUBR_ARC ON COMMIT PRESERVE ROWS AS
(

SELECT
       A.SUBR_ID
      ,A.SWTCH_ON_DT AS SWON_DT
      ,A.ARC_TYPE
FROM  ${DB_AGG}.DIM_SUBR_ARC AS A
WHERE A.SWTCH_ON_DT >= LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-7))+1 
    
)
SEGMENTED BY HASH(SUBR_ID,SWON_DT) ALL NODES
;
*/
 
UPDATE ${DB_AGG_DASH}.DAIL_PP_SUBR_GA AS TGT
SET   ARC_TYPE = SRC.ARC_TYPE
     ,DW_LAST_UPDATE_TIME = CURRENT_TIMESTAMP
FROM  ${DB_AGG}.DIM_SUBR_ARC AS SRC
WHERE TGT.SWON_DT >= LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-2))+1 
AND   TGT.SUBR_ID = SRC.SUBR_ID
AND   TGT.SWON_DT = SRC.SWTCH_ON_DT
;
------------------------------------------------------------------------------------------
--Find first package topping
------------------------------------------------------------------------------------------
/*
CREATE LOCAL TEMP TABLE TEMP_PP_SUBR_GA_FRST_PKG ON COMMIT PRESERVE ROWS AS 
(
SELECT 
      GA.SUBR_ID
     ,SL.CURR_SBSCRPN_ID
     ,GA.SWON_MNTH_ID
     ,GA.SWON_DT
FROM  ${DB_AGG_DASH}.DAIL_PP_SUBR_GA AS GA
INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
ON    GA.SUBR_ID = SL.SUBR_ID
WHERE GA.FRST_PACK_CD IS NULL
AND   GA.SWON_DT >= LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-2))+1  
)
SEGMENTED BY HASH (CURR_SBSCRPN_ID) ALL NODES;
;

CREATE LOCAL TEMP TABLE TEMP_PP_GA_SUBR_FRST_PKG ON COMMIT PRESERVE ROWS AS
(
SELECT
       GA.SUBR_ID
      ,GA.SWON_MNTH_ID
      ,GA.SWON_DT
      ,DP.PKG_CD
      ,DP.PROD_NM
      ,VAS.EVENT_START_DT
      ,VAS.REVN_AMNT
FROM  ${DB_AGG}.DAIL_VAS_REG AS VAS
INNER JOIN TEMP_PP_SUBR_GA_FRST_PKG AS GA
ON    VAS.SBSCRPN_ID = GA.CURR_SBSCRPN_ID
INNER JOIN ${DB_AGG}.DIM_PROD AS DP
ON    VAS.PKG_PROD_ID = DP.PROD_ID
WHERE DP.PKG_CD LIKE '2%'
AND   VAS.PKG_PROD_ID LIKE '022%'
AND   VAS.EVENT_STAT_TYPE_NM = 'S'
AND   VAS.REVN_AMNT > 0.00
AND   CAST(VAS.EVENT_START_DT AS DATE) >= LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-2))+1  
LIMIT 1 OVER (PARTITION BY GA.SUBR_ID ORDER BY VAS.EVENT_START_DT ASC, VAS.REVN_AMNT DESC)
);


------------------------------------------------------------------------------------------
--[20201015]: Ple UPDATE first package topping
------------------------------------------------------------------------------------------
UPDATE ${DB_AGG_DASH}.DAIL_PP_SUBR_GA AS TGT
SET   FRST_PACK_CD = SRC.PKG_CD
     ,FRST_PACK_FLAG = CASE WHEN SRC.PKG_CD IN (
                                   '21231564'
                                  ,'21231691'
                                  ,'21231533'
                                  ,'21231775'
                                  ,'21231626'
                                  ,'21231728'
                                  ,'21231782'
                                  ,'21231730'
                                  ,'21231524'
                                  ,'21231339'
                                  ,'21231722'
                                  ,'21231724'
                                  ,'21231687'
                                  ,'21231723'
                                  ,'21231759'
                                  ,'21231774'
                                  ,'21231470'
                                  ,'21231506'
                                  ,'21231534'
                                  ,'21231526'
                                  ,'21231340'
                                  ,'21231613'
                                  ,'21231689'
                                  ,'21231726'
                                  ,'21231783'
                                  ,'21231874'
                                  ,'21231875'
                                  ,'21231790'
                                  ,'21231799'
                                  ,'21231800'
                                  ,'21231853'
                                  ,'21231854'
                                  ,'21231857'
                                  ,'21231858'
                                  ,'21231883'
                                  ,'21231886'
                                  )
                            THEN 'Discount Topping'
                            ELSE 'Non-discount Topping' END
     ,DW_LAST_UPDATE_TIME = CURRENT_TIMESTAMP
FROM  TEMP_PP_GA_SUBR_FRST_PKG AS SRC
WHERE TGT.SUBR_ID = SRC.SUBR_ID
AND   TGT.FRST_PACK_CD IS NULL
; 
 

UPDATE ${DB_AGG_DASH}.DAIL_PP_SUBR_GA AS TGT
SET   FRST_PACK_DISC_SUB_TYPE = SRC.PACK_DISC_SUB_TYPE
     ,DW_LAST_UPDATE_TIME = CURRENT_TIMESTAMP
FROM  ${DB_AGG}_ADHOC.CVM_MST_PKG_DISC_TYPE AS SRC
WHERE TGT.FRST_PACK_CD = SRC.PACK_CD
AND   TGT.FRST_PACK_DISC_SUB_TYPE IS NULL
;

UPDATE ${DB_AGG_DASH}.DAIL_PP_SUBR_GA AS TGT
SET   FRST_PACK_DISC_SUB_TYPE = 'Other'
     ,DW_LAST_UPDATE_TIME = CURRENT_TIMESTAMP
WHERE FRST_PACK_DISC_SUB_TYPE IS NULL
AND   FRST_PACK_FLAG = 'Discount Topping'
;
;
*/
------------------------------------------------------
-- Update USER_TYPE last 6 months
------------------------------------------------------
/*
UPDATE ${DB_AGG_DASH}.DAIL_PP_SUBR_GA AS UPD
SET   USER_TYPE = NULL
WHERE SWON_DT  BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-6))+1 AND LAST_DAY(DATE '${DATE_DATE}')
;
*/

CREATE LOCAL TEMP TABLE TEMP_DIM_SUBR_GA_TYPE_PP ON COMMIT PRESERVE ROWS AS
(
SELECT
       GA.SWON_DT
      ,GA.ACCT_TYPE
      ,GA.SUBR_ID 
      ,GA.USER_TYPE
FROM  ${DB_AGG}.DIM_SUBR_GA_TYPE GA
WHERE GA.SWON_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-6))+1 AND DATE '${DATE_DATE}'
AND   GA.ACCT_TYPE = 'Prepaid'
)
SEGMENTED BY HASH(SWON_DT, SUBR_ID) ALL NODES
;

UPDATE ${DB_AGG_DASH}.DAIL_PP_SUBR_GA AS TGT
SET   USER_TYPE = SRC.USER_TYPE
     ,DW_LAST_UPDATE_TIME = CURRENT_TIMESTAMP
FROM  TEMP_DIM_SUBR_GA_TYPE_PP AS SRC
WHERE TGT.SWON_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-6))+1 AND DATE '${DATE_DATE}'
AND   TGT.SWON_DT = SRC.SWON_DT
AND   TGT.SUBR_ID = SRC.SUBR_ID
;

-- Update M00_REVN_AMNT -- Revenu 30D
/*
CREATE LOCAL TEMP TABLE TEMP_PP_REVN_AFTER ON COMMIT PRESERVE ROWS AS 
(

SELECT
        GA.SWON_MNTH_ID
      , GA.SUBR_ID
      , SUM(REVN_AF_SHAR) AS REVN_AMNT
FROM  ${DB_AGG}.CLSTR_DAIL_SUBR_PP_REVN_TTL AS REVN
INNER JOIN ${DB_AGG_DASH}.DAIL_PP_SUBR_GA AS GA 
ON    REVN.SUBR_ID = GA.SUBR_ID
AND   REVN.DAY_ID BETWEEN GA.SWON_DT AND GA.SWON_DT + 29

WHERE GA.SWON_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-2))+1 AND DATE '${DATE_DATE}'
GROUP BY 1, 2

);

UPDATE ${DB_AGG_DASH}.DAIL_PP_SUBR_GA AS TGT
SET   M00_REVN_AMNT = SRC.REVN_AMNT
FROM  TEMP_PP_REVN_AFTER AS SRC
WHERE TGT.SUBR_ID = SRC.SUBR_ID
AND   TGT.SWON_MNTH_ID = SRC.SWON_MNTH_ID
;
*/ 
