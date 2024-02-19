/*#######################################################################
# Script        :  Transform_OLAP_DASH_DASH_DAIL_PERF_PP_5G_001.sql
# Project       :  DTAC - AEP
# Process name  :  DASH_DAIL_PERF_PP_5G
# Team          :  BI
# Developer     :  Watcharin Ko.
# SA            :
# Description   :  Performanc Prepaid 5G
# --------------------------------------------------------------------
# Purpose       :  SQL Script to load data 5G for preapid report
# Source Table  :  DTPVTA.SNP_DAIL_SUBR_PROFL
#                  DTPVTA.DIM_DVC
#                  DTPVTA.ODS_DEF_CLSTR_MAST_POPP
#                  DTPVTA.DIM_PKG_SPLMNTRY
#                  DTPVTA.DAIL_USG_5G
#                  DTPVTA.CLSTR_DAIL_SUBR_PP_REVN_TTL
#                  ${DB_BASE}.DWR_SBSCRPN_DEVICE_HIST
#                  DTPVTA.FCT_DAIL_DVC_SELL
# Target Table  :  ${DB_AGG_DASH}.DAIL_PERF_PP_5G
# ---------------------------------------------------------------------
# DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DATE_DATE}   = BUSINESS DATE
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_DASH} =  DTPVTA_DASH
# ---------------------------------------------------------------------
# Change History:
# Changed By         Date               Descriptions
# ---------------------------------------------------------------------
# Watcharin Ko.      2023-04-26         Initial Version
# ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS TEMP_DAIL_PERF_PP_5G;
CREATE LOCAL TEMP TABLE TEMP_DAIL_PERF_PP_5G ON COMMIT PRESERVE ROWS AS 
(
SELECT 
     DT AS DAY_ID
    ,SIM_TYPE
    ,REGION_NM
    ,PROVINCE_EN
    ,AMPHUR_EN
    ,TUMBON_EN
    ,COALESCE(SWON_PARTNER_CHNL,'Others') AS CHANNEL
    ,CASE WHEN SWON_PARTNER_CD = '50002602' THEN '7-11' END AS SUB_CHANNEL
    ,COUNT(SUBR_ID) AS NO_OF_ACTV
    ,SUM(CASE WHEN DVC_5G_FLAG = 'Y' THEN 1 ELSE 0 END) AS NO_OF_5G_DVC
    ,SUM(CASE WHEN PKG_5G_PROVIS_FLAG = 'Y' THEN 1 ELSE 0 END) AS NO_OF_PKG_5G_PROVIS
    
    ,SUM(CASE WHEN USG_5G_FLAG = 'Y' THEN 1 ELSE 0 END) AS NO_OF_5G_USG
    ,SUM(CASE WHEN INMNTH_USG_5G_FLAG = 'Y' THEN 1 ELSE 0 END) AS NO_OF_5G_USG_INMNTH
    ,SUM(CASE WHEN ROLLNG_30D_USG_5G_FLAG = 'Y' THEN 1 ELSE 0 END) AS NO_OF_5G_USG_ROLLNE_30D
    
    ,SUM(CASE WHEN AOU_DAY >= 30 AND CHANG_DVC_FLAG = 'Y' THEN 1 ELSE 0 END) AS NO_OF_DVC_CHANG
    ,SUM(CASE WHEN AOU_DAY >= 30 AND CHANG_DVC_5G_FLAG = 'Y' THEN 1 ELSE 0 END) AS NO_OF_5G_DVC_CHANG
    ,SUM(CASE WHEN CHANG_DTAC_DVC_FLAG = 'Y' THEN 1 ELSE 0 END) AS NO_OF_DTAC_DVC_CHANG
    ,SUM(CASE WHEN CHANG_DTAC_DVC_5G_FLAG = 'Y' THEN 1 ELSE 0 END) AS NO_OF_DTAC_5G_DVC_CHANG
    
    ,SUM(USG_5G_KB) AS USG_5G_KB
    ,SUM(INMNTH_USG_5G_KB) AS INMNTH_USG_5G_KB
    ,SUM(ROLLNG_30D_USG_5G_KB) AS ROLLNG_30D_USG_5G_KB
    
    ,SUM(REVN_AF_SHAR_AMNT) AS REVN_AF_SHAR_AMNT
    ,SUM(INMNTH_REVN_AF_SHAR_AMNT) AS INMNTH_REVN_AF_SHAR_AMNT
    ,SUM(ROLLNG_30D_REVN_AF_SHAR_AMNT) AS ROLLNG_30D_REVN_AF_SHAR_AMNT

FROM ${DB_AGG_DASH}.DAIL_SUBR_PREF_5G
WHERE DT BETWEEN DATE'${DATE_DATE}' - 1 AND DATE'${DATE_DATE}'
AND ACCT_TYPE_CD = 0 -- Prepaid
GROUP BY 1,2,3,4,5,6,7,8
ORDER BY 1,2,3,4,5,6,7,8
) SEGMENTED BY HASH(DAY_ID,SIM_TYPE,REGION_NM,PROVINCE_EN) ALL NODES;

--# CLEAR DATA
SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PP_5G',  DATE'${DATE_DATE}'-1 , DATE'${DATE_DATE}','true');
-----------------------------------------------------------
-- INSERT TO TARGET TABLE
-----------------------------------------------------------
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    DAY_ID
   ,SIM_TYPE
   ,CHANNEL
   ,SUB_CHANNEL
   ,REGION_NM
   ,PROVINCE_EN
   ,AMPHUR_EN
   ,TUMBON_EN
   ,NO_OF_ACTV
   ,NO_OF_5G_DVC
   ,NO_OF_PKG_5G_PROVIS
   ,NO_OF_5G_USG
   ,NO_OF_5G_USG_INMNTH
   ,NO_OF_5G_USG_ROLLNE_30D
   ,NO_OF_DVC_CHANG
   ,NO_OF_5G_DVC_CHANG
   ,NO_OF_DTAC_DVC_CHANG
   ,NO_OF_DTAC_5G_DVC_CHANG
   ,USG_5G_KB
   ,INMNTH_USG_5G_KB
   ,ROLLNG_30D_USG_5G_KB
   ,REVN_AF_SHAR_AMNT
   ,INMNTH_REVN_AF_SHAR_AMNT
   ,ROLLNG_30D_REVN_AF_SHAR_AMNT

   ,BUSINESS_DATE

)
SELECT
    DAY_ID
   ,SIM_TYPE
   ,CHANNEL
   ,SUB_CHANNEL
   ,REGION_NM
   ,PROVINCE_EN
   ,AMPHUR_EN
   ,TUMBON_EN
   ,NO_OF_ACTV
   ,NO_OF_5G_DVC
   ,NO_OF_PKG_5G_PROVIS
   ,NO_OF_5G_USG
   ,NO_OF_5G_USG_INMNTH
   ,NO_OF_5G_USG_ROLLNE_30D
   ,NO_OF_DVC_CHANG
   ,NO_OF_5G_DVC_CHANG
   ,NO_OF_DTAC_DVC_CHANG
   ,NO_OF_DTAC_5G_DVC_CHANG
   ,USG_5G_KB
   ,INMNTH_USG_5G_KB
   ,ROLLNG_30D_USG_5G_KB
   ,REVN_AF_SHAR_AMNT
   ,INMNTH_REVN_AF_SHAR_AMNT
   ,ROLLNG_30D_REVN_AF_SHAR_AMNT

   ,DATE'${DATE_DATE}' AS BUSINESS_DATE

FROM TEMP_DAIL_PERF_PP_5G;

