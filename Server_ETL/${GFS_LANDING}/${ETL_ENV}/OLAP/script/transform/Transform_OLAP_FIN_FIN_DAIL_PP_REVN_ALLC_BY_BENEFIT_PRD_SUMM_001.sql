/* #######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_DAIL_PP_REVN_ALLC_BY_BENEFIT_PRD_SUMM_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  FIN_DAIL_PP_REVN_ALLC_BY_BENEFIT_PRD_SUMM
#  Team          :  BI
#  Developer     :  Watcharin KO.
#  SA            :  Watcharin KO.
#  Description   :  Cluster Prepaid Revenue Base on Tooping Allocate
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Vertica for Preparing T3
#  Target Table  :  ${DB_AGG}.DAIL_PP_REVN_ALLC_BY_BENEFIT_PRD_SUMM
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Watcharin KO.   2022-07-01          Initial Version
#  ---------------------------------------------------------------------
######################################################################## */ 
DROP TABLE IF EXISTS TEMP_DAIL_SUBR_FEE_ALLC;
CREATE LOCAL TEMPORARY TABLE TEMP_DAIL_SUBR_FEE_ALLC ON COMMIT PRESERVE ROWS AS (
SELECT 
DAY_ID,
TO_CHAR(ALLC_DAY_ID,'YYYYMM') AS ALLC_MNTH_ID,
CASE WHEN DAY_ID = ALLC_DAY_ID THEN SUBR_ID ELSE NULL END AS SUBR_ID,
PKG_ID,
PKG_SNRO_ID,
SUM(CASE WHEN DAY_ID = ALLC_DAY_ID THEN REVN_AMNT ELSE 0 END) AS REVN_AMT,
SUM(CASE WHEN DAY_ID = ALLC_DAY_ID THEN NTRNS ELSE 0 END) AS NTRNS, 
SUM(ALLC_REVN_AMNT) AS ALLC_REVN_AMNT
FROM ${DB_AGG}.DAIL_SUBR_FEE_ALLC 
WHERE DAY_ID BETWEEN CAST(DATE_TRUNC('MONTH',DATE'${DATE_DATE}') AS DATE) AND DATE '${DATE_DATE}'
GROUP BY 1,2,3,4,5
) ORDER BY 4,5,1,2,3;

DROP TABLE IF EXISTS TEMP_DAIL_PP_REVN_ALLC_BY_BENEFIT_PRD_SUMM;
CREATE LOCAL TEMPORARY TABLE TEMP_DAIL_PP_REVN_ALLC_BY_BENEFIT_PRD_SUMM ON COMMIT PRESERVE ROWS AS (
SELECT
      TO_CHAR(A.DAY_ID,'YYYYMM') AS MNTH_ID
     ,CAST(DATE_TRUNC('MONTH',A.DAY_ID) AS DATE) AS RPT_DAY_ID
     ,A.ALLC_MNTH_ID
     ,CAST(A.ALLC_MNTH_ID||'01' AS DATE) AS RPT_ALLC_DAY_ID
     ,COALESCE(B.BENEFIT_PRD_AMT,1) AS BENEFIT_PRD_AMT
     ,COALESCE(B.BENEFIT_PRD_UNIT,'Day') AS BENEFIT_PRD_UNIT
     ,ZEROIFNULL(B.PKG_FEE_INCL_VAT) AS PKG_FEE_INCL_VAT
     ,ZEROIFNULL(B.PKG_FEE_EXCL_VAT) AS PKG_FEE_EXCL_VAT
     ,COUNT(DISTINCT SUBR_ID) AS NSUBR
     ,SUM(A.NTRNS) AS NTRNS
     ,SUM(A.REVN_AMT) ::DECIMAL(20,4) AS REVN_AMT
     ,SUM(A.ALLC_REVN_AMNT) ::DECIMAL(20,4) AS ALLC_REVN_AMT_INCL_VAT
     ,SUM(A.ALLC_REVN_AMNT*(7/107)) ::DECIMAL(20,4) AS VAT_AMT
FROM TEMP_DAIL_SUBR_FEE_ALLC AS A
INNER JOIN ${DB_AGG}.DIM_PROD_DIY AS B
ON  A.PKG_ID = B.PROD_ID
AND A.PKG_SNRO_ID = B.PKG_SNRO_ID
GROUP BY 1,2,3,4,5,6,7,8
) ORDER BY 1,2,5,6,7,8,3 ;

-- Delete Data By BUSINESS DATE
SELECT DROP_PARTITIONS('${DB_AGG}.DAIL_PP_REVN_ALLC_BY_BENEFIT_PRD_SUMM', CAST('${MONTH_ID}' AS INTEGER),CAST('${MONTH_ID}' AS INTEGER),'true'); 


-- INSERT DATA --
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
( 
    MNTH_ID,
    RPT_DAY_ID,
    ALLC_MNTH_ID,
    RPT_ALLC_DAY_ID,
    BENEFIT_PRD_AMT,
    BENEFIT_PRD_UNIT,
    PKG_FEE_INCL_VAT,
    PKG_FEE_EXCL_VAT,
    NSUBR,
    NTRNS,
    REVN_AMT,
    ALLC_REVN_AMT_INCL_VAT,
    VAT_AMT,
    BUSINESS_DATE
)
SELECT 
    MNTH_ID,
    RPT_DAY_ID,
    ALLC_MNTH_ID,
    RPT_ALLC_DAY_ID,
    BENEFIT_PRD_AMT,
    BENEFIT_PRD_UNIT,
    PKG_FEE_INCL_VAT,
    PKG_FEE_EXCL_VAT,
    NSUBR,
    NTRNS,
    REVN_AMT,
    ALLC_REVN_AMT_INCL_VAT,
    VAT_AMT,
    DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM TEMP_DAIL_PP_REVN_ALLC_BY_BENEFIT_PRD_SUMM ;


