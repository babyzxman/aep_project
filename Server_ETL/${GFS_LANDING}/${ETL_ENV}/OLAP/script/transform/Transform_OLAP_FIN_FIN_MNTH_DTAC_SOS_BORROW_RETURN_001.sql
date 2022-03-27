/*#######################################################################
#  Script          :  Transform_OLAP_FIN_FIN_MNTH_DTAC_SOS_BORROW_RETURN.sql
#  Project         :  DTAC - AEP
#  Process name    :  FIN_MNTH_DTAC_SOS_BORROW_RETURN
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.MNTH_DTAC_SOS_BORROW_RETURN_SUM
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0	     Kanokwan R.        22-12-2021        Initial Version
#  2.0	     Kanokwan R.        10-02-2022        Add process update and table DTPVTA.MNTH_DTAC_SOS_BORROW_RETURN_SUM
########################################################################*/
------------------------------------------------------------------------------------------------------------------------
-- ETL: Prepare data
------------------------------------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS TMP_SUB_SBSCRPN;

CREATE LOCAL TEMP TABLE TMP_SUB_SBSCRPN ON COMMIT PRESERVE ROWS AS (
SELECT A.MNP_DATE
	,B.SUBR_ID
	,B.CURR_SBSCRPN_ID
	,B.SWON_RSN
	,B.SBSCRPN_START_DT
	,B.SBSCRPN_END_DT
FROM (
		SELECT SBSCRPN_ID, TRUNC(MIN(ACCT_TXN_DTTM)) AS MNP_DATE
		FROM ${DB_BASE}.MNP_DTAC_SUB_MIGR
		WHERE SBSCRPN_ID IS NOT NULL 
		GROUP BY 1
	) A 
INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC B 
ON A.SBSCRPN_ID = B.CURR_SBSCRPN_ID
)
SEGMENTED BY HASH(SUBR_ID) ALL NODES
;

------------------------------------------------------------------------------------------------------------------------
-- TEMP_CHECK_DATA_SUB_DTN
------------------------------------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS TEMP_CHECK_DATA_SUB_DTN;

CREATE LOCAL TEMP TABLE TEMP_CHECK_DATA_SUB_DTN ON COMMIT PRESERVE ROWS AS (
SELECT A.SUBR_ID
      ,A.MNP_DATE
      ,A.CURR_SBSCRPN_ID AS SBSCRPN_ID_DTAC
      ,B.CURR_SBSCRPN_ID AS SBSCRPN_ID_DTN
      ,B.SWON_RSN

FROM TMP_SUB_SBSCRPN A 
INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC B 
ON A.SUBR_ID = B.SUBR_ID 
AND B.SBSCRPN_START_DT >  A.SBSCRPN_END_DT 

WHERE 1=1 
AND B.SUBR_TYPE_NM = 'PREPAID'
LIMIT 1 OVER(PARTITION BY A.SUBR_ID ORDER BY B.SBSCRPN_START_DT)
)
SEGMENTED BY HASH(SUBR_ID) ALL NODES
;

------------------------------------------------------------------------------------------------------------------------
-- MNTH_DTAC_SOS_BORROW_RETURN : Last Month
------------------------------------------------------------------------------------------------------------------------
DELETE FROM ${DB_AGG}.MNTH_DTAC_SOS_BORROW_RETURN
WHERE MNTH_ID = TO_CHAR((DATE '${DATE_DATE}' - 9), 'YYYYMM');

INSERT INTO  ${DB_AGG}.MNTH_DTAC_SOS_BORROW_RETURN
(
      SUBR_ID
      ,SBSCRPN_ID_DTAC
      ,SBSCRPN_ID_DTN
      ,MNTH_ID
      ,ACCT_TXN_DTTM
      ,COMP_CD
      ,RETURN_DATE
      ,CHRG_BACK_NTXN
      ,CHRG_BACK_NSUBR
      ,CHRG_BACK_AMT
      ,CHRG_BACK_FEE_AMT
      ,SOS_FULL_RETURN_NTXN
      ,SOS_FULL_RETURN_NSUBR
      ,SOS_FULL_RETURN_AMT
      ,SOS_FULL_RETURN_FEE_AMT
      ,SOS_PARTL_RETURN_NTXN
      ,SOS_PARTL_RETURN_NSUBR
      ,SOS_PARTL_RETURN_AMT
      ,SOS_PARTL_RETURN_FEE_AMT
      ,RNK
	  ,BUSINESS_DATE
	  ,EXECUTION_ID
	  ,PROCESS_NAME
	  ,DW_LAST_UPDATE_TIME	  
)
SELECT T.SUBR_ID
      ,T.SBSCRPN_ID_DTAC
      ,T.SBSCRPN_ID_DTN
      ,TO_CHAR(A.RETURN_TMSTMP, 'YYYYMM') AS MNTH_ID
      ,A.RETURN_TMSTMP AS ACCT_TXN_DTTM
      ,A.COMP_CD
      ,A.DAY_ID AS RETURN_DATE      
      ,SUM(A.NO_OF_TXN) AS CHRG_BACK_NTXN
      ,COUNT(DISTINCT A.MSISDN) AS CHRG_BACK_NSUBR
      ,SUM(A.RETURN_AMT) AS CHRG_BACK_AMT
      ,SUM(A.RETURN_FEE_AMT) AS CHRG_BACK_FEE_AMT
      ,SUM(CASE WHEN A.RETURN_PAY_TYPE_DESC  = 'Full' THEN A.NO_OF_TXN ELSE 0 END) AS SOS_FULL_RETURN_NTXN
      ,COUNT(DISTINCT CASE WHEN A.RETURN_PAY_TYPE_DESC  = 'Full' THEN A.MSISDN ELSE NULL END) AS SOS_FULL_RETURN_NSUBR
      ,SUM(CASE WHEN A.RETURN_PAY_TYPE_DESC  = 'Full' THEN A.RETURN_AMT ELSE 0 END ) AS SOS_FULL_RETURN_AMT
      ,SUM(CASE WHEN A.RETURN_PAY_TYPE_DESC  = 'Full' THEN A.RETURN_FEE_AMT ELSE 0 END ) AS SOS_FULL_RETURN_FEE_AMT
      ,SUM(CASE WHEN A.RETURN_PAY_TYPE_DESC  = 'Partial' THEN A.NO_OF_TXN ELSE 0 END) AS SOS_PARTL_RETURN_NTXN
      ,COUNT(DISTINCT CASE WHEN A.RETURN_PAY_TYPE_DESC  = 'Partial' THEN A.MSISDN ELSE NULL END) AS SOS_PARTL_RETURN_NSUBR
      ,SUM(CASE WHEN A.RETURN_PAY_TYPE_DESC  = 'Partial' THEN A.RETURN_AMT ELSE 0 END ) AS SOS_PARTL_RETURN_AMT
      ,SUM(CASE WHEN A.RETURN_PAY_TYPE_DESC  = 'Partial' THEN A.RETURN_FEE_AMT ELSE 0 END ) AS SOS_PARTL_RETURN_FEE_AMT
      ,0 AS RNK
	  ,DATE '${DATE_DATE}' AS BUSINESS_DATE
      ,'${EXECUTION_ID}' AS EXECUTION_ID
      ,'FIN_MNTH_DTAC_SOS_BORROW_RETURN' AS PROCESS_NAME
      ,CURRENT_TIMESTAMP AS DW_LAST_UPDATE_TIME
	  
FROM  ${DB_COMMON}.FINANCE_A_RETURN_DAILY AS A

INNER JOIN TEMP_CHECK_DATA_SUB_DTN AS T 
ON    A.SBSCRPN_ID = T.SBSCRPN_ID_DTN

WHERE A.DAY_ID BETWEEN CAST(TRUNC(DATE '${DATE_DATE}' - 9, 'mm') AS DATE) AND LAST_DAY(DATE '${DATE_DATE}' - 9)
AND   A.USG_SRVC_TYPE_CD = '1650'      /*Loan Return*/
GROUP BY 1,2,3,4,5,6,7,20,21
;


------------------------------------------------------------------------------------------------------------------------
-- EXPORT
------------------------------------------------------------------------------------------------------------------------
UPDATE ${DB_BASE}.MNP_DTAC_SUB_MIGR
SET CHRG_BACK_REMAIN = SOS_CHURN_TRF_AMT
   ,CHRG_BACK_RNK1 = 0 
   ,CHRG_BACK_RNK2 = 0 
   ,CHRG_BACK_RNK3 = 0 
   ,CHRG_BACK_RNK4 = 0 
   ,MNTH_RNK1 = ''
   ,MNTH_RNK2 = ''
   ,MNTH_RNK3 = ''
   ,MNTH_RNK4 = ''
;

------------------------------------------------------------------------------------------------------------------------
-- TEMPORARY FOR UPDATE
------------------------------------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS TMP_SUB_RNK;

CREATE LOCAL TEMP TABLE TMP_SUB_RNK ON COMMIT PRESERVE ROWS AS 
(
	SELECT SBSCRPN_ID_DTAC
		, MNTH_ID
		, SUM(ZEROIFNULL(CHRG_BACK_AMT) + ZEROIFNULL(CHRG_BACK_FEE_AMT)) AS CHRG_BACK_AMT
		, ROW_NUMBER() OVER(PARTITION BY SBSCRPN_ID_DTAC ORDER BY MNTH_ID) AS RNK
	FROM ${DB_AGG}.MNTH_DTAC_SOS_BORROW_RETURN
	GROUP BY 1,2
)
;

-------------------------------------------
-- UPDATE RNK 1 
-------------------------------------------
UPDATE ${DB_BASE}.MNP_DTAC_SUB_MIGR AS UPD
SET MNTH_RNK1 = U.MNTH_ID
  , CHRG_BACK_RNK1 = CASE WHEN U.CHRG_BACK_AMT > CHRG_BACK_REMAIN 
                          THEN CHRG_BACK_REMAIN
                          ELSE U.CHRG_BACK_AMT
                      END
  , CHRG_BACK_REMAIN =  CASE WHEN U.CHRG_BACK_AMT > CHRG_BACK_REMAIN 
                              THEN 0
                              ELSE CHRG_BACK_REMAIN - U.CHRG_BACK_AMT
                          END
FROM TMP_SUB_RNK U 
WHERE UPD.SOS_CHURN_TRF_AMT > 0
AND UPD.CHRG_BACK_REMAIN > 0 
AND UPD.SBSCRPN_ID = U.SBSCRPN_ID_DTAC
AND U.RNK = 1
;

-------------------------------------------
-- UPDATE RNK 2 
-------------------------------------------
UPDATE ${DB_BASE}.MNP_DTAC_SUB_MIGR AS UPD
SET MNTH_RNK2 = U.MNTH_ID
  , CHRG_BACK_RNK2 = CASE WHEN U.CHRG_BACK_AMT > CHRG_BACK_REMAIN 
                          THEN CHRG_BACK_REMAIN
                          ELSE U.CHRG_BACK_AMT
                      END
  , CHRG_BACK_REMAIN =  CASE WHEN U.CHRG_BACK_AMT > CHRG_BACK_REMAIN 
                              THEN 0
                              ELSE CHRG_BACK_REMAIN - U.CHRG_BACK_AMT
                          END

FROM TMP_SUB_RNK U
WHERE UPD.SOS_CHURN_TRF_AMT > 0
AND UPD.CHRG_BACK_REMAIN > 0 
AND UPD.SBSCRPN_ID = U.SBSCRPN_ID_DTAC
AND U.RNK = 2
;


-------------------------------------------
-- UPDATE RNK 3 
-------------------------------------------
UPDATE ${DB_BASE}.MNP_DTAC_SUB_MIGR AS UPD
SET MNTH_RNK3 = U.MNTH_ID
  , CHRG_BACK_RNK3 = CASE WHEN U.CHRG_BACK_AMT > CHRG_BACK_REMAIN 
                          THEN CHRG_BACK_REMAIN
                          ELSE U.CHRG_BACK_AMT
                      END
  , CHRG_BACK_REMAIN =  CASE WHEN U.CHRG_BACK_AMT > CHRG_BACK_REMAIN 
                              THEN 0
                              ELSE CHRG_BACK_REMAIN - U.CHRG_BACK_AMT
                          END
FROM TMP_SUB_RNK U
WHERE UPD.SOS_CHURN_TRF_AMT > 0
AND UPD.CHRG_BACK_REMAIN > 0 
AND UPD.SBSCRPN_ID = U.SBSCRPN_ID_DTAC
AND U.RNK = 3
;

-------------------------------------------
-- UPDATE RNK 4
-------------------------------------------
UPDATE ${DB_BASE}.MNP_DTAC_SUB_MIGR AS UPD
SET MNTH_RNK4 = U.MNTH_ID
  , CHRG_BACK_RNK4 = CASE WHEN U.CHRG_BACK_AMT > CHRG_BACK_REMAIN 
                          THEN CHRG_BACK_REMAIN
                          ELSE U.CHRG_BACK_AMT
                      END
  , CHRG_BACK_REMAIN =  CASE WHEN U.CHRG_BACK_AMT > CHRG_BACK_REMAIN 
                              THEN 0
                              ELSE CHRG_BACK_REMAIN - U.CHRG_BACK_AMT
                          END
FROM TMP_SUB_RNK U
WHERE UPD.SOS_CHURN_TRF_AMT > 0
AND UPD.CHRG_BACK_REMAIN > 0 
AND UPD.SBSCRPN_ID = U.SBSCRPN_ID_DTAC
AND U.RNK = 4
;


--------------------------------------------------------------------
--- Target table ----
--------------------------------------------------------------------
TRUNCATE TABLE ${DB_AGG}.MNTH_DTAC_SOS_BORROW_RETURN_SUM;

INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}
(
MNTH_ID 
,SOS_TYP
,SOS_AMT
,BUSINESS_DATE
)
SELECT MNTH_ID AS MNTH_ID
      ,'BRW' AS SOS_TYP
      ,SUM(SOS_CHURN_TRF_AMT) AS SOS_AMT 
      ,DATE '${DATE_DATE}' AS BUSINESS_DATE
	  
FROM ${DB_BASE}.MNP_DTAC_SUB_MIGR A 
WHERE SOS_CHURN_TRF_AMT > 0 
GROUP BY 1 

UNION ALL

SELECT MNTH_RNK1 AS MNTH_ID 
     ,'RET' AS SOS_TYP
     ,SUM(CHRG_BACK_RNK1) AS SOS_AMT 
     ,DATE '${DATE_DATE}' AS BUSINESS_DATE

FROM ${DB_BASE}.MNP_DTAC_SUB_MIGR A 
WHERE CHRG_BACK_RNK1 > 0 
GROUP BY 1

UNION ALL

SELECT MNTH_RNK2 AS MNTH_ID 
     ,'RET' AS SOS_TYP
     ,SUM(CHRG_BACK_RNK2) AS SOS_AMT 
	 ,DATE '${DATE_DATE}' AS BUSINESS_DATE

FROM ${DB_BASE}.MNP_DTAC_SUB_MIGR A 
WHERE CHRG_BACK_RNK2 > 0 
GROUP BY 1

UNION ALL

SELECT MNTH_RNK3 AS MNTH_ID 
      ,'RET' AS SOS_TYP
      ,SUM(CHRG_BACK_RNK3) AS SOS_AMT 
	  ,DATE '${DATE_DATE}' AS BUSINESS_DATE

FROM ${DB_BASE}.MNP_DTAC_SUB_MIGR A 
WHERE CHRG_BACK_RNK3 > 0 
GROUP BY 1

UNION ALL

SELECT MNTH_RNK4 AS MNTH_ID 
      ,'RET' AS SOS_TYP
      ,SUM(CHRG_BACK_RNK4) AS SOS_AMT 
	  ,DATE '${DATE_DATE}' AS BUSINESS_DATE

FROM ${DB_BASE}.MNP_DTAC_SUB_MIGR A 
WHERE CHRG_BACK_RNK4 > 0 
GROUP BY 1
;


