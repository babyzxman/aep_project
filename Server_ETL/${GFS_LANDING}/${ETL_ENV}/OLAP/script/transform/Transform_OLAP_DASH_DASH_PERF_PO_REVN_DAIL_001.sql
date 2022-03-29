/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_PERF_PO_REVN_DAIL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DASH_CVM_PERF_PO_REVN_DAIL
#  Team          :  BI
#  Developer     :  NARUEBEJ H.
#  SA            :  Tang
#  Description   :  PERFORMANCE POSTPAID Information Low DAILY
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_AGG_DASH}.PERF_PO_REVN_DAIL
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
		--SELECT CAST(DATE '2021-04-18'  AS TIMESTAMP) AS TM
		--UNION
		--SELECT CAST(DATE '2021-04-20'  AS TIMESTAMP)  AS TM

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
;



--DROP TABLE TEMP_CORP_M2M;

CREATE LOCAL TEMP TABLE TEMP_CORP_M2M  ON COMMIT PRESERVE ROWS AS
(

  SELECT SUBR_ID
  FROM ${DB_AGG}.SNP_DAIL_SUBR_PROFL AS A
  INNER JOIN ${DB_AGG}.DIM_OFFER AS B
  ON A.CURR_OFFER_ID = B.OFFER_ID
  INNER JOIN ${DB_AGG}.ODS_DEF_MAST_SRVC_TYPE  AS C
  ON B.PKG_CD = C.PACK_CD
  WHERE DT = date'${DATE_DATE}'
  --AND C.SRVC_TYPE = 'M2M'
  AND C.SUB_SRVC_TYPE = 'M2M'
  AND ACCT_TYPE_CD = 1
 -- AND ACCT_CLASS_CD = 'C'

)
;


------------------------------------------------------------------------------------------
--##  Revenue Cluster - Postpaid
------------------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TMP_REVN_SUM  ON COMMIT PRESERVE ROWS AS
(

SELECT
	   PO_REVN.DAY_ID
	 , CASE WHEN PO_REVN.ACCT_CLASS_CD = 'S' THEN 'SME'
	        WHEN PO_REVN.ACCT_CLASS_CD = 'C' THEN 'Corporate'
			ELSE 'Individual'  END AS ACCT_CLASS_NM
	 ,CASE WHEN D.SUBR_ID IS NOT NULL THEN 'Y' ELSE 'N' END AS M2M_FLG
     ,COALESCE(C.PP_ZONE_EN, 'unknown') AS REGION_NM


     --After Sharing
     ,SUM(
	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
           THEN (CAST(COALESCE(REVN,0) -(COALESCE(CONTNT_USG_AMNT,0) + COALESCE(CARRIER_BILLING_AMNT,0) ) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_NON_CPA) / 100)) +
                (CAST(COALESCE(CONTNT_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_CPA) / 100)) +
                (CAST(COALESCE(CARRIER_BILLING_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_CARRIER_BILLING) / 100))
           ELSE 0
      END

	  +

	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'S'
           THEN (CAST(COALESCE(REVN,0) -(COALESCE(CONTNT_USG_AMNT,0) + COALESCE(CARRIER_BILLING_AMNT,0) ) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_NON_CPA) / 100)) +
                (CAST(COALESCE(CONTNT_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_CPA) / 100)) +
                (CAST(COALESCE(CARRIER_BILLING_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_CARRIER_BILLING) / 100))
           ELSE 0
      END

	  +

	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'C'
           THEN (CAST(COALESCE(REVN,0) -(COALESCE(CONTNT_USG_AMNT,0) + COALESCE(CARRIER_BILLING_AMNT,0) ) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_NON_CPA) / 100)) +
                (CAST(COALESCE(CONTNT_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_CPA) / 100)) +
                (CAST(COALESCE(CARRIER_BILLING_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_CARRIER_BILLING) / 100))
           ELSE 0
      END
	  )
	  AS REVN

     --Fee Revenue
     ,SUM(
	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
           THEN (CAST(COALESCE(ONETIME_FEE_AMNT,0) + COALESCE(RCUR_FEE_AMNT,0)  + COALESCE(OTHER_FEE_AMNT,0) + COALESCE(CANCEL_FEE_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_NON_CPA) / 100))
           ELSE 0
      END

	  +

	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'S'
           THEN (CAST(COALESCE(ONETIME_FEE_AMNT,0) + COALESCE(RCUR_FEE_AMNT,0) + COALESCE(OTHER_FEE_AMNT,0) + COALESCE(CANCEL_FEE_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_NON_CPA) / 100))
           ELSE 0
      END

	  +

	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'C'
           THEN (CAST(COALESCE(ONETIME_FEE_AMNT,0) + COALESCE(RCUR_FEE_AMNT,0) + COALESCE(OTHER_FEE_AMNT,0) + COALESCE(CANCEL_FEE_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_NON_CPA) / 100))
           ELSE 0
      END
	  ) AS FEE_REVN

	 --VOICE Usage Revenue
     ,SUM(

	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
           THEN (CAST(COALESCE(VC_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_NON_CPA) / 100))
           ELSE 0
      END

	  +

	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'S'
           THEN (CAST(COALESCE(VC_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_NON_CPA) / 100))
           ELSE 0
      END

	  +

	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'C'
           THEN (CAST(COALESCE(VC_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_NON_CPA) / 100))
           ELSE 0
      END
	  ) AS VC_USG_REVN

	 --DATA Usage Revenue
     ,SUM(
	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
           THEN (CAST(COALESCE(DATA_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_NON_CPA) / 100))
           ELSE 0
      END

      +

	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'S'
           THEN (CAST(COALESCE(DATA_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_NON_CPA) / 100))
           ELSE 0
      END

	  +

	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'C'
           THEN (CAST(COALESCE(DATA_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_NON_CPA) / 100))
           ELSE 0
      END
	  ) AS DATA_USG_REVN


	--SMS
	 ,SUM(
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
                 THEN (CAST(COALESCE(SMS_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_NON_CPA) / 100))
                 ELSE 0
            END
            +
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'S'
                 THEN (CAST(COALESCE(SMS_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_NON_CPA) / 100))
                 ELSE 0
            END
	        +
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'C'
                 THEN (CAST(COALESCE(SMS_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_NON_CPA) / 100))
                 ELSE 0
            END
	  ) AS SMS_USG_REVN


    --MMS
	 ,SUM(
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
                 THEN (CAST(COALESCE(MMS_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_NON_CPA) / 100))
                 ELSE 0
            END
            +
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'S'
                 THEN (CAST(COALESCE(MMS_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_NON_CPA) / 100))
                 ELSE 0
            END
	        +
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'C'
                 THEN (CAST(COALESCE(MMS_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_NON_CPA) / 100))
                 ELSE 0
            END
	  ) AS MMS_USG_REVN

	--IR/IDD
	 ,SUM(
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
                 THEN (CAST(COALESCE(IR_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_NON_CPA) / 100))
                 ELSE 0
            END
            +
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'S'
                 THEN (CAST(COALESCE(IR_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_NON_CPA) / 100))
                 ELSE 0
            END
	        +
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'C'
                 THEN (CAST(COALESCE(IR_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_NON_CPA) / 100))
                 ELSE 0
            END
	  ) AS IRIDD_USG_REVN


	--CPA
		 ,SUM(
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
                 THEN (CAST(COALESCE(CONTNT_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_CPA) / 100))
                 ELSE 0
            END
            +
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'S'
                 THEN (CAST(COALESCE(CONTNT_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_CPA) / 100))
                 ELSE 0
            END
	        +
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'C'
                 THEN (CAST(COALESCE(CONTNT_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_CPA) / 100))
                 ELSE 0
            END
	  ) AS CPA_USG_REVN

	--DOB
			 ,SUM(
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
                 THEN (CAST(COALESCE(CARRIER_BILLING_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_CARRIER_BILLING) / 100))
                 ELSE 0
            END
            +
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'S'
                 THEN (CAST(COALESCE(CARRIER_BILLING_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_CARRIER_BILLING) / 100))
                 ELSE 0
            END
	        +
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'C'
                 THEN (CAST(COALESCE(CARRIER_BILLING_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_CARRIER_BILLING) / 100))
                 ELSE 0
            END
	  ) AS DOB_USG_REVN

	 --other usag
     ,SUM(
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
                 THEN (CAST(COALESCE(OTHER_USG_AMNT,0) + COALESCE(NRML_RERD_USG_AMNT,0) + COALESCE(RERD_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_NON_CPA) / 100))
                 ELSE 0
            END
            +
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'S'
                 THEN (CAST(COALESCE(OTHER_USG_AMNT,0) + COALESCE(NRML_RERD_USG_AMNT,0) + COALESCE(RERD_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_NON_CPA) / 100))
                 ELSE 0
            END
	        +
	        CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'C'
                 THEN (CAST(COALESCE(OTHER_USG_AMNT,0) + COALESCE(NRML_RERD_USG_AMNT,0) + COALESCE(RERD_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_NON_CPA) / 100))
                 ELSE 0
            END
	  ) AS OTH_USG_REVN



FROM ${DB_AGG}.DAIL_POP_SUBR_REVN_CLT AS PO_REVN

LEFT JOIN ${DB_AGG}.MAPP_REV_PO_SHARE AS PO_SHARE
ON PO_REVN.DAY_ID BETWEEN PO_SHARE.START_DATE AND PO_SHARE.END_DATE

LEFT JOIN TEMP_CLSTR_MAST AS C
ON  PO_REVN.PROVNC_CD  = C.PROVINCE_CD
AND PO_REVN.AMPHUR_CD  = C.AMPHUR_CD
AND PO_REVN.TMBN_CD    = C.TUMBON_CD

LEFT JOIN TEMP_CORP_M2M AS D
ON PO_REVN.SUBR_ID = D.SUBR_ID

WHERE PO_REVN.DAY_ID  IN (SELECT RUN_DATE FROM VOL_TEMP_DATE)
GROUP BY 1, 2, 3, 4

)
--WITH DATA PRIMARY INDEX (DAY_ID,ACCT_CLASS_NM,REGION_NM)
--ON COMMIT PRESERVE ROWS
;



------------------------------------------------------------------------------------------
--##  Topping
------------------------------------------------------------------------------------------
--DROP TABLE TMP_TOPPING_SUM ;


CREATE LOCAL TEMP TABLE TMP_TOPPING_SUM  ON COMMIT PRESERVE ROWS AS
(
	SELECT
	   DAY_ID
	 , ACCT_CLASS_NM
	 , M2M_FLG
     , REGION_NM
	 , SUM(REVN_AFT_SHRE) AS TOPP_REVN_AF_SHRE

    FROM ${DB_AGG_DASH}.PERF_PO_TOPPING_DAIL AS A

	INNER JOIN VOL_TEMP_DATE AS B
	ON A.DAY_ID = B.RUN_DATE

    GROUP BY 1,2,3,4

)
;



------------------------------------------------------------------------------------------
-- REVENUE
------------------------------------------------------------------------------------------
DELETE FROM ${DB_AGG_DASH}.PERF_PO_REVN_DAIL WHERE DAY_ID IN (SELECT RUN_DATE FROM VOL_TEMP_DATE);

INSERT INTO ${DB_AGG_DASH}.PERF_PO_REVN_DAIL

SELECT
  A.DAY_ID
, A.ACCT_CLASS_NM
, A.M2M_FLG
, COALESCE(A.REGION_NM ,'unknown') AS REGION_NM

, SUM(A.REVN                                      ) AS TOTL_REVN
, SUM(A.FEE_REVN - ZEROIFNULL(B.TOPP_REVN_AF_SHRE)) AS MAIN_FEE_REVN
, SUM(B.TOPP_REVN_AF_SHRE                         ) AS TOPPING_FEE_REVN
, SUM(A.VC_USG_REVN                               ) AS VC_PAYGO
, SUM(A.DATA_USG_REVN                             ) AS DATA_PAYGO
, SUM(A.SMS_USG_REVN                              ) AS SMS_PAYGO
, SUM(A.MMS_USG_REVN                              ) AS MMS_PAYGO
, SUM(A.IRIDD_USG_REVN                            ) AS IRIDD_PAYGO
, SUM(A.CPA_USG_REVN                              ) AS CPA_PAYGO
, SUM(A.DOB_USG_REVN                              ) AS DOB_PAYGO
, SUM(A.OTH_USG_REVN                              ) AS OTHR_PAYGO

, SUM(A.REVN - (  ZEROIFNULL(A.FEE_REVN) + ZEROIFNULL(A.VC_USG_REVN) + ZEROIFNULL(A.DATA_USG_REVN) + ZEROIFNULL(A.SMS_USG_REVN)
                + ZEROIFNULL(A.MMS_USG_REVN) + ZEROIFNULL(A.IRIDD_USG_REVN) + ZEROIFNULL(A.CPA_USG_REVN) + ZEROIFNULL(A.DOB_USG_REVN)
				+ ZEROIFNULL(A.OTH_USG_REVN)
                )) AS OTHR_REVN

,'${DATE_DATE}'::DATE AS DATE_DATE
,${EXECUTION_ID} AS EXECUTION_ID
,'${PROCESS_NAME}' PROCESS_NAME
,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME

FROM TMP_REVN_SUM AS A
LEFT JOIN TMP_TOPPING_SUM AS B
ON A.ACCT_CLASS_NM = B.ACCT_CLASS_NM
AND A.M2M_FLG = B.M2M_FLG
AND A.REGION_NM = B.REGION_NM
AND A.DAY_ID  = B.DAY_ID
GROUP BY 1, 2, 3, 4
;

