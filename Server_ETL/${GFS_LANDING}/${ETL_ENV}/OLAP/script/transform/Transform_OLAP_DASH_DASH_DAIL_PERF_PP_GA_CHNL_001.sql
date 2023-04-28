/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_DAIL_PERF_PP_GA_CHNL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DASH_DAIL_PERF_PP_GA_CHNL
#  Team          :  BI
#  Developer     :  Kanokwan R.
#  SA            :
#  Description   :  Dtac Prepaid Performance
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_AGG_DASH}.DAIL_PERF_PP_GA_CHNL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_DASH} =  DTPVTA_DASH
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  -----------------------------------------------------------
#  Kanokwan R.      2023-03-14         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
----------------------------------------------------------------------------------
---- PRE-VALIDATE SOURCE TABLE : DAIL_PP_SUBR_GA -----
-----------------------------------------------------------------------------------
SELECT CASE WHEN CHECK_DATA = 0 THEN THROW_ERROR('DAIL_PP_SUBR_GA as of '||'${DATE_DATE}'||'  Data date not ready.') END
FROM ( SELECT SUM(1) AS CHECK_DATA
       FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_GA
       WHERE SWON_DT = DATE '${DATE_DATE}'
     ) DAIL_PP_SUBR_GA ;

-----------------------------------------------------------
-- CLEAR DATA --
-----------------------------------------------------------
SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PP_GA_CHNL',LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}', -1))+1,DATE '${DATE_DATE}','true');

------------------------------------------------------------------------------------------
-- PREPAID GA
------------------------------------------------------------------------------------------
-- GrossAdd and APxx must alway full month
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
--INSERT INTO ${DB_AGG_DASH}.DAIL_PERF_PP_GA_CHNL
(
    DAY_ID
   ,SIM_TYPE
   ,CHANNEL
   ,REGION_NM
   ,PROVINCE_EN
   ,GROSSADD
   ,SALE_GROSSADD
   ,PORTIN_GROSSADD
   ,AP_GROSSADD
   ,AP_SALE_GROSSADD
   ,AP_PORTIN_GROSSADD
   ,AP1D_NEW_GA
   ,AP1D_NEW_SALE_GA
   ,AP1D_NEW_PORTIN_GA
   ,AP1D50_NEW_GA
   ,AP1D50_NEW_SALE_GA
   ,AP1D05_NEW_PORTIN_GA
   ,AP30D_NEW_GA
   ,AP30D_NEW_SALE_GA
   ,AP30D_NEW_PORTIN_GA
   ,BUSINESS_DATE
)
SELECT SWON_DT AS DAY_ID
      ,CASE WHEN SIM_TYPE IN ('Cambodia','Myanmar') THEN 'Migrant SIM'
            WHEN SIM_TYPE IN ('Tourist')            THEN 'Tourist SIM'
            ELSE 'Mass SIM'
        END AS SIM_TYPE
      ,CHANNEL
      ,COALESCE(ZONE_EN,'unknown') AS REGION_NM
      ,COALESCE(PROVINCE_EN,'unknown') AS PROVINCE_EN
      ,SUM(1) AS GROSSADD
      ,SUM(CASE WHEN SWON_TYPE = 'Sale'                             THEN 1 ELSE 0 END) AS SALE_GROSSADD
      ,SUM(CASE WHEN SWON_TYPE = 'Port In'                          THEN 1 ELSE 0 END) AS PORTIN_GROSSADD
      ,SUM(CASE WHEN AP_FLAG   = 'AP 01D'                           THEN 1 ELSE 0 END) AS AP_GROSSADD
      ,SUM(CASE WHEN SWON_TYPE = 'Sale'    AND AP_FLAG = 'AP 01D'   THEN 1 ELSE 0 END) AS AP_SALE_GROSSADD
      ,SUM(CASE WHEN SWON_TYPE = 'Port In' AND AP_FLAG = 'AP 01D'   THEN 1 ELSE 0 END) AS AP_PORTIN_GROSSADD
      ,SUM(COALESCE(AP1D_ANYPRC_FLAG, 0))                                              AS AP1D_NEW_GA
      ,SUM(CASE WHEN SWON_TYPE = 'Sale'    AND AP1D_ANYPRC_FLAG = 1 THEN 1 ELSE 0 END) AS AP1D_NEW_SALE_GA
      ,SUM(CASE WHEN SWON_TYPE = 'Port In' AND AP1D_ANYPRC_FLAG = 1 THEN 1 ELSE 0 END) AS AP1D_NEW_PORTIN_GA
      ,SUM(COALESCE(AP1D50_FLAG, 0))                                                   AS AP1D50_NEW_GA
      ,SUM(CASE WHEN SWON_TYPE = 'Sale'    AND AP1D50_FLAG = 1      THEN 1 ELSE 0 END) AS AP1D50_NEW_SALE_GA
      ,SUM(CASE WHEN SWON_TYPE = 'Port In' AND AP1D50_FLAG = 1      THEN 1 ELSE 0 END) AS AP1D05_NEW_PORTIN_GA
      ,SUM(COALESCE(AP30D_FLAG, 0))                                                    AS AP30D_NEW_GA
      ,SUM(CASE WHEN SWON_TYPE = 'Sale'    AND AP30D_FLAG = 1       THEN 1 ELSE 0 END) AS AP30D_NEW_SALE_GA
      ,SUM(CASE WHEN SWON_TYPE = 'Port In' AND AP30D_FLAG = 1       THEN 1 ELSE 0 END) AS AP30D_NEW_PORTIN_GA
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_GA AS A 
WHERE SWON_MNTH_ID = '${MONTH_ID}' 
GROUP BY 1, 2, 3, 4, 5
ORDER BY 1, 2, 3, 4, 5
;
