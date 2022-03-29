/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_PERF_PO_INFLOW_DAIL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  CVM_PERF_PO_OUTFLOW_DAIL
#  Team          :  BI
#  Developer     :  NARUEBEJ H.
#  SA            :  Tang
#  Description   :  PERFORMANCE POSTPAID Information Low DAILY
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_AGG_DASH}.PERF_PO_INFLOW_DAIL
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
#  1.0       NARUEBEJ H.          2021-08-25         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

--##20210222
--ADD ARPU BAND

SELECT 'START PROCESS POSTPAID PERFORMANCE - INFLOW'  AS STAGE_NM, CURRENT_TIMESTAMP LIMIT 1;

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_DATE_PO_INFLOW_DAIL;

--CREATE VOLATILE TABLE VOL_TEMP_DATE AS
-- CREATE LOCAL TEMP TABLE VOL_TEMP_DATE  ON COMMIT PRESERVE ROWS AS
CREATE TABLE IF NOT EXISTS ${DB_STAGE}.TEMP_DATE_PO_INFLOW_DAIL  AS
(

	SELECT
		TS::DATE AS RUN_DATE
		,CAST(TO_CHAR(TS::DATE, 'YYYYMM') AS INT) AS MNTH_ID
		--,CAST(TO_CHAR((ADD_MONTHS(TS::DATE,-1)), 'YYYYMM') AS INT) AS PREV_MNTH_1
		--,CAST(TO_CHAR((ADD_MONTHS(TS::DATE,-2)), 'YYYYMM') AS INT) AS PREV_MNTH_2
		--,CAST(TO_CHAR((ADD_MONTHS(TS::DATE,1)), 'YYYYMM') AS INT) AS NEXT_MNTH

	FROM (

	    --##Normal
		SELECT CAST(((date'${DATE_DATE}') - 10)+1 AS TIMESTAMP) AS TM -- Change -mm here
		UNION
		SELECT CAST(((date'${DATE_DATE}')) AS TIMESTAMP)  AS TM -- Change +mm here

		--##Rerun
		--SELECT CAST(date '2021-04-01' AS TIMESTAMP) AS TM -- Change -mm here
		--UNION
		--SELECT CAST(date '2021-04-20' AS TIMESTAMP)  AS TM -- Change +mm here


	) AS T
	TIMESERIES TS AS '1 DAY' OVER (ORDER BY TM)
)
;


SELECT * FROM ${DB_STAGE}.TEMP_DATE_PO_INFLOW_DAIL ORDER BY RUN_DATE;


--========================================================================================
--## MAIN ETL
--========================================================================================


------------------------------------------------------------------------------------------
--## GA
------------------------------------------------------------------------------------------

CREATE LOCAL TEMP TABLE TMP_GA  ON COMMIT PRESERVE ROWS AS
(

SELECT SWON_DT AS DAY_ID
  , A.ACCT_CLASS_NM
  , A.M2M_FLG
  , COALESCE(REGION_EN ,'unknown') AS REGION_NM
  , CHANNEL
  , COALESCE(DVC_BLOCK_FLG,'N') AS DVC_BLOCK_FLG
  , SWON_TYPE
  , SUM(1) AS GROSSADD
FROM ${DB_AGG_DASH}.TEMP_PO_SUBR_GA AS A
WHERE SWON_DT IN (SELECT RUN_DATE FROM ${DB_STAGE}.TEMP_DATE_PO_INFLOW_DAIL)
GROUP BY 1, 2, 3, 4, 5, 6,7
)
;

------------------------------------------------------------------------------------------
--## SUM_OF_PACK_FEE
------------------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TMP_PACK_FEE  ON COMMIT PRESERVE ROWS AS
(
		SELECT
			A.DAY_ID
		  , B.ACCT_CLASS_NM
		  , B.M2M_FLG
		  , COALESCE(B.REGION_EN ,'unknown') AS REGION_NM
		  , B.CHANNEL
		  , COALESCE(B.DVC_BLOCK_FLG,'N') AS DVC_BLOCK_FLG
		  , B.SWON_TYPE

		  --##20210222
		  ,CASE WHEN ZEROIFNULL(A.SUM_OF_PACK_FEE) = 0     THEN '01) 0 B'
                  WHEN A.SUM_OF_PACK_FEE <= 100            THEN '02) 1 - 100 B'
                  WHEN A.SUM_OF_PACK_FEE <= 150            THEN '03) 101 - 150 B'
                  WHEN A.SUM_OF_PACK_FEE <= 250            THEN '04) 151 - 250 B'
                  WHEN A.SUM_OF_PACK_FEE <= 300            THEN '05) 251 - 300 B'
                  WHEN A.SUM_OF_PACK_FEE <= 500            THEN '06) 301 - 500 B'
                  WHEN A.SUM_OF_PACK_FEE <= 750            THEN '07) 501 - 750 B'
                  WHEN A.SUM_OF_PACK_FEE <= 1000            THEN '08) 751 - 1000 B'
                  WHEN A.SUM_OF_PACK_FEE <= 1949           THEN '09) 1001 - 1949 B'
                  WHEN A.SUM_OF_PACK_FEE > 1949            THEN '10) > 1949 B'
             END AS ARPU_BAND

          , SUM(1) AS GROSSADD_PACK_FEE
          , SUM(A.SUM_OF_PACK_FEE) AS SUM_OF_PACK_FEE

		FROM ${DB_AGG_DASH}.CVM_PO_GA_PACK_FEE AS A
		LEFT JOIN ( SELECT *
					FROM (
						   SELECT A.*
								 ,ROW_NUMBER() OVER(PARTITION BY SUBR_ID,SWON_DT ORDER BY SBSCRPN_ID DESC) AS RNK
						   FROM ${DB_AGG_DASH}.TEMP_PO_SUBR_GA AS A
						   WHERE SWON_MNTH_ID IN (SELECT MNTH_ID FROM ${DB_STAGE}.TEMP_DATE_PO_INFLOW_DAIL)
						   ) AS X
					 WHERE RNK = 1

                   )AS B
		ON A.SUBR_ID = B.SUBR_ID
		AND A.SWON_DT = B.SWON_DT
		WHERE A.DAY_ID IN (SELECT RUN_DATE FROM ${DB_STAGE}.TEMP_DATE_PO_INFLOW_DAIL)

        GROUP BY 1, 2, 3, 4, 5, 6,7,8

)
;

-----------------------------------------------------------------------------------------
-- MERGE
------------------------------------------------------------------------------------------

--DROP TABLE TEMP_SUBR_MERGE ;

--CREATE VOLATILE TABLE TEMP_SUBR_MERGE AS
CREATE LOCAL TEMP TABLE TEMP_SUBR_MERGE  ON COMMIT PRESERVE ROWS AS
(

  SELECT DISTINCT A.DAY_ID
       , A.ACCT_CLASS_NM
       , A.M2M_FLG
       , A.REGION_NM
       , A.CHANNEL
       , A.DVC_BLOCK_FLG
	   , A.SWON_TYPE
  FROM TMP_GA AS A

)
;

INSERT INTO TEMP_SUBR_MERGE
SELECT DISTINCT A.DAY_ID
     , A.ACCT_CLASS_NM
     , A.M2M_FLG
     , A.REGION_NM
     , A.CHANNEL
     , A.DVC_BLOCK_FLG
     , A.SWON_TYPE
FROM TMP_PACK_FEE AS A
;

--##[AEP] FIX DUPLICATE DATA
CREATE LOCAL TEMP TABLE TEMP_SUBR_MERGE2  ON COMMIT PRESERVE ROWS AS
(

  SELECT A.DAY_ID
       , A.ACCT_CLASS_NM
       , A.M2M_FLG
       , A.REGION_NM
	   , A.CHANNEL
	   , A.DVC_BLOCK_FLG
	   , A.SWON_TYPE
  FROM TEMP_SUBR_MERGE AS A
  GROUP BY 1,2,3,4,5,6,7

)
;


--##20210222
--CREATE VOLATILE TABLE MAST_ARPU_BAND
CREATE LOCAL TEMP TABLE MAST_ARPU_BAND
(
 ARPU_BAND VARCHAR(50)
)
ON COMMIT PRESERVE ROWS
;

INSERT INTO MAST_ARPU_BAND VALUES( '01) 0 B' );
INSERT INTO MAST_ARPU_BAND VALUES( '02) 1 - 100 B' );
INSERT INTO MAST_ARPU_BAND VALUES( '03) 101 - 150 B' );
INSERT INTO MAST_ARPU_BAND VALUES( '04) 151 - 250 B' );
INSERT INTO MAST_ARPU_BAND VALUES( '05) 251 - 300 B' );
INSERT INTO MAST_ARPU_BAND VALUES( '06) 301 - 500 B' );
INSERT INTO MAST_ARPU_BAND VALUES( '07) 501 - 750 B' );
INSERT INTO MAST_ARPU_BAND VALUES( '08) 751 - 1000 B' );
INSERT INTO MAST_ARPU_BAND VALUES( '09) 1001 - 1949 B' );
INSERT INTO MAST_ARPU_BAND VALUES( '10) > 1949 B' );

-----------------------------------------------------------------------------------------
-- TARGET TABLE
------------------------------------------------------------------------------------------

DELETE FROM ${DB_AGG_DASH}.PERF_PO_INFLOW_DAIL
WHERE DAY_ID IN (SELECT RUN_DATE FROM ${DB_STAGE}.TEMP_DATE_PO_INFLOW_DAIL);

INSERT INTO ${DB_AGG_DASH}.PERF_PO_INFLOW_DAIL
(
 DAY_ID,
 ACCT_CLASS_NM,
 M2M_FLG,
 REGION_NM,
 CHANNEL,
 DVC_BLOCK_FLG,
 swon_type,
 SUM_OF_PACK_FEE_BAND,
 GROSSADD,
 GROSSADD_PACK_FEE,
 SUM_OF_PACK_FEE,
 BUSINESS_DATE,
 EXECUTION_ID,
 PROCESS_NAME,
 DW_LAST_UPDATE_TIME
)
SELECT
    AA.DAY_ID
  , AA.ACCT_CLASS_NM
  , AA.M2M_FLG
  , AA.REGION_NM
  , AA.CHANNEL
  , AA.DVC_BLOCK_FLG
  , AA.SWON_TYPE
  , D.ARPU_BAND AS SUM_OF_PACK_FEE_BAND

  , SUM(A.GROSSADD) AS GROSSADD
  , SUM(C.GROSSADD_PACK_FEE) AS GROSSADD_PACK_FEE
  , SUM(C.SUM_OF_PACK_FEE) AS SUM_OF_PACK_FEE
  --, SUM(B.INFLOW_REVN) AS INFLOW_REVN

  ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
  ,${EXECUTION_ID} AS EXECUTION_ID
  ,'${PROCESS_NAME}' PROCESS_NAME
  ,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME

FROM TEMP_SUBR_MERGE2 AS AA

--##20210222
CROSS JOIN MAST_ARPU_BAND AS D

LEFT JOIN TMP_GA AS A
ON AA.DAY_ID           = A.DAY_ID
AND AA.ACCT_CLASS_NM   = A.ACCT_CLASS_NM
AND AA.M2M_FLG         = A.M2M_FLG
AND AA.REGION_NM       = A.REGION_NM
AND AA.CHANNEL         = A.CHANNEL
AND AA.DVC_BLOCK_FLG   = A.DVC_BLOCK_FLG
AND AA.SWON_TYPE       = A.SWON_TYPE
AND D.ARPU_BAND        = '01) 0 B'

LEFT JOIN TMP_PACK_FEE AS C
ON  AA.DAY_ID          = C.DAY_ID
AND AA.ACCT_CLASS_NM   = C.ACCT_CLASS_NM
AND AA.M2M_FLG         = C.M2M_FLG
AND AA.REGION_NM       = C.REGION_NM
AND AA.CHANNEL         = C.CHANNEL
AND AA.DVC_BLOCK_FLG   = C.DVC_BLOCK_FLG
AND AA.SWON_TYPE       = C.SWON_TYPE
--##20210222
AND D.ARPU_BAND        = C.ARPU_BAND

GROUP BY 1, 2, 3, 4, 5, 6, 7, 8
;

