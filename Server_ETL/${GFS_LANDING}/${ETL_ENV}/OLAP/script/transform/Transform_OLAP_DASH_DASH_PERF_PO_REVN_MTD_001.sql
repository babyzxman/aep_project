/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_PERF_PO_REVN_MTD_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DASH_CVM_PERF_PO_REVN_MTD
#  Team          :  BI
#  Developer     :  NARUEBEJ H.
#  SA            :  Tang
#  Description   :  PERFORMANCE POSTPAID Information Low DAILY
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_AGG_DASH}.PERF_PO_REVN_MTD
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
-- EXPORT REVENUE
------------------------------------------------------------------------------------------
TRUNCATE TABLE ${DB_AGG_DASH}.PERF_PO_REVN_MTD;

INSERT INTO ${DB_AGG_DASH}.PERF_PO_REVN_MTD

SELECT B.MNTH_ID_TXT
, B.MTD_MNTH_ID
, B.MTD_DATE

, 'Postpaid' AS ACCT_TYPE

, A.ACCT_CLASS_NM
, A.M2M_FLG
, A.REGION_NM
, SUM(TOTL_REVN       ) AS TOTL_REVN
, SUM(MAIN_FEE_REVN   ) AS MAIN_FEE_REVN
, SUM(TOPPING_FEE_REVN) AS TOPPING_FEE_REVN
, SUM(VC_PAYGO        ) AS VC_PAYGO_REVN
, SUM(DATA_PAYGO      ) AS DATA_PAYGO_REVN
, SUM(SMS_PAYGO       ) AS SMS_PAYGO_REVN
, SUM(MMS_PAYGO       ) AS MMS_PAYGO_REVN
, SUM(IRIDD_PAYGO     ) AS IRIDD_PAYGO_REVN
, SUM(CPA_PAYGO       ) AS CPA_PAYGO_REVN
, SUM(DOB_PAYGO       ) AS DOB_PAYGO_REVN
, SUM(OTHR_PAYGO      ) AS OTHR_PAYGO_REVN
, SUM(OTHR_REVN       ) AS OTHR_REVN
,'${DATE_DATE}'::DATE AS BUSINESS_DATE
,${EXECUTION_ID} AS EXECUTION_ID
,'${PROCESS_NAME}' PROCESS_NAME
,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME

FROM ${DB_AGG_DASH}.PERF_PO_REVN_DAIL AS A
INNER JOIN ${DB_STAGE}.VOL_TEMP_RUN_DATE_LST AS B
ON A.DAY_ID = B.RUN_DATE
GROUP BY 1, 2, 3, 4, 5, 6, 7
;
-- WITH DATA
--PRIMARY INDEX (MNTH_ID_TXT, MTD_MNTH_ID, MTD_DATE, ACCT_CLASS_NM, M2M_FLG, REGION_NM)
;


INSERT INTO ${DB_AGG_DASH}.PERF_PO_REVN_MTD
SELECT B.MNTH_ID_TXT
, B.MNTH_ID AS MTD_MNTH_ID
, B.MAX_RUN_DATE AS MTD_DATE

, 'Postpaid' AS ACCT_TYPE
, A.ACCT_CLASS_NM
, A.M2M_FLG
, A.REGION_NM

,0 AS TOTL_REVN
,0 AS MAIN_FEE_REVN
,0 AS TOPPING_FEE_REVN
,0 AS VC_PAYGO
,0 AS DATA_PAYGO
,0 AS SMS_PAYGO
,0 AS MMS_PAYGO
,0 AS IRIDD_PAYGO
,0 AS CPA_PAYGO
,0 AS DOB_PAYGO
,0 AS OTHR_PAYGO_REVN
,0 AS OTHR_REVN
,'${DATE_DATE}'::DATE AS BUSINESS_DATE
,${EXECUTION_ID} AS EXECUTION_ID
,'${PROCESS_NAME}' PROCESS_NAME
,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME
FROM
(
  SELECT ACCT_CLASS_NM
  , M2M_FLG
  , REGION_NM

  FROM
       (
         SELECT ACCT_CLASS_NM
         FROM ${DB_AGG_DASH}.PERF_PO_REVN_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND ACCT_CLASS_NM IS NOT NULL
         GROUP BY 1
       ) AS A
       CROSS JOIN
       (
         SELECT M2M_FLG
         FROM ${DB_AGG_DASH}.PERF_PO_REVN_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND M2M_FLG IS NOT NULL
         GROUP BY 1
       ) AS B
       CROSS JOIN
       (
         SELECT REGION_NM
         FROM ${DB_AGG_DASH}.PERF_PO_REVN_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND REGION_NM IS NOT NULL
         GROUP BY 1
       ) AS D
  ) AS A
CROSS JOIN ${DB_STAGE}.VOL_TEMP_RUN_DATE_LST_TMP AS B

;

