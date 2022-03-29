/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_PERF_PO_INFLOW_MTD_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DASH_CVM_PERF_PO_REVN_DAIL
#  Team          :  BI
#  Developer     :  NARUEBEJ H.
#  SA            :  Tang
#  Description   :  PERFORMANCE POSTPAID Information Low DAILY
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_DASH}.PERF_PO_INFLOW_MTD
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
-- EXPORT - GA
------------------------------------------------------------------------------------------
TRUNCATE TABLE ${DB_AGG_DASH}.PERF_PO_INFLOW_MTD;

INSERT INTO ${DB_AGG_DASH}.PERF_PO_INFLOW_MTD 
(

SELECT B.MNTH_ID_TXT
, B.MTD_MNTH_ID
, B.MTD_DATE

, 'Postpaid' AS ACCT_TYPE

, ACCT_CLASS_NM
, M2M_FLG
, CHANNEL
, REGION_NM

, UPPER(SWON_TYPE) AS SWON_TYPE
, CASE WHEN DVC_BLOCK_FLG = 'Y' THEN 'Device Bundle'
       ELSE 'SIM Only'
  END AS GA_TYPE

, SUM_OF_PACK_FEE_BAND --#20210302

, SUM(GROSSADD                ) AS GROSSADD

, SUM(CASE WHEN A.DAY_ID = B.MTD_DATE THEN A.GROSSADD_PACK_FEE ELSE 0 END) AS GROSSADD_PACK_FEE
, SUM(CASE WHEN A.DAY_ID = B.MTD_DATE THEN A.SUM_OF_PACK_FEE   ELSE 0 END) AS SUM_OF_PACK_FEE

,'${DATE_DATE}'::DATE AS BUSINESS_DATE
,${EXECUTION_ID} AS EXECUTION_ID
,'${PROCESS_NAME}' PROCESS_NAME
,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME

--, SUM(INFLOW_REVN) AS         INFLOW_REVN

FROM ${DB_AGG_DASH}.PERF_PO_INFLOW_DAIL AS A
INNER JOIN ${DB_STAGE}.VOL_TEMP_RUN_DATE_LST AS B
ON A.DAY_ID = B.RUN_DATE
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8 , 9, 10, 11, 15, 16, 17, 18

)
--WITH DATA
--PRIMARY INDEX (MNTH_ID_TXT, MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, M2M_FLG, CHANNEL, REGION_NM, SWON_TYPE,GA_TYPE)
;

INSERT INTO ${DB_AGG_DASH}.PERF_PO_INFLOW_MTD
SELECT B.MNTH_ID_TXT
, B.MNTH_ID AS MTD_MNTH_ID
, B.MAX_RUN_DATE AS MTD_DATE

, 'Postpaid' AS ACCT_TYPE

, ACCT_CLASS_NM
, M2M_FLG
, CHANNEL
, REGION_NM
, SWON_TYPE
, GA_TYPE
, SUM_OF_PACK_FEE_BAND  --#20210302

, 0 AS GROSSADD
--, 0 AS SALE_GROSSADD
--, 0 AS PORTIN_GROSSADD
--, 0 AS PP2PO_GROSSADD

, 0 AS GROSSADD_PACK_FEE
, 0 AS SUM_OF_PACK_FEE
--, 0 AS SUM_OF_PACK_FEE_SALE
--, 0 AS SUM_OF_PACK_FEE_PORTIN
--, 0 AS SUM_OF_PACK_FEE_PP2PO

--, 0 AS INFLOW_REVN
--, 0 AS SALE_INFLOW_REVN
--, 0 AS PORTIN_INFLOW_REVN
--, 0 AS PP2PO_INFLOW_REVN

,'${DATE_DATE}'::DATE AS BUSINESS_DATE
,${EXECUTION_ID} AS EXECUTION_ID
,'${PROCESS_NAME}' PROCESS_NAME
,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME

FROM
(
  SELECT ACCT_CLASS_NM
  , M2M_FLG
  , CHANNEL
  , REGION_NM
  , SWON_TYPE
  , GA_TYPE
  , SUM_OF_PACK_FEE_BAND  --#20210302
  FROM
       (
         SELECT ACCT_CLASS_NM
         FROM ${DB_AGG_DASH}.PERF_PO_INFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND ACCT_CLASS_NM IS NOT NULL
         GROUP BY 1
       ) AS A
       CROSS JOIN
       (
         SELECT M2M_FLG
         FROM ${DB_AGG_DASH}.PERF_PO_INFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND M2M_FLG IS NOT NULL
         GROUP BY 1
       ) AS B
       CROSS JOIN
       (
         SELECT CHANNEL
         FROM ${DB_AGG_DASH}.PERF_PO_INFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND CHANNEL IS NOT NULL
         GROUP BY 1
       ) AS C
       CROSS JOIN
       (
         SELECT REGION_NM
         FROM ${DB_AGG_DASH}.PERF_PO_INFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND REGION_NM IS NOT NULL
         GROUP BY 1
       ) AS D
	   CROSS JOIN
       (
         SELECT CASE WHEN DVC_BLOCK_FLG = 'Y' THEN 'Device Bundle'
                     ELSE 'SIM Only'
                END AS GA_TYPE
         FROM ${DB_AGG_DASH}.PERF_PO_INFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
         AND DVC_BLOCK_FLG IS NOT NULL
         GROUP BY 1
       ) AS E
	   CROSS JOIN
       (
         SELECT  UPPER(SWON_TYPE) AS SWON_TYPE
         FROM ${DB_AGG_DASH}.PERF_PO_INFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
		 AND SWON_TYPE is not null
         GROUP BY 1
       ) AS F
	   CROSS JOIN
       (
         SELECT  SUM_OF_PACK_FEE_BAND
         FROM ${DB_AGG_DASH}.PERF_PO_INFLOW_DAIL
         WHERE DAY_ID >= DATE '2020-01-01'
		 AND SUM_OF_PACK_FEE_BAND is not null
         GROUP BY 1
       ) AS G
  ) AS A
CROSS JOIN ${DB_STAGE}.VOL_TEMP_RUN_DATE_LST_TMP AS B
;

