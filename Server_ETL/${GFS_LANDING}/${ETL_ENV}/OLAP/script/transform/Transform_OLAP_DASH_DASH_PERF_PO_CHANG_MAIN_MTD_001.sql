/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_PERF_PO_CHANG_MAIN_MTD_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DASH_CVM_PERF_PO_CHANG_MAIN_MTD
#  Team          :  BI
#  Developer     :  NARUEBEJ H.
#  SA            :  Tang
#  Description   :  PERFORMANCE POSTPAID Information Low DAILY
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_DASH}.PERF_PO_CHANG_MAIN_MTD
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_DASH}     =  DTPVTA_DASH
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       NARUEBEJ H.          2021-08-26         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/



------------------------------------------------------------------------------------------
-- MTD - CHANGE MAIN
------------------------------------------------------------------------------------------
TRUNCATE TABLE ${DB_AGG_DASH}.PERF_PO_CHANG_MAIN_MTD;

INSERT INTO ${DB_AGG_DASH}.PERF_PO_CHANG_MAIN_MTD

(
SELECT B.MNTH_ID_TXT
, B.MTD_MNTH_ID
, B.MTD_DATE

, 'Postpaid' AS ACCT_TYPE

, ACCT_CLASS_NM
, M2M_FLG
, REGION_NM
, UPSL_CHNL_TYPE
, DVC_FLG AS DVC_BUNDLE_FLG
, RETENTION_FLG

, CHNG_MAIN_REASON --##20210302
, IN_BASKET_FLG    --##20210302

,SUM(A2F_UPSELL_NSUBR   ) AS A2F_UPSELL_NSUBR
,SUM(A2F_DOWNSELL_NSUBR ) AS A2F_DOWNSELL_NSUBR
,SUM(A2F_MAINTAIN_NSUBR ) AS A2F_MAINTAIN_NSUBR
,SUM(A2F_UPSELL_REVN    ) AS A2F_UPSELL_REVN
,SUM(A2F_DOWNSELL_REVN  ) AS A2F_DOWNSELL_REVN
,SUM(A2F_MAINTAIN_REVN  ) AS A2F_MAINTAIN_REVN
,SUM(F2F_UPSELL_NSUBR   ) AS F2F_UPSELL_NSUBR
,SUM(F2F_DOWNSELL_NSUBR ) AS F2F_DOWNSELL_NSUBR
,SUM(F2F_MAINTAIN_NSUBR ) AS F2F_MAINTAIN_NSUBR
,SUM(F2F_UPSELL_REVN    ) AS F2F_UPSELL_REVN
,SUM(F2F_DOWNSELL_REVN  ) AS F2F_DOWNSELL_REVN
,SUM(F2F_MAINTAIN_REVN  ) AS F2F_MAINTAIN_REVN
,'${DATE_DATE}'::DATE AS BUSINESS_DATE
,${EXECUTION_ID} AS EXECUTION_ID
,'${PROCESS_NAME}' PROCESS_NAME
,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME

FROM ${DB_AGG_DASH}.PERF_PO_CHANG_MAIN_DAIL AS A
INNER JOIN ${DB_STAGE}.VOL_TEMP_RUN_DATE_LST AS B
ON A.DAY_ID = B.RUN_DATE
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12

)
--WITH DATA
--PRIMARY INDEX (MNTH_ID_TXT, MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, M2M_FLG, REGION_NM,UPSL_CHNL_TYPE)
;

INSERT INTO ${DB_AGG_DASH}.PERF_PO_CHANG_MAIN_MTD
SELECT B.MNTH_ID_TXT
, B.MNTH_ID AS MTD_MNTH_ID
, B.MAX_RUN_DATE AS MTD_DATE

, 'Postpaid' AS ACCT_TYPE

, ACCT_CLASS_NM
, M2M_FLG
, REGION_NM
, UPSL_CHNL_TYPE
, DVC_FLG
, RETENTION_FLG
, CHNG_MAIN_REASON --##20210302
, IN_BASKET_FLG    --##20210302

,0 AS A2F_UPSELL_NSUBR
,0 AS A2F_DOWNSELL_NSUBR
,0 AS A2F_MAINTAIN_NSUBR
,0 AS A2F_UPSELL_REVN
,0 AS A2F_DOWNSELL_REVN
,0 AS A2F_MAINTAIN_REVN
,0 AS F2F_UPSELL_NSUBR
,0 AS F2F_DOWNSELL_NSUBR
,0 AS F2F_MAINTAIN_NSUBR
,0 AS F2F_UPSELL_REVN
,0 AS F2F_DOWNSELL_REVN
,0 AS F2F_MAINTAIN_REVN
,'${DATE_DATE}'::DATE AS BUSINESS_DATE
,${EXECUTION_ID} AS EXECUTION_ID
,'${PROCESS_NAME}' PROCESS_NAME
,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME

FROM
(
   SELECT
      ACCT_CLASS_NM
    , M2M_FLG
    , REGION_NM
    , UPSL_CHNL_TYPE
    , DVC_FLG
    , RETENTION_FLG
	, CHNG_MAIN_REASON --##20210302
    , IN_BASKET_FLG    --##20210302

   FROM
       (
         SELECT ACCT_CLASS_NM
         FROM ${DB_AGG_DASH}.PERF_PO_CHANG_MAIN_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND ACCT_CLASS_NM IS NOT NULL
         GROUP BY 1
       ) AS A
       CROSS JOIN
       (
         SELECT M2M_FLG
         FROM ${DB_AGG_DASH}.PERF_PO_CHANG_MAIN_DAIL
         WHERE DAY_ID >= DATE '2021-01-01'
         AND M2M_FLG IS NOT NULL
         GROUP BY 1
       ) AS B
       CROSS JOIN
       (
         SELECT REGION_NM
         FROM ${DB_AGG_DASH}.PERF_PO_CHANG_MAIN_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND REGION_NM IS NOT NULL
         GROUP BY 1
       ) AS D
	   CROSS JOIN
       (
         SELECT UPSL_CHNL_TYPE
         FROM ${DB_AGG_DASH}.PERF_PO_CHANG_MAIN_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND UPSL_CHNL_TYPE IS NOT NULL
         GROUP BY 1
       ) AS C
	   CROSS JOIN
       (
         SELECT DVC_FLG
         FROM ${DB_AGG_DASH}.PERF_PO_CHANG_MAIN_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND DVC_FLG IS NOT NULL
         GROUP BY 1
       ) AS E
	   CROSS JOIN
       (
         SELECT RETENTION_FLG
         FROM ${DB_AGG_DASH}.PERF_PO_CHANG_MAIN_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND RETENTION_FLG IS NOT NULL
         GROUP BY 1
       ) AS F
	   CROSS JOIN
       (
         SELECT CHNG_MAIN_REASON
         FROM ${DB_AGG_DASH}.PERF_PO_CHANG_MAIN_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND CHNG_MAIN_REASON IS NOT NULL
         GROUP BY 1
       ) AS G
	   CROSS JOIN
       (
         SELECT IN_BASKET_FLG
         FROM ${DB_AGG_DASH}.PERF_PO_CHANG_MAIN_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND IN_BASKET_FLG IS NOT NULL
         GROUP BY 1
       ) AS H
) AS A
CROSS JOIN ${DB_STAGE}.VOL_TEMP_RUN_DATE_LST_TMP AS B
;

