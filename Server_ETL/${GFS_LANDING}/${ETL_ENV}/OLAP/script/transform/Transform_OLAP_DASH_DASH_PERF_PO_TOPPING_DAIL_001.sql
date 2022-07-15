/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_PERF_PO_TOPPING_DAIL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DASH_CVM_PERF_PO_TOPPING_DAIL
#  Team          :  BI
#  Developer     :  NARUEBEJ H.
#  SA            :  Tang
#  Description   :  PERFORMANCE POSTPAID Information Low DAILY
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_AGG_DASH}.PERF_PO_TOPPING_DAIL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_DASH}     =  DTPVTA_DASH
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       NARUEBEJ H.          2021-08-26         Initial Version
#  2.0       NARUEBEJ H.          2022-06-21         Add USSD212 Sub-Channel
#  ---------------------------------------------------------------------
########################################################################*/


------------------------------------------------------------------------------------------
--## Running Date
------------------------------------------------------------------------------------------
--CREATE VOLATILE TABLE VOL_TEMP_DATE AS
CREATE LOCAL TEMP TABLE VOL_TEMP_DATE  ON COMMIT PRESERVE ROWS AS
(

	SELECT
		TS::DATE AS RUN_DATE
		,CAST(TO_CHAR(TS::DATE, 'YYYYMM') AS INT) AS MNTH_ID
		, (TS - EXTRACT(DAY FROM TS)+1)::DATE AS FIRST_DATE_OF_MNTH

	FROM (
        ----##NORMAL
		SELECT CAST(((date'${DATE_DATE}')) AS TIMESTAMP)  AS TM

		--##FIXED
		--SELECT CAST(DATE '2021-04-21'  AS TIMESTAMP) AS TM
		--UNION
		--SELECT CAST(DATE '2021-04-23'  AS TIMESTAMP)  AS TM

	) AS T
	TIMESERIES TS AS '1 DAY' OVER (ORDER BY TM)
)
;


SELECT * FROM VOL_TEMP_DATE ORDER BY RUN_DATE;


--========================================================================================
--## MAIN ETL
--========================================================================================

------------------------------------------------------------------------------------------
--## [STEP 1.1] SOURCE : CHECK PROCESS
------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
-- PROFILE
------------------------------------------------------------------------------------------
--DROP TABLE TEMP_CLSTR_MAST;

--CREATE VOLATILE TABLE TEMP_CLSTR_MAST AS
CREATE LOCAL TEMP TABLE TEMP_CLSTR_MAST  ON COMMIT PRESERVE ROWS AS
(

--##20210219
 SELECT
 PP_CLSTR_NM
,PP_ZONE_CD
,CASE
        WHEN PROVINCE_CD = -2 then 'BMA-East'
        WHEN PROVINCE_CD = -6 then 'NE-1'
        WHEN PROVINCE_CD = -8 then 'BMA-East'
        WHEN PROVINCE_CD = -9 then 'BMA-West'
        WHEN PROVINCE_CD = -11 then 'NE-2'
  ELSE PP_ZONE_EN END AS PP_ZONE_EN
,PP_REGION_EN
,PO_CLSTR_CD
,PO_CLSTR_NM
,PO_ZONE_CD
,CASE
        WHEN PROVINCE_CD = -2 then 'BMA-East'
        WHEN PROVINCE_CD = -6 then 'NE-1'
        WHEN PROVINCE_CD = -8 then 'BMA-East'
        WHEN PROVINCE_CD = -9 then 'BMA-West'
        WHEN PROVINCE_CD = -11 then 'NE-2'
  ELSE PO_ZONE_EN END AS PO_ZONE_EN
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
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18

)
--WITH DATA
--PRIMARY INDEX ( PROVINCE_CD ,AMPHUR_CD ,TUMBON_CD )
--ON COMMIT PRESERVE ROWS
;


--CREATE MULTISET VOLATILE TABLE TEMP_CORP_M2M AS
CREATE LOCAL TEMP TABLE TEMP_CORP_M2M  ON COMMIT PRESERVE ROWS AS
(

  SELECT SUBR_ID
  FROM ${DB_AGG}.SNP_DAIL_SUBR_PROFL AS A
  INNER JOIN ${DB_AGG}.DIM_OFFER AS B
  ON A.CURR_OFFER_ID = B.OFFER_ID
  INNER JOIN ${DB_AGG}.ODS_DEF_MAST_SRVC_TYPE  AS C
  ON B.PKG_CD = C.PACK_CD
  WHERE DT = date'${DATE_DATE}'
 -- AND C.SRVC_TYPE = 'M2M'
  AND C.SUB_SRVC_TYPE = 'M2M'
  AND ACCT_TYPE_CD = 1
 -- AND ACCT_CLASS_CD = 'C'

)
;



--CREATE VOLATILE TABLE TEMP_DIM_PROD AS
CREATE LOCAL TEMP TABLE TEMP_DIM_PROD  ON COMMIT PRESERVE ROWS AS
(

 SELECT PKG_CD
	  , CYCL_TYPE
 FROM (
		 SELECT PKG_CD
		 , CYCL_TYPE
		 , ROW_NUMBER() OVER(PARTITION BY PKG_CD ORDER BY PKG_EXPR_DT DESC, BLPD_NM DESC) AS RNK
		 FROM ${DB_AGG}.DIM_PROD
	  ) AS X
 WHERE RNK = 1
)
;



------------------------------------------------------------------------------------------
-- TOPPING
------------------------------------------------------------------------------------------

DELETE FROM ${DB_AGG_DASH}.PERF_PO_TOPPING_DAIL
WHERE DAY_ID IN (SELECT RUN_DATE FROM VOL_TEMP_DATE);

INSERT INTO ${DB_AGG_DASH}.PERF_PO_TOPPING_DAIL
  SELECT DT AS DAY_ID
  ,  CASE    WHEN ACCT_CLASS_CD = 'C' THEN 'Corporate'
  	         WHEN ACCT_CLASS_CD = 'S' THEN 'SME'
  	 ELSE 'Individual' END  AS ACCT_CLASS_NM
  , CASE WHEN E.SUBR_ID IS NOT NULL THEN 'Y' ELSE 'N' END AS M2M_FLG
  , COALESCE(C.PP_ZONE_EN ,'unknown') AS REGION_NM
  , CHNL_GRP AS GROUP_CHNL

  , CASE
      WHEN ACCT_TYPE = 'Postpaid' AND CHNL_CAT IN ('Key Account', 'Machine', 'Retail Sales') THEN 'Others'
      ELSE CHNL_CAT
    END AS MAIN_CHNL

  , CASE
     WHEN CHNL_CAT = 'Digital' AND CHNL_TYPE = 'dtac app' THEN 'DTAC APP'
     WHEN CHNL_CAT = 'Digital' AND CHNL_SYSTEM = 'Static' THEN 'DTAC APP'
     WHEN CHNL_CAT = 'Digital' AND UPPER(CHNL_TYPE) LIKE '%SMS%' THEN 'SMS URL'
     WHEN CHNL_CAT = 'Digital' AND UPPER(CHNL_TYPE) LIKE '%PROMO-END%' THEN 'SMS URL'
     WHEN CHNL_CAT = 'Digital' AND UPPER(CHNL_TYPE) LIKE '%SEM%' THEN 'SEM'
     WHEN CHNL_CAT = 'CMT+CMP' AND CHNL_TYPE = 'PDCMPMKT' THEN '*500'
     WHEN CHNL_CAT = 'CMT+CMP' AND CHNL_TYPE = 'USD103MM' THEN 'UMB'
     WHEN CHNL_CAT = 'CMT+CMP' AND CHNL_TYPE = 'USSD212'  THEN '*212'
     WHEN CHNL_CAT = 'CMT+CMP' AND CHNL_TYPE = 'USSD222'  THEN '*222'
	 --##20210219
	 WHEN CHNL_CAT = 'Branded' THEN CHNL_TYPE
     ELSE 'Other'
   END AS SUB_CHNL


  , A.PKG_GRP
  , A.VALIDITY
  , CASE WHEN F.CYCL_TYPE = 'Recurring' THEN 'Y' ELSE 'N' END AS RECURRING_FLG

  , SUM(A.REVN_AMT) AS REVN_AMT

  , SUM(
      CASE

	       WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
	            THEN Cast((Cast(Coalesce(A.REVN_AMT,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PO_SHARE.INDI_NON_CPA AS DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4))
  	       WHEN ACCT_CLASS_CD = 'S'
	            THEN CAST((CAST(COALESCE(A.REVN_AMT,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PO_SHARE.SME_NON_CPA AS DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4))
  	       WHEN ACCT_CLASS_CD = 'C'
	            THEN CAST((CAST(COALESCE(A.REVN_AMT,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PO_SHARE.CORP_NON_CPA AS DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4))
      END
    ) AS REVN_AF_SHRE

  , SUM(A.NO_TXN) AS TXN_CNT
	,'${DATE_DATE}'::DATE AS DATE_DATE
	,${EXECUTION_ID} AS EXECUTION_ID
	,'${PROCESS_NAME}' PROCESS_NAME
	,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME

  FROM  ${DB_AGG}.FCT_DAIL_TOPPING AS A

  LEFT JOIN TEMP_CLSTR_MAST AS C
  ON  A.PROVNC_CD = C.PROVINCE_CD
  AND A.AMPHUR_CD = C.AMPHUR_CD
  AND A.TMBN_CD   = C.TUMBON_CD


  LEFT JOIN ${DB_AGG}.MAPP_REV_PO_SHARE AS PO_SHARE
  ON A.DT BETWEEN PO_SHARE.START_DATE AND PO_SHARE.END_DATE

  LEFT JOIN TEMP_CORP_M2M AS E
  ON A.SUBR_ID = E.SUBR_ID

  LEFT JOIN TEMP_DIM_PROD AS F
  ON A.PKG_CD = F.PKG_CD

  WHERE (UPPER(A.PKG_NM) NOT LIKE '%INSTALLMENT%' AND  UPPER(A.PKG_NM) NOT LIKE '%DV_FINANCING%')
  AND A.REVN_AMT <> 0
  AND A.DT  IN (SELECT RUN_DATE FROM VOL_TEMP_DATE)
  AND ACCT_TYPE = 'Postpaid'
  GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
;

