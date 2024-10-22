/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_DAIL_PERF_PP_RFLL_CHNL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DAIL_PERF_PP_RFLL_CHNL
#  Team          :  BI
#  Developer     :  Krailas S.
#  SA            :  
#  Description   :  Dtac Prepaid Performance
#  ----------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_AGG_DASH}.DAIL_PERF_PP_RFLL_CHNL
#  ----------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_DASH} =  DTPVTA_DASH
#  ----------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ----------------------------------------------------------------------
#  Krailas S.      2023-03-14          Initial Version
#  Watcharin KO.   2023-12-25          Change source CVM_PP_RFLL_DAIL to CLSTR_DAIL_PP_HOL,CLSTR_DAIL_PP_CSHCARD,CLSTR_DAIL_PP_OTH
#                                      Add column RFLL_TYPE,SUB_CHANNEL,AMPHUR_EN,TUMBON_EN
#  Nattawut K.     2024-10-24          TPM240500005 TMN Proserm Improvement
#  ----------------------------------------------------------------------
########################################################################*/

---------------------------------------------------------------------------
------ PRE-VALIDATE SOURCE TABLE : CVM_PP_RFLL_DAIL -----
---------------------------------------------------------------------------
--SELECT CASE WHEN CHECK_DATA = 0 THEN THROW_ERROR('CVM_PP_RFLL_DAIL as of '||'${DATE_DATE}'||'  Data date not ready.') END
--FROM ( SELECT SUM(1) AS CHECK_DATA
--       FROM ${DB_AGG}.CVM_PP_RFLL_DAIL
--       WHERE DAY_ID = DATE '${DATE_DATE}'
--     ) CVM_PP_RFLL_DAIL ;
--
--
---------------------------------------------------------------------------
---- CLEAR DATA --
---------------------------------------------------------------------------
--SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PP_RFLL_CHNL',DATE '${DATE_DATE}'-2,DATE '${DATE_DATE}','true');
--
--
---------------------------------------------------------------------------
---- PREPAID REFLL
---------------------------------------------------------------------------
--
--
--INSERT INTO ${DB_AGG_DASH}.DAIL_PERF_PP_RFLL_CHNL
--SELECT
--    A.DAY_ID
--    , CASE 
--        WHEN A.SIM_TYPE IN ('Cambodia', 'Myanmar') THEN 'Migrant SIM' 
--        WHEN A.SIM_TYPE IN ('Tourist') THEN 'Tourist SIM' 
--        ELSE 'Mass SIM' 
--      END AS SIM_TYPE
--    , CASE WHEN A.CHANNEL = 'Wholesales' THEN 'Whole Sales' ELSE A.CHANNEL END AS CHANNEL
--    , COALESCE(A.REGION ,'unknown')  AS REGION_NM
--    , COALESCE(A.PROVNC , 'unknown') AS PROVINCE_EN
--    , SUM(A.RFLL_AMNT)  AS RFLL_AMNT
--    , SUM(A.RFLL_CNT)   AS RFLL_CNT
--    , SUM(A.RFLL_NSUBR) AS RFLL_NSUBR
--     
--FROM ${DB_AGG}.CVM_PP_RFLL_DAIL A
--WHERE A.DAY_ID BETWEEN '${DATE_DATE}'::DATE - 2 AND '${DATE_DATE}'::DATE
--GROUP BY 1, 2, 3, 4, 5
--;

----------------------------------------------------------------------------------
---- Pre-Validate Source Table -----
---- CLSTR_DAIL_PP_HOL -----------------------------------------------------------
SELECT CASE WHEN CHECK_DATA = 0 THEN THROW_ERROR('${DB_AGG}.CLSTR_DAIL_PP_HOL as of '||'${DATE_DATE}'||'  Data date not ready.') END
FROM ( SELECT SUM(1) AS CHECK_DATA
       FROM ${DB_AGG}.CLSTR_DAIL_PP_HOL
       WHERE RFLL_DT = DATE '${DATE_DATE}'
     ) CLSTR_DAIL_PP_HOL ;
---- CLSTR_DAIL_PP_CSHCARD -------------------------------------------------------
SELECT CASE WHEN CHECK_DATA = 0 THEN THROW_ERROR('${DB_AGG}.CLSTR_DAIL_PP_CSHCARD as of '||'${DATE_DATE}'||'  Data date not ready.') END
FROM ( SELECT SUM(1) AS CHECK_DATA
       FROM ${DB_AGG}.CLSTR_DAIL_PP_CSHCARD
       WHERE RFLL_DT = DATE '${DATE_DATE}'
     ) CLSTR_DAIL_PP_CSHCARD ;
---- CLSTR_DAIL_PP_OTH -----------------------------------------------------------
SELECT CASE WHEN CHECK_DATA = 0 THEN THROW_ERROR('${DB_AGG}.CLSTR_DAIL_PP_OTH as of '||'${DATE_DATE}'||'  Data date not ready.') END
FROM ( SELECT SUM(1) AS CHECK_DATA
       FROM ${DB_AGG}.CLSTR_DAIL_PP_OTH
       WHERE RFLL_DT = DATE '${DATE_DATE}'
     ) CLSTR_DAIL_PP_OTH ;
----------------------------------------------------------------------------------

----------------------------------------------------------------------------------
---- Master Regions ----
----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_CLSTR_MAST ON COMMIT PRESERVE ROWS AS (
SELECT 
       PROVINCE_CD
      ,PROVINCE_EN
      ,AMPHUR_CD
      ,AMPHUR_EN
      ,TUMBON_CD
      ,TUMBON_EN
      ,ZONE_EN
FROM ${DB_AGG}.ODS_DEF_CLSTR_MAST_POPP
WHERE ACCT_TYPE_CD = 0 /* Prepaid */
AND REC_END_DT = '9999-12-31 23:59:59'
) SEGMENTED BY hash(PROVINCE_CD ,AMPHUR_CD ,TUMBON_CD) ALL NODES;


----------------------------------------------------------------------------------
---- Transaction Refill ----
----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_SUBR_RFLL
(
    RFLL_DT     DATE
   ,SUBR_ID     INTEGER
   ,RFLL_TYPE   VARCHAR(50)
   ,CHANNEL     VARCHAR(30)
   ,SUB_CHANNEL VARCHAR(30)
   ,PROVNC_CD   VARCHAR(100)
   ,AMPHUR_CD   VARCHAR(100)
   ,TMBN_CD     VARCHAR(100)
   ,RFLL_AMNT   DECIMAL(38,4)
   ,RFLL_TXN    INTEGER
) ON COMMIT PRESERVE ROWS
SEGMENTED BY hash(RFLL_DT,SUBR_ID,RFLL_TYPE) ALL NODES;


INSERT INTO TEMP_SUBR_RFLL
(
    RFLL_DT
   ,SUBR_ID
   ,RFLL_TYPE
   ,PROVNC_CD
   ,AMPHUR_CD
   ,TMBN_CD
   ,CHANNEL
   ,RFLL_AMNT
   ,RFLL_TXN
)
SELECT
    PP_HOL.RFLL_DT
   ,PP_HOL.SUBR_ID
   ,'DOL' AS RFLL_TYPE
   ,PP_HOL.PROVNC_CD
   ,PP_HOL.AMPHUR_CD
   ,PP_HOL.TMBN_CD
   ,COALESCE(MAPP_CHNL.HOL_CHNL,'Other') AS CHANNEL
   ,PP_HOL.RFLL_HOL_SALE_AMT AS RFLL_AMNT
   ,PP_HOL.RFLL_HOL_SALE_UNT AS RFLL_TXN
FROM ${DB_AGG}.CLSTR_DAIL_PP_HOL  AS PP_HOL
LEFT JOIN ${DB_AGG}.MAST_RTR_PROF AS RTR
ON PP_HOL.RTR_ID = RTR.RTR_ID
LEFT JOIN ${DB_AGG}.MAST_DTR_PROF AS DTR
ON RTR.DTR_ID = DTR.DTR_ID
LEFT JOIN ${DB_AGG}.ODS_DEF_MAPP_HOL_CHNL AS MAPP_CHNL
ON DTR.DTR_CD = MAPP_CHNL.DTR_CD
WHERE PP_HOL.RFLL_DT BETWEEN DATE'${DATE_DATE}' - 2 AND DATE'${DATE_DATE}';

INSERT INTO TEMP_SUBR_RFLL
(
    RFLL_DT
   ,SUBR_ID
   ,RFLL_TYPE
   ,PROVNC_CD
   ,AMPHUR_CD
   ,TMBN_CD
   ,CHANNEL
   ,SUB_CHANNEL
   ,RFLL_AMNT
   ,RFLL_TXN
)
SELECT 
    PP_CSH.RFLL_DT
   ,PP_CSH.SUBR_ID
   ,'Cash Card' AS RFLL_TYPE
   ,PP_CSH.PROVNC_CD
   ,PP_CSH.AMPHUR_CD
   ,PP_CSH.TMBN_CD
   ,CASE 
       WHEN MAPP_CHNL.MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'Retail Sales'
       WHEN MAPP_CHNL.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAPP_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'Direct Sales'
       WHEN MAPP_CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' THEN 'Branded'
       WHEN MAPP_CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAPP_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'Whole Sales'
       WHEN MAPP_CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAPP_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade' THEN 'Modern Trade'
       WHEN MAPP_CHNL.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAPP_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'Key Account'
       WHEN MAPP_CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAPP_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
       ELSE 'Other'
     END AS CHANNEL
   ,CASE WHEN MAPP_CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAPP_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade' THEN 
         CASE WHEN PRTNR_INFO.PRTNR_CD = '50002602' /* 7-11 */ THEN '7-11'
              WHEN PRTNR_INFO.PRTNR_CD IN ('50000412', '50003548', '50003927') /* FAM */ THEN 'Tops Daily'
         END
    END AS SUB_CHANNEL
   ,PP_CSH.RFLL_SALE_AMT AS RFLL_AMNT
   ,PP_CSH.RFLL_SALE_UNT AS RFLL_TXN
FROM ${DB_AGG}.CLSTR_DAIL_PP_CSHCARD    AS PP_CSH
LEFT JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO AS PRTNR_INFO
ON PP_CSH.DTR_ID = PRTNR_INFO.PRTNR_ID
LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS MAPP_CHNL
ON PP_CSH.RTR_ID = MAPP_CHNL.PRTNR_ID
WHERE PP_CSH.RFLL_DT BETWEEN DATE'${DATE_DATE}' - 2 AND DATE'${DATE_DATE}';

INSERT INTO TEMP_SUBR_RFLL
(
    RFLL_DT
   ,SUBR_ID
   ,RFLL_TYPE
   ,PROVNC_CD
   ,AMPHUR_CD
   ,TMBN_CD
   ,CHANNEL
   ,SUB_CHANNEL
   ,RFLL_AMNT
   ,RFLL_TXN
)
SELECT 
    PP_OTH.RFLL_DT
   ,PP_OTH.SUBR_ID
   ,CASE WHEN PP_OTH.RFLL_PROD_ID = '1708'  THEN 'Corporate Refill to Prepaid'
         WHEN PP_OTH.RFLL_PROD_ID = '1706'  THEN 'E-Cash Card'
         WHEN PP_OTH.RFLL_PROD_ID = '1707'  THEN 'E-Channel'
         WHEN PP_OTH.RFLL_PROD_ID = '3940'  THEN 'Postpaid top up to prepaid'
		 WHEN PP_OTH.RFLL_PROD_ID = '3906'  THEN 'Adjust Proserm' /* TPM240500005 TMN Proserm Improvement */
         ELSE  'Other'
     END AS RFLL_TYPE
   ,PP_OTH.PROVNC_CD
   ,PP_OTH.AMPHUR_CD
   ,PP_OTH.TMBN_CD
   ,CASE 
      WHEN PP_OTH.DTR_CHNL = 'dtac Center'  AND PP_OTH.RFLL_PROD_ID IN ('1707','3906') THEN 'Branded' /* TPM240500005 TMN Proserm Improvement */
      WHEN PP_OTH.DTR_CHNL = 'Modern Trade' AND PP_OTH.RFLL_PROD_ID IN ('1707','3906') THEN 'Modern Trade' /* TPM240500005 TMN Proserm Improvement */
      WHEN PP_OTH.DTR_CHNL = 'Whole Sales'  AND PP_OTH.RFLL_PROD_ID = '1706' THEN 'Whole Sales'
      WHEN PP_OTH.DTR_CHNL = 'Other'        AND PP_OTH.RFLL_PROD_ID IN ('1707','3906') THEN 'Financial Service' /* TPM240500005 TMN Proserm Improvement */
      ELSE 'Other'
    END AS CHANNEL
   ,CASE WHEN PP_OTH.GW_PRTN_NM = '7-11' THEN '7-11'
         WHEN PP_OTH.GW_PRTN_NM = 'Central Retail' THEN 'FamilyMart'
         WHEN PP_OTH.GW_PRTN_NM IN ('BAAC' , 'BAY' , 'BBL' , 'BT' , 'Citibank' , 'GSB' , 'KBANK', 'KTB' , 'SCB' , 'TBANK' , 'TMB' , 'UOBT') THEN 'Bank'
    END AS SUB_CHANNEL

   ,PP_OTH.RFLL_OTH_SALE_AMT AS RFLL_AMNT
   ,PP_OTH.RFLL_OTH_SALE_UNT AS RFLL_TXN
FROM ${DB_AGG}.CLSTR_DAIL_PP_OTH AS PP_OTH
WHERE PP_OTH.RFLL_DT BETWEEN DATE'${DATE_DATE}' - 2 AND DATE'${DATE_DATE}';

CREATE LOCAL TEMPORARY TABLE TEMP_SUBR_RFLL_ALL ON COMMIT PRESERVE ROWS AS (
SELECT 
    PP_RFLL.RFLL_DT
   ,PP_RFLL.SUBR_ID
   ,CASE WHEN SIM.SUB_SEGMENT_NM IN ('Myanmar', 'Lao', 'Cambodia', 'Tourist') THEN SIM.SUB_SEGMENT_NM ELSE 'Mass' END AS SIM_TYPE
   ,PP_RFLL.RFLL_TYPE
   ,PP_RFLL.PROVNC_CD
   ,PP_RFLL.AMPHUR_CD
   ,PP_RFLL.TMBN_CD
   ,CASE WHEN PP_RFLL.CHANNEL = 'Moderntrade'  THEN 'Modern Trade' ELSE PP_RFLL.CHANNEL END AS CHANNEL
   ,PP_RFLL.SUB_CHANNEL
   ,PP_RFLL.RFLL_AMNT
   ,PP_RFLL.RFLL_TXN
FROM TEMP_SUBR_RFLL AS PP_RFLL
LEFT JOIN ${DB_AGG}.DIM_SUBR_PROFL AS SUBR
ON PP_RFLL.SUBR_ID = SUBR.SUBR_ID
LEFT JOIN ${DB_AGG}.DIM_SIM_SPCL_TYPE AS SIM
ON SUBR.SIM_SPCL_TYPE_CD = SIM.SIM_SPCL_TYPE_CD
) SEGMENTED BY hash(RFLL_DT, SUBR_ID) ALL NODES;

----------------------------------------------------------------------------------
---- Transform Data ----
----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_DAIL_PERF_PP_RFLL_CHNL ON COMMIT PRESERVE ROWS AS (
SELECT 
    RFLL.RFLL_DT AS DAY_ID
   ,CASE WHEN RFLL.SIM_TYPE IN ('Cambodia', 'Myanmar') THEN 'Migrant SIM'
         WHEN RFLL.SIM_TYPE IN ('Tourist') THEN 'Tourist SIM' 
         ELSE 'Mass SIM'
    END AS SIM_TYPE
   ,RFLL.RFLL_TYPE
   ,COALESCE(CLS.ZONE_EN,'unknown') AS REGION_NM
   ,COALESCE(CLS.PROVINCE_EN,'unknown') AS PROVINCE_EN
   ,COALESCE(CLS.AMPHUR_EN,'unknown') AS   AMPHUR_EN
   ,COALESCE(CLS.TUMBON_EN,'unknown') AS   TUMBON_EN
   ,RFLL.CHANNEL
   ,RFLL.SUB_CHANNEL
   ,SUM(RFLL.RFLL_AMNT) AS RFLL_AMNT
   ,SUM(RFLL.RFLL_TXN ) AS RFLL_CNT
   ,COUNT(DISTINCT CASE WHEN RFLL.RFLL_TXN > 0 THEN RFLL.SUBR_ID END) AS RFLL_NSUBR
FROM TEMP_SUBR_RFLL_ALL AS RFLL

LEFT JOIN TEMP_CLSTR_MAST AS CLS
ON  RFLL.PROVNC_CD <=> CLS.PROVINCE_CD
AND RFLL.AMPHUR_CD <=> CLS.AMPHUR_CD
AND RFLL.TMBN_CD   <=> CLS.TUMBON_CD

GROUP BY 1,2,3,4,5,6,7,8,9
ORDER BY 1,2,3,4,5,6,7,8,9
) SEGMENTED BY hash(DAY_ID, REGION_NM,PROVINCE_EN,AMPHUR_EN,TUMBON_EN) ALL NODES;


----------------------------------------------------------------------------------
---- Clear Data ----
----------------------------------------------------------------------------------
SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PP_RFLL_CHNL',DATE '${DATE_DATE}' - 2 ,DATE '${DATE_DATE}','true');

-------------------------------------------------------------------------
-- Insert Into Target Table : DAIL_PERF_PP_RFLL_CHNL
-------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     DAY_ID
    ,SIM_TYPE
    ,RFLL_TYPE
    ,REGION_NM
    ,PROVINCE_EN
    ,AMPHUR_EN
    ,TUMBON_EN
    ,CHANNEL
    ,SUB_CHANNEL
    ,RFLL_AMNT
    ,RFLL_CNT
    ,RFLL_NSUBR
    ,BUSINESS_DATE
)
SELECT
     DAY_ID
    ,SIM_TYPE
    ,RFLL_TYPE
    ,REGION_NM
    ,PROVINCE_EN
    ,AMPHUR_EN
    ,TUMBON_EN
    ,CHANNEL
    ,SUB_CHANNEL
    ,RFLL_AMNT
    ,RFLL_CNT
    ,RFLL_NSUBR
    ,DATE'${DATE_DATE}' AS BUSINESS_DATE
FROM TEMP_DAIL_PERF_PP_RFLL_CHNL;
