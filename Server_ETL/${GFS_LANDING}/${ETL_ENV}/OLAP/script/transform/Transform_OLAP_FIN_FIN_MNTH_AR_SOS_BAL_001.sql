/*#######################################################################
#  Script          :  Transform_OLAP_FIN_FIN_MNTH_AR_SOS_BAL.sql
#  Project         :  DTAC - AEP
#  Process name    :  FIN_MNTH_AR_SOS_BAL
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.MNTH_AR_SOS_BAL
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
########################################################################*/

---------------------------------
-- Validate data date
---------------------------------
SELECT CASE WHEN ZEROIFNULL(DATA_DATE) > 0 THEN 'Pass' ELSE THROW_ERROR('Data SNP_MNTH_SUBR_PROFL not ready') END AS VALIDATE_RESULT
FROM ( SELECT SUM(1) AS DATA_DATE
	   FROM ${DB_AGG}.SNP_MNTH_SUBR_PROFL
	   WHERE 1=1
	   AND SUBR_PROFL_TYPE = 'EOM'
	   AND ACCT_TYPE_CD = 0
	   AND MNTH_ID = CAST(TO_CHAR(DATE '${DATE_DATE}' - 6, 'YYYYMM') AS INT)
     ) AS DAT
;


/*---------------------------------------------------*/
--     DELETE & INSERT TARGET
/*---------------------------------------------------*/
---------------------------------
-- Export data to table (Delete and insert)
---------------------------------

INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}
(
      MNTH_ID
      ,COMP_SHRT_NM
      ,ACCT_TYPE_CD
      ,CCB_STAT_CD
      ,SOS_BAL_LOAN_AMT
      ,SOS_BAL_FEE_AMT
      ,TOTAL_SOS_BAL_AMT
	  ,BUSINESS_DATE
)
SELECT MNTH_ID	
	  ,COMP_SHRT_NM	
	  ,ACCT_TYPE_CD	
	  ,CCB_STAT_CD	
	  ,SUM(ZEROIFNULL(DEFND_VAL_BAL_AMT)) AS SOS_BAL_LOAN_AMT
	  ,SUM(ZEROIFNULL(DEFND_VAL_BAL_FEE_AMT)) AS SOS_BAL_FEE_AMT
	  ,SUM(ZEROIFNULL(DEFND_VAL_BAL_AMT) + ZEROIFNULL(DEFND_VAL_BAL_FEE_AMT)) AS TOTAL_SOS_BAL_AMT
	  ,DATE '${DATE_DATE}' AS BUSINESS_DATE

FROM ${DB_AGG}.SNP_MNTH_SUBR_PROFL
WHERE 1=1
AND SUBR_PROFL_TYPE = 'EOM'
AND ACCT_TYPE_CD = 0
AND MNTH_ID = CAST(TO_CHAR(DATE '${DATE_DATE}' - 6, 'YYYYMM') AS INT)

GROUP BY 1, 2, 3, 4, 8
;


