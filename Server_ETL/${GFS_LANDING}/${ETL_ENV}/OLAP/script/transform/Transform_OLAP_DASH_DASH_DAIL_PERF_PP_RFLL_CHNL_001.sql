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
#  Krailas S.      2023-03-14         Initial Version
#  ----------------------------------------------------------------------
########################################################################*/



----------------------------------------------------------------------------------
---- PRE-VALIDATE SOURCE TABLE : CVM_PP_RFLL_DAIL -----
-----------------------------------------------------------------------------------
SELECT CASE WHEN CHECK_DATA = 0 THEN THROW_ERROR('CVM_PP_RFLL_DAIL as of '||'${DATE_DATE}'||'  Data date not ready.') END
FROM ( SELECT SUM(1) AS CHECK_DATA
       FROM ${DB_AGG}.CVM_PP_RFLL_DAIL
       WHERE DT = DATE '${DATE_DATE}'
     ) CVM_PP_RFLL_DAIL ;
	 

-------------------------------------------------------------------------
-- CLEAR DATA --
-------------------------------------------------------------------------
SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PP_RFLL_CHNL',DATE '${DATE_DATE}'-2,DATE '${DATE_DATE}','true');


------------------------------------------------------------------------------------------
-- PREPAID REFLL
------------------------------------------------------------------------------------------


INSERT INTO ${DB_AGG_DASH}.DAIL_PERF_PP_RFLL_CHNL
SELECT
	A.DAY_ID
	, CASE 
		WHEN A.SIM_TYPE IN ('Cambodia', 'Myanmar') THEN 'Migrant SIM' 
		WHEN A.SIM_TYPE IN ('Tourist') THEN 'Tourist SIM' 
		ELSE 'Mass SIM' 
	  END AS SIM_TYPE
	, CASE WHEN A.CHANNEL = 'Wholesales' THEN 'Whole Sales' ELSE A.CHANNEL END AS CHANNEL
	, COALESCE(A.REGION ,'unknown')  AS REGION_NM	
	, COALESCE(A.PROVNC , 'unknown') AS PROVINCE_EN
	, SUM(A.RFLL_AMNT)  AS RFLL_AMNT
	, SUM(A.RFLL_CNT)   AS RFLL_CNT
	, SUM(A.RFLL_NSUBR) AS RFLL_NSUBR                    
	 
FROM ${DB_AGG}.CVM_PP_RFLL_DAIL A
WHERE A.DAY_ID BETWEEN '${DATE_DATE}'::DATE -2 AND '${DATE_DATE}'::DATE
GROUP BY 1, 2, 3, 4, 5
;