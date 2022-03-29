/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_PERF_PO_OUTFLOW_MTD_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DASH_CVM_PERF_PO_REVN_DAIL
#  Team          :  BI
#  Developer     :  NARUEBEJ H.
#  SA            :  Tang
#  Description   :  PERFORMANCE POSTPAID Information Low DAILY
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_DASH}.PERF_PO_OUTFLOW_MTD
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
-- MTD - OUTFLOW
------------------------------------------------------------------------------------------
TRUNCATE TABLE ${DB_AGG_DASH}.PERF_PO_OUTFLOW_MTD;

INSERT INTO ${DB_AGG_DASH}.PERF_PO_OUTFLOW_MTD

SELECT B.MNTH_ID_TXT
, B.MTD_MNTH_ID
, B.MTD_DATE
, 'Postpaid' AS ACCT_TYPE
, ACCT_CLASS_NM
, M2M_FLG
, REGION_NM
, AOU_BAND
, ARPU_BAND
--, SWOF_TYPE
, OUTFLOW_TYPE
, OUTFLOW_SUB_TYPE
, SUM(CASE WHEN OUTFLOW_TYPE = 'Voluntary Churn' THEN CHURN_NSUBR
           WHEN OUTFLOW_TYPE = 'Involuntary Churn' THEN CHURN_NSUBR
           WHEN OUTFLOW_TYPE = 'First Stop Bill' THEN STOP_BILL_NSUBR
           WHEN OUTFLOW_TYPE = 'Reconnect' THEN RECON_STOP_BILL_NSUBR * -1  END) AS CHURN_NSUBR
, SUM(CASE WHEN OUTFLOW_TYPE = 'Voluntary Churn' THEN CHURN_REVN
           WHEN OUTFLOW_TYPE = 'Involuntary Churn' THEN CHURN_REVN
		   WHEN OUTFLOW_TYPE = 'First Stop Bill' THEN STOP_BILL_REVN
           WHEN OUTFLOW_TYPE = 'Reconnect' THEN RECON_STOP_BILL_REVN * -1  END) AS CHURN_REVN

--, SUM(STOP_BILL_NSUBR       ) AS STOP_BILL_NSUBR
--, SUM(STOP_BILL_REVN        ) AS STOP_BILL_REVN
--, SUM(RECON_STOP_BILL_NSUBR ) AS RECON_STOP_BILL_NSUBR
--, SUM(RECON_STOP_BILL_REVN  ) AS RECON_STOP_BILL_REVN

,'${DATE_DATE}'::DATE AS BUSINESS_DATE
,${EXECUTION_ID} AS EXECUTION_ID
,'${PROCESS_NAME}' PROCESS_NAME
,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME

FROM ${DB_AGG_DASH}.PERF_PO_OUTFLOW_DAIL AS A
INNER JOIN ${DB_STAGE}.VOL_TEMP_RUN_DATE_LST AS B
ON A.DAY_ID = B.RUN_DATE

GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11

--WITH DATA
--PRIMARY INDEX (MNTH_ID_TXT, MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, M2M_FLG, REGION_NM, AOU_BAND, ARPU_BAND)
;


INSERT INTO ${DB_AGG_DASH}.PERF_PO_OUTFLOW_MTD

SELECT B.MNTH_ID_TXT
, B.MNTH_ID AS MTD_MNTH_ID
, B.MAX_RUN_DATE AS MTD_DATE

, 'Postpaid' AS ACCT_TYPE

, ACCT_CLASS_NM
, M2M_FLG
, REGION_NM
, AOU_BAND
, ARPU_BAND
, OUTFLOW_TYPE
, OUTFLOW_SUB_TYPE

, 0 AS CHURN_NSUBR
, 0  AS CHURN_REVN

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
    , AOU_BAND
    , ARPU_BAND
    , OUTFLOW_TYPE
    , OUTFLOW_SUB_TYPE

   FROM
       (
         SELECT ACCT_CLASS_NM
         FROM ${DB_AGG_DASH}.PERF_PO_OUTFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND ACCT_CLASS_NM IS NOT NULL
         GROUP BY 1
       ) AS A
       CROSS JOIN
       (
         SELECT M2M_FLG
         FROM ${DB_AGG_DASH}.PERF_PO_OUTFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND M2M_FLG IS NOT NULL
         GROUP BY 1
       ) AS B
       CROSS JOIN
       (
         SELECT REGION_NM
         FROM ${DB_AGG_DASH}.PERF_PO_OUTFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND REGION_NM IS NOT NULL
         GROUP BY 1
       ) AS D
       CROSS JOIN
       (
         SELECT AOU_BAND
         FROM ${DB_AGG_DASH}.PERF_PO_OUTFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND AOU_BAND IS NOT NULL
         GROUP BY 1
       ) AS F
       CROSS JOIN
       (
         SELECT ARPU_BAND
         FROM ${DB_AGG_DASH}.PERF_PO_OUTFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND ARPU_BAND IS NOT NULL
         GROUP BY 1
       ) AS G
      CROSS JOIN
      (
        SELECT OUTFLOW_TYPE
        FROM ${DB_AGG_DASH}.PERF_PO_OUTFLOW_DAIL
        WHERE DAY_ID >= DATE '2020-01-01'
        AND OUTFLOW_TYPE IS NOT NULL
        GROUP BY 1
      ) AS H
       CROSS JOIN
       (
         SELECT OUTFLOW_SUB_TYPE
         FROM ${DB_AGG_DASH}.PERF_PO_OUTFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND OUTFLOW_SUB_TYPE IS NOT NULL
         GROUP BY 1
       ) AS I
) AS A
CROSS JOIN ${DB_STAGE}.VOL_TEMP_RUN_DATE_LST_TMP AS B
;


INSERT INTO ${DB_AGG_DASH}.PERF_PO_OUTFLOW_MTD

SELECT B.MNTH_ID_TXT
, B.MNTH_ID AS MTD_MNTH_ID
, B.MAX_RUN_DATE AS MTD_DATE

, 'Postpaid' AS ACCT_TYPE

, ACCT_CLASS_NM
, M2M_FLG
, REGION_NM
, AOU_BAND
, ARPU_BAND
, OUTFLOW_TYPE
, OUTFLOW_SUB_TYPE

, 0 AS CHURN_NSUBR
, 0  AS CHURN_REVN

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
    , AOU_BAND
    , ARPU_BAND
    , OUTFLOW_TYPE
    , OUTFLOW_SUB_TYPE

   FROM
       (
         SELECT ACCT_CLASS_NM
         FROM ${DB_AGG_DASH}.PERF_PO_OUTFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND ACCT_CLASS_NM IS NOT NULL
         GROUP BY 1
       ) AS A
       CROSS JOIN
       (
         SELECT M2M_FLG
         FROM ${DB_AGG_DASH}.PERF_PO_OUTFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND M2M_FLG IS NOT NULL
         GROUP BY 1
       ) AS B
       CROSS JOIN
       (
         SELECT REGION_NM
         FROM ${DB_AGG_DASH}.PERF_PO_OUTFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND REGION_NM IS NOT NULL
         GROUP BY 1
       ) AS D
       CROSS JOIN
       (
         SELECT AOU_BAND
         FROM ${DB_AGG_DASH}.PERF_PO_OUTFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND AOU_BAND IS NOT NULL
         GROUP BY 1
       ) AS F
       CROSS JOIN
       (
         SELECT ARPU_BAND
         FROM ${DB_AGG_DASH}.PERF_PO_OUTFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND ARPU_BAND IS NOT NULL
         GROUP BY 1
       ) AS G
      CROSS JOIN
      (
        SELECT OUTFLOW_TYPE
        FROM ${DB_AGG_DASH}.PERF_PO_OUTFLOW_DAIL
        WHERE DAY_ID >= DATE '2020-01-01'
        AND OUTFLOW_TYPE IS NOT NULL
        GROUP BY 1
      ) AS H
       CROSS JOIN
       (
         SELECT OUTFLOW_SUB_TYPE
         FROM ${DB_AGG_DASH}.PERF_PO_OUTFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND OUTFLOW_SUB_TYPE IS NOT NULL
         GROUP BY 1
       ) AS I
) AS A
CROSS JOIN ${DB_STAGE}.VOL_TEMP_RUN_DATE_LST_TMP AS B
;

