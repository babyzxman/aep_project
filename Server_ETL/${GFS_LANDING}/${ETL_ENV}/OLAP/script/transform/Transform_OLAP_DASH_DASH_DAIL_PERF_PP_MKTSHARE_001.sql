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
-----------------------------------------------------------
-- CLEAR DATA --
-----------------------------------------------------------
SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PP_MKTSHARE',DATE '${DATE_DATE}'-2,DATE '${DATE_DATE}','true');

------------------------------------------------------------------------------------------
-- MARKET SHARE (IC Callers GA)
------------------------------------------------------------------------------------------
INSERT INTO ${DB_AGG_DASH}.DAIL_PERF_PP_MKTSHARE
(
 DAY_ID,
 MKTSHARE_FLG,
 REGION_NM,
 PROVINCE_EN,
 DTAC_GA_NSUBR,
 AIS_GA_NSUBR,
 TM_GA_NSUBR
)
SELECT IC.DAY_ID
	 ,CAST('GA IC Caller' AS VARCHAR(100)) AS MKTSHARE_FLG
	 ,COALESCE(ZONE_EN     , 'unknown' ) AS REGION_NM	
	 ,COALESCE(PROVNC_NM   , 'unknown' ) AS PROVINCE_EN
	 ,SUM(DTAC_GA_NSUBR) AS DTAC_GA_NSUBR
	 ,SUM(AIS_GA_NSUBR ) AS AIS_GA_NSUBR
	 ,SUM(TM_GA_NSUBR  ) AS TM_GA_NSUBR

FROM ${DB_AGG_DASH}.RPT_DAIL_IC_CALLER_GA AS IC
WHERE IC.DAY_ID BETWEEN '${DATE_DATE}'::DATE -2 AND '${DATE_DATE}'::DATE  
AND IC.PROVNC_NM <> 'UNKNOWN'
GROUP BY 1, 2, 3, 4
;

------------------------------------------------------------------------------------------
-- MARKET SHARE (IC Callers)
------------------------------------------------------------------------------------------
INSERT INTO ${DB_AGG_DASH}.DAIL_PERF_PP_MKTSHARE
(
 DAY_ID,
 MKTSHARE_FLG,
 REGION_NM,
 PROVINCE_EN,
 DTAC_GA_NSUBR,
 AIS_GA_NSUBR,
 TM_GA_NSUBR
)
SELECT IC.DAY_ID
	  ,'IC Caller' AS MKTSHARE_FLG
	  ,COALESCE(ZONE_EN     , 'unknown' ) AS REGION_NM	
	  ,COALESCE(PROVNC_NM   , 'unknown' ) AS PROVINCE_EN
	  ,SUM(DTAC_NSUBR) AS DTAC_NSUBR
	  ,SUM(AIS_NSUBR ) AS AIS_NSUBR
	  ,SUM(TM_NSUBR  ) AS TM_NSUBR

FROM ${DB_AGG_DASH}.RPT_DAIL_IC_CALLER AS IC
WHERE IC.DAY_ID BETWEEN '${DATE_DATE}'::DATE -2 AND '${DATE_DATE}'::DATE
AND IC.PROVNC_NM <>'UNKNOWN'
GROUP BY 1, 2, 3, 4
;
