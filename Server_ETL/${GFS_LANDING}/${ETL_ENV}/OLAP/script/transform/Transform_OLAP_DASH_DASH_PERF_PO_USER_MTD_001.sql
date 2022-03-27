/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_PERF_PO_USER_MTD_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DASH_CVM_PERF_PO_USER_MTD
#  Team          :  BI
#  Developer     :  NARUEBEJ H.
#  SA            :  Tang
#  Description   :  PERFORMANCE POSTPAID Information Low DAILY
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_DASH}.PERF_PO_USER_MTD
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
-- MTD - USER
------------------------------------------------------------------------------------------
TRUNCATE TABLE ${DB_AGG_DASH}.PERF_PO_USER_MTD;

INSERT INTO ${DB_AGG_DASH}.PERF_PO_USER_MTD
(
SELECT B.MNTH_ID_TXT
, B.MTD_MNTH_ID
, B.MTD_DATE

, 'Postpaid' AS ACCT_TYPE

, ACCT_CLASS_NM
, M2M_FLG
, REGION_NM
, AOU_BAND
, ARPU_BAND --##20210302

,sum(CASE WHEN A.DAY_ID = B.MTD_DATE THEN A.ACTV_TELENOR_NSUBR ELSE 0 END)  as ACTV_TELENOR_NSUBR
,sum(CASE WHEN A.DAY_ID = B.MTD_DATE THEN A.ACTV_CALLER        ELSE 0 END)  as ACTV_CALLER
,sum(CASE WHEN A.DAY_ID = B.MTD_DATE THEN A.VC_CALLER          ELSE 0 END)  as VC_CALLER
,sum(CASE WHEN A.DAY_ID = B.MTD_DATE THEN A.DATA_CALLER        ELSE 0 END)  as DATA_CALLER
,sum(CASE WHEN A.DAY_ID = B.MTD_DATE THEN A.MTD_ACTV_TELENOR_REVN ELSE 0 END) AS MTD_ACTV_TELENOR_REVN  --##20210302

--,sum(A.GROSSADD_NSUBR        )  as GROSSADD_NSUBR
--,sum(A.SALE_GROSSADD_NSUBR   )  as SALE_GROSSADD_NSUBR
--,sum(A.PORTIN_GROSSADD_NSUBR )  as PORTIN_GROSSADD_NSUBR
--,sum(A.PP2PO_GROSSADD_NSUBR  )  as PP2PO_GROSSADD_NSUBR
--,sum(A.CHURN_NSUBR           )  as CHURN_NSUBR
--,sum(A.CLOSE_CHURN_NSUBR     )  as CLOSE_CHURN_NSUBR
--,sum(A.PORTOUT_CHURN_NSUBR   )  as PORTOUT_CHURN_NSUBR
--,sum(A.PO2PP_CHURN_NSUBR     )  as PO2PP_CHURN_NSUBR
--,sum(A.FORCED_CHURN_NSUBR    )  as FORCED_CHURN_NSUBR

,'${DATE_DATE}'::DATE AS BUSINESS_DATE
,${EXECUTION_ID} AS EXECUTION_ID
,'${PROCESS_NAME}' PROCESS_NAME
,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME

FROM ${DB_AGG_DASH}.PERF_PO_USER_DAIL AS A
--INNER JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
--ON A.DAY_ID = B.MAX_RUN_DATE
INNER JOIN ${DB_STAGE}.VOL_TEMP_RUN_DATE_LST AS B
ON A.DAY_ID = B.RUN_DATE
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9

)
--WITH DATA
--PRIMARY INDEX (MNTH_ID_TXT, MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, M2M_FLG, REGION_NM)
;

INSERT INTO ${DB_AGG_DASH}.PERF_PO_USER_MTD
SELECT B.MNTH_ID_TXT
, B.MTD_MNTH_ID
, B.MTD_DATE

, 'Postpaid' AS ACCT_TYPE

, ACCT_CLASS_NM
, M2M_FLG
, REGION_NM
, AOU_BAND
, ARPU_BAND --##20210302
, 0 as ACTV_TELENOR_NSUBR
, 0 as ACTV_CALLER
, 0 as VC_CALLER
, 0 as DATA_CALLER
, 0 AS MTD_ACTV_TELENOR_REVN
--, 0 as GROSSADD_NSUBR
--, 0 as SALE_GROSSADD_NSUBR
--, 0 as PORTIN_GROSSADD_NSUBR
--, 0 as PP2PO_GROSSADD_NSUBR
--, 0 as CHURN_NSUBR
--, 0 as CLOSE_CHURN_NSUBR
--, 0 as PORTOUT_CHURN_NSUBR
--, 0 as PO2PP_CHURN_NSUBR
--, 0 as FORCED_CHURN_NSUBR

FROM
(
   SELECT
      ACCT_CLASS_NM
    , M2M_FLG
    , REGION_NM
    , AOU_BAND
    , ARPU_BAND --##20210302
   FROM
       (
         SELECT ACCT_CLASS_NM
         FROM ${DB_AGG_DASH}.PERF_PO_USER_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND ACCT_CLASS_NM IS NOT NULL
         GROUP BY 1
       ) AS A
       CROSS JOIN
       (
         SELECT M2M_FLG
         FROM ${DB_AGG_DASH}.PERF_PO_USER_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND M2M_FLG IS NOT NULL
         GROUP BY 1
       ) AS B
       CROSS JOIN
       (
         SELECT REGION_NM
         FROM ${DB_AGG_DASH}.PERF_PO_USER_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND REGION_NM IS NOT NULL
         GROUP BY 1
       ) AS D
       CROSS JOIN
       (
         SELECT AOU_BAND
         FROM ${DB_AGG_DASH}.PERF_PO_USER_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND AOU_BAND IS NOT NULL
         GROUP BY 1
       ) AS E
       CROSS JOIN
       (
         SELECT ARPU_BAND
         FROM ${DB_AGG_DASH}.PERF_PO_USER_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND ARPU_BAND IS NOT NULL
         GROUP BY 1
       ) AS F
) AS A
CROSS JOIN ${DB_STAGE}.VOL_TEMP_RUN_DATE_LST AS B
;

