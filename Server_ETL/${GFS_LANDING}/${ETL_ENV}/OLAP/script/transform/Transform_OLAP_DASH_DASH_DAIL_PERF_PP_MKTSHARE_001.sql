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

-----------------------------------------------------------
-- CLEAR DATA --
-----------------------------------------------------------
SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PP_MKTSHARE','${DATE_DATE}','${DATE_DATE}','true');

------------------------------------------------------------------------------------------
-- MARKET SHARE (IC Callers GA)
------------------------------------------------------------------------------------------
--INSERT INTO ${DB_AGG_DASH}.DAIL_PERF_PP_MKTSHARE
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID,
 MKTSHARE_FLG,
 REGION_NM,
 PROVINCE_EN,
 DTAC_GA_NSUBR,
 AIS_GA_NSUBR,
 TM_GA_NSUBR,
 BUSINESS_DATE
)
SELECT IC.DAY_ID
	 ,CAST('GA IC Caller' AS VARCHAR(100)) AS MKTSHARE_FLG
	 ,COALESCE(ZONE_EN     , 'unknown' ) AS REGION_NM	
	 ,COALESCE(PROVNC_NM   , 'unknown' ) AS PROVINCE_EN
	 ,SUM(DTAC_GA_NSUBR) AS DTAC_GA_NSUBR
	 ,SUM(AIS_GA_NSUBR ) AS AIS_GA_NSUBR
	 ,SUM(TM_GA_NSUBR  ) AS TM_GA_NSUBR
	 ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_AGG_DASH}.RPT_DAIL_IC_CALLER_GA AS IC
WHERE IC.DAY_ID = '${DATE_DATE}'::DATE 
AND IC.PROVNC_NM <> 'UNKNOWN'
GROUP BY 1, 2, 3, 4
ORDER BY 1, 2, 3, 4
;

------------------------------------------------------------------------------------------
-- MARKET SHARE (IC Callers)
------------------------------------------------------------------------------------------
--INSERT INTO ${DB_AGG_DASH}.DAIL_PERF_PP_MKTSHARE
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID,
 MKTSHARE_FLG,
 REGION_NM,
 PROVINCE_EN,
 DTAC_GA_NSUBR,
 AIS_GA_NSUBR,
 TM_GA_NSUBR,
 BUSINESS_DATE
)
SELECT IC.DAY_ID
	  ,'IC Caller' AS MKTSHARE_FLG
	  ,COALESCE(ZONE_EN     , 'unknown' ) AS REGION_NM	
	  ,COALESCE(PROVNC_NM   , 'unknown' ) AS PROVINCE_EN
	  ,SUM(DTAC_NSUBR) AS DTAC_NSUBR
	  ,SUM(AIS_NSUBR ) AS AIS_NSUBR
	  ,SUM(TM_NSUBR  ) AS TM_NSUBR
	 ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_AGG_DASH}.RPT_DAIL_IC_CALLER AS IC
WHERE IC.DAY_ID = '${DATE_DATE}'::DATE
AND IC.PROVNC_NM <>'UNKNOWN'
GROUP BY 1, 2, 3, 4
ORDER BY 1, 2, 3, 4
;
