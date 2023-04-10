/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_DAIL_PERF_PP_TOPPING_CHNL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DAIL_PERF_PP_TOPPING_CHNL
#  Team          :  BI
#  Developer     :  Krailas S.
#  SA            :  
#  Description   :  Dtac Prepaid Performance
#  ----------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_AGG_DASH}.DAIL_PERF_PP_TOPPING_CHNL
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
---- PRE-VALIDATE SOURCE TABLE : FCT_DAIL_TOPPING -----
-----------------------------------------------------------------------------------
SELECT CASE WHEN CHECK_DATA = 0 THEN THROW_ERROR('FCT_DAIL_TOPPING as of '||'${DATE_DATE}'||'  Data date not ready.') END
FROM ( SELECT SUM(1) AS CHECK_DATA
       FROM ${DB_AGG}.FCT_DAIL_TOPPING
       WHERE DT = DATE '${DATE_DATE}'
	   AND A.ACCT_TYPE = 'Prepaid'
     ) FCT_DAIL_TOPPING ;
	 
	 
----------------------------------------------------------------------------------
---- PRE-VALIDATE SOURCE TABLE : MAPP_REV_PP_SHARE -----
-----------------------------------------------------------------------------------
SELECT CASE WHEN CHECK_DATA = 0 THEN THROW_ERROR('MAPP_REV_PP_SHARE as of '||'${DATE_DATE}'||'  Data date not ready.') END
FROM ( SELECT SUM(1) AS CHECK_DATA
       FROM ${DB_AGG}.MAPP_REV_PP_SHARE
       WHERE DT = DATE '${DATE_DATE}'
     ) MAPP_REV_PP_SHARE ;
	 
	 
-------------------------------------------------------------------------
-- MASTER
-------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TEMP_CLSTR_MAST ON COMMIT PRESERVE ROWS AS 
(
  SELECT PP_CLSTR_NM
		,PP_ZONE_CD
		,CASE WHEN PROVINCE_CD = -2 then 'BMA-East' 
			  WHEN PROVINCE_CD = -6 then 'NE-1' 
			  WHEN PROVINCE_CD = -8 then 'BMA-East' 
			  WHEN PROVINCE_CD = -9 then 'BMA-West' 
			  WHEN PROVINCE_CD = -11 then 'NE-2' 
			  ELSE PP_ZONE_EN
		 END AS PP_ZONE_EN
		,PP_REGION_EN
		,PO_CLSTR_CD
		,PO_CLSTR_NM
		,PO_ZONE_CD
		,CASE WHEN PROVINCE_CD = -2 then 'BMA-East' 
			  WHEN PROVINCE_CD = -6 then 'NE-1' 
			  WHEN PROVINCE_CD = -8 then 'BMA-East' 
			  WHEN PROVINCE_CD = -9 then 'BMA-West' 
			  WHEN PROVINCE_CD = -11 then 'NE-2' 
			  ELSE PO_ZONE_EN
		 END AS PO_ZONE_EN
		,PO_REGION_EN
		,PROVINCE_CD
		,PROVINCE_EN
		,PROVINCE_TH
		,AMPHUR_CD
		,AMPHUR_EN
		,AMPHUR_TH
		,TUMBON_CD
		,TUMBON_EN
		,TUMBON_TH
	
	FROM ${DB_AGG}.CLSTR_MAST
);	

-------------------------------------------------------------------------
-- CLEAR DATA --
-------------------------------------------------------------------------
SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PP_TOPPING_CHNL',DATE '${DATE_DATE}'-2,DATE '${DATE_DATE}','true');


------------------------------------------------------------------------------------------
-- TOPPING BY CHANNEL
------------------------------------------------------------------------------------------

INSERT INTO ${DB_AGG_DASH}.DAIL_PERF_PP_TOPPING_CHNL
SELECT
A.DT AS DAY_ID
, ACCT_TYPE   

, Coalesce(A.SIM_TYPE, 'Mass SIM') AS SIM_TYPE
, Coalesce(C.PP_ZONE_EN ,'unknown') AS REGION_NM	
, Coalesce(C.PROVINCE_EN , 'unknown') AS PROVINCE_EN
, CASE 
   WHEN A.ACCT_TYPE = 'Prepaid' AND CHNL_GRP = 'Sale' AND CHNL_CAT IN ('Others') THEN 'Recurring' 
   WHEN A.ACCT_TYPE = 'Prepaid' AND CHNL_CAT IN ('Machine') THEN 'Sale' 	 
   WHEN A.ACCT_TYPE = 'Prepaid' AND CHNL_GRP = 'Self Service' AND CHNL_CAT = 'Retail Sales' THEN 'Sale' -- FIX SEFT SERVICE RETAIL
   ELSE CHNL_GRP 
  END AS CHNL_GRP
, CASE 
    WHEN ACCT_TYPE = 'Postpaid' AND CHNL_CAT IN ('Key Account', 'Machine', 'Retail Sales') THEN 'Others' 
    WHEN ACCT_TYPE = 'Prepaid'  AND CHNL_CAT IN ('Machine') THEN 'Branded' 
    ELSE CHNL_CAT 
  END AS CHNL_CAT
, CASE 
    WHEN CHNL_CAT = 'Digital' AND CHNL_TYPE = 'dtac app' THEN 'DTAC APP' 
    WHEN CHNL_CAT = 'Digital' AND CHNL_SYSTEM = 'Static' THEN 'DTAC APP' 
    WHEN CHNL_CAT = 'Digital' AND Upper(CHNL_TYPE) LIKE '%SMS%' THEN 'SMS URL' 
    WHEN CHNL_CAT = 'Digital' AND Upper(CHNL_TYPE) LIKE '%PROMO-END%' THEN 'SMS URL' 
    WHEN CHNL_CAT = 'Digital' AND Upper(CHNL_TYPE) LIKE '%SEM%' THEN 'SEM'
    ELSE 'Other'
  END AS SUB_CHNL
, A.PKG_GRP
, A.VALIDITY   
, SUM(Cast(Coalesce(A.REVN_AMT,0) AS DECIMAL(20,4))) AS REVN_AMNT
, SUM(Cast((Cast(Coalesce(A.REVN_AMT,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PP_SHARE.INDI_NON_CPA AS  DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4))) AS REVN_AFTR_AMNT
, SUM(A.NO_TXN) AS TXN_CNT

FROM ${DB_AGG}.FCT_DAIL_TOPPING AS A
LEFT JOIN TEMP_CLSTR_MAST AS C 
ON A.PROVNC_CD = C.PROVINCE_CD
AND A.AMPHUR_CD = C.AMPHUR_CD 
AND A.TMBN_CD = C.TUMBON_CD
LEFT JOIN ${DB_AGG}.MAPP_REV_PP_SHARE AS PP_SHARE 
ON A.DT BETWEEN PP_SHARE.START_DATE AND PP_SHARE.END_DATE

WHERE Upper(A.PKG_NM) NOT LIKE '%INSTALLMENT%'
	AND Upper(A.PKG_NM) NOT LIKE '%DV_FINANCING%'
	AND A.REVN_AMT <> 0
	AND A.ACCT_TYPE = 'Prepaid'
	AND A.DT BETWEEN '${DATE_DATE}'::DATE -2 AND '${DATE_DATE}'::DATE
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
;