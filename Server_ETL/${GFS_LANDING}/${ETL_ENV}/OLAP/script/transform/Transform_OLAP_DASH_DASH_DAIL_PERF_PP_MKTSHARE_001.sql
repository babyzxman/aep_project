/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_DAIL_PERF_PP_MKTSHARE_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DASH_DAIL_PERF_PP_MKTSHARE
#  Team          :  BI
#  Developer     :  Kanokwan R.
#  SA            :  
#  Description   :  Dtac Prepaid Performance
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_AGG_DASH}.DAIL_PERF_PP_MKTSHARE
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
#  Watcharin KO.    2024-01-08         Add column AMPHUR_EN,TUMBON_EN
#  ---------------------------------------------------------------------
########################################################################*/

----------------------------------------------------------------------------------
---- PRE-VALIDATE SOURCE TABLE : RPT_DAIL_IC_CALLER_GA -----
-----------------------------------------------------------------------------------
SELECT CASE WHEN CHECK_DATA = 0 THEN THROW_ERROR('RPT_DAIL_IC_CALLER_GA as of '||'${DATE_DATE}'||'  Data date not ready.') END
FROM ( SELECT SUM(1) AS CHECK_DATA
       FROM ${DB_AGG_DASH}.RPT_DAIL_IC_CALLER_GA
       WHERE DAY_ID = DATE '${DATE_DATE}'
     ) RPT_DAIL_IC_CALLER_GA ;


----------------------------------------------------------------------------------
---- PRE-VALIDATE SOURCE TABLE : RPT_DAIL_IC_CALLER -----
-----------------------------------------------------------------------------------
SELECT CASE WHEN CHECK_DATA = 0 THEN THROW_ERROR('RPT_DAIL_IC_CALLER as of '||'${DATE_DATE}'||'  Data date not ready.') END
FROM ( SELECT SUM(1) AS CHECK_DATA
       FROM ${DB_AGG_DASH}.RPT_DAIL_IC_CALLER
       WHERE DAY_ID = DATE '${DATE_DATE}'
     ) RPT_DAIL_IC_CALLER ;


-----------------------------------------------------------------------------------
--# merge MARKET SHARE (IC Callers & IC Callers GA)
-----------------------------------------------------------------------------------
DROP TABLE IF EXISTS TEMP_IC_CALLER;
CREATE LOCAL TEMP TABLE TEMP_IC_CALLER ON COMMIT PRESERVE ROWS AS (
SELECT 
    IC.DAY_ID
   ,CAST('GA IC Caller' AS VARCHAR(100)) AS MKTSHARE_FLG
   ,COALESCE(IC.ZONE_EN     , 'unknown' ) AS REGION_NM
   ,COALESCE(IC.PROVINCE_EN , 'unknown' ) AS PROVINCE_EN
   ,COALESCE(IC.AMPHUR_EN , 'unknown' ) AS AMPHUR_EN
   ,COALESCE(IC.TUMBON_EN , 'unknown' ) AS TUMBON_EN
   ,SUM(IC.DTAC_GA_NSUBR) AS DTAC_GA_NSUBR
   ,SUM(IC.AIS_GA_NSUBR ) AS AIS_GA_NSUBR
   ,SUM(IC.TM_GA_NSUBR  ) AS TM_GA_NSUBR

FROM ${DB_AGG_DASH}.RPT_DAIL_IC_CALLER_GA AS IC
WHERE IC.DAY_ID = '${DATE_DATE}'::DATE
AND IC.PROVNC_NM <> 'UNKNOWN'
GROUP BY 1,2,3,4,5,6

UNION ALL

SELECT
    IC.DAY_ID
   ,'IC Caller' AS MKTSHARE_FLG
   ,COALESCE(IC.ZONE_EN   , 'unknown' ) AS REGION_NM
   ,COALESCE(IC.PROVINCE_EN , 'unknown' ) AS PROVINCE_EN
   ,COALESCE(IC.AMPHUR_EN , 'unknown' ) AS AMPHUR_EN
   ,COALESCE(IC.TUMBON_EN , 'unknown' ) AS TUMBON_EN
   ,SUM(IC.DTAC_NSUBR) AS DTAC_NSUBR
   ,SUM(IC.AIS_NSUBR ) AS AIS_NSUBR
   ,SUM(IC.TM_NSUBR  ) AS TM_NSUBR

FROM ${DB_AGG_DASH}.RPT_DAIL_IC_CALLER AS IC
WHERE IC.DAY_ID = '${DATE_DATE}'::DATE
AND IC.PROVNC_NM <>'UNKNOWN'
GROUP BY 1,2,3,4,5,6
ORDER BY 1,2,3,4,5,6
) ;

-----------------------------------------------------------
-- CLEAR DATA --
-----------------------------------------------------------
SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PP_MKTSHARE','${DATE_DATE}','${DATE_DATE}','true');

------------------------------------------------------------------------------------------
-- MARKET SHARE (IC Callers & IC Callers GA)
------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    DAY_ID
   ,MKTSHARE_FLG
   ,REGION_NM
   ,PROVINCE_EN
   ,AMPHUR_EN
   ,TUMBON_EN
   ,DTAC_GA_NSUBR
   ,AIS_GA_NSUBR
   ,TM_GA_NSUBR
   ,BUSINESS_DATE
)
SELECT 
    DAY_ID
   ,MKTSHARE_FLG
   ,REGION_NM
   ,PROVINCE_EN
   ,AMPHUR_EN
   ,TUMBON_EN
   ,DTAC_GA_NSUBR
   ,AIS_GA_NSUBR
   ,TM_GA_NSUBR
   ,DATE'${DATE_DATE}' AS BUSINESS_DATE
FROM TEMP_IC_CALLER;
