/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_DAIL_PERF_PP_ACTV_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DAIL_PERF_PP_ACTV
#  Team          :  BI
#  Developer     :  Krailas S.
#  SA            :  
#  Description   :  Dtac Prepaid Performance
#  ----------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_AGG_DASH}.DAIL_PERF_PP_ACTV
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
---- PRE-VALIDATE SOURCE TABLE : CVM_PP_ALL_DAIL -----
-----------------------------------------------------------------------------------
SELECT CASE WHEN CHECK_DATA = 0 THEN THROW_ERROR('CVM_PP_ALL_DAIL as of '||'${DATE_DATE}'||'  Data date not ready.') END
FROM ( SELECT SUM(1) AS CHECK_DATA
       FROM ${DB_AGG}.CVM_PP_ALL_DAIL
       WHERE DT = DATE '${DATE_DATE}'
     ) CVM_PP_ALL_DAIL ;
	 

-------------------------------------------------------------------------
-- CLEAR DATA --
-------------------------------------------------------------------------
SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PP_ACTV',DATE '${DATE_DATE}'-2,DATE '${DATE_DATE}','true');


------------------------------------------------------------------------------------------
-- ACTIVE
------------------------------------------------------------------------------------------

INSERT INTO ${DB_AGG_DASH}.DAIL_PERF_PP_ACTV
SELECT
	A.DAY_ID
	, CASE
		WHEN A.SIM_TYPE = 'Tourist' THEN 'Tourist SIM'
		WHEN A.SIM_TYPE IN ('Cambodia', 'Lao', 'Myanmar') THEN 'Migrant SIM'
		ELSE 'Mass SIM'
	END AS SIM_TYPE
	, A.REGION                        
	, A.PROVNC AS PROVINCE_EN

	, SUM(COALESCE(A.SALE_GROSSADD,0) +  COALESCE(A.PORTIN_GROSSADD,0) ) AS GROSSADD            
	, SUM(A.SALE_GROSSADD      ) AS SALE_GROSSADD              
	, SUM(A.PORTIN_GROSSADD    ) AS PORTIN_GROSSADD            

	, SUM(A.CHURN              ) AS CHURN
	, SUM(A.CLSE_CHURN_CNT     ) AS CLSE_CHURN_CNT
	, SUM(A.FRC_CHURN_CNT      ) AS FRC_CHURN_CNT
	, SUM(A.PORT_OUT_CNT       ) AS PORT_OUT_CNT
	, SUM(A.PO2PP_CNT          ) AS PO2PP_CNT
	, SUM(A.SLNT90D_CNT        ) AS SLNT90D_CNT
	, SUM(A.REJOINER_CNT       ) AS REJOINER_CNT

	, SUM(A.ACTL_DUR_MOU       ) AS ACTL_DUR_MOU
	, SUM(A.DATA_MB            ) AS DATA_MB

	, SUM(A.ACTV_TELENOR_NSUBR ) AS ACTV_TELENOR_NSUBR       
	, SUM(A.MTD_ACTIVE_CALLER  ) AS MTD_ACTIVE_CALLER 
		   
	, SUM(A.ACTIVE_CALLER      ) AS ACTIVE_CALLER            
	, SUM(A.VOICE_CALLER       ) AS VOICE_CALLER             
	, SUM(A.DATA_CALLER        ) AS DATA_CALLER              

FROM ${DB_AGG}.CVM_PP_ALL_DAIL A
WHERE A.DAY_ID BETWEEN '${DATE_DATE}'::DATE -2 AND '${DATE_DATE}'::DATE
GROUP BY 1, 2, 3, 4
;