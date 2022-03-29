/*#######################################################################
#  Script          :  Transform_OLAP_FIN_FIN_MNTH_SOS_WRITEOFF.sql
#  Project         :  DTAC - AEP
#  Process name    :  FIN_MNTH_SOS_WRITEOFF
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.MNTH_SOS_WRITEOFF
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

----------------------------------------------------------------------------------------------------
--  TEMP_FINANCE_A_ADJUSTMENT_DAILY
----------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_FINANCE_A_ADJUSTMENT_DAILY ON COMMIT PRESERVE ROWS AS
SELECT CAST(TO_CHAR(A.ADJ_TMSTMP, 'YYYYMM') AS INT) AS SOS_DEBT_MNTH_ID
      ,CASE WHEN A.COMP_CD = '20' THEN 'DTN' ELSE 'dtac' END AS CO_TYPE
      ,CASE WHEN A.ADJ_TYPE_DESC = 'Loan-Money Write off From Subr Expire' THEN 'Haiyuem' ELSE 'Haiyuem BB' END AS SOS_TYPE_NM
      ,SUM(A.ADJ_FEE_AMT) AS FEE 
      ,SUM(A.ADJ_AMT) AS SOS_CHURN  
			 
FROM  ${DB_COMMON}.FINANCE_A_ADJUSTMENT_DAILY AS A
WHERE A.DAY_ID BETWEEN CAST(TRUNC( DATE '${DATE_DATE}' - 6, 'mm') AS DATE) AND LAST_DAY(DATE '${DATE_DATE}' - 6)
AND   A.ADJ_TYPE_DESC IN ('Loan-Money Write off From Subr Expire', 'Loan-BB Write off From Subr Expire')
GROUP BY 1,2,3
;


/*---------------------------------------------------*/
--     DELETE & INSERT TARGET TABLE
/*---------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}
(
     MNTH_ID
     ,COMP_NM
     ,SOS_TYPE_NM
     ,SOS_WRITEOFF_FEE
     ,SOS_WRITEOFF_AMT
     ,TOTAL_SOS_WRITEOFF_AMT
	 ,BUSINESS_DATE

)
SELECT SOS_DEBT_MNTH_ID AS MNTH_ID
      ,CO_TYPE AS COMP_NM
	  ,SOS_TYPE_NM
	  ,FEE AS SOS_WRITEOFF_FEE
	  ,SOS_CHURN AS SOS_WRITEOFF_AMT
	  --,FEE + SOS_CHURN AS TOTAL_SOS_WRITEOFF_AMT
      ,SUM(COALESCE(FEE,0) + COALESCE(SOS_CHURN,0)) AS TOTAL_SOS_WRITEOFF_AMT
	  ,DATE '${DATE_DATE}' AS BUSINESS_DATE
	  
FROM  TEMP_FINANCE_A_ADJUSTMENT_DAILY FAD
GROUP BY 1,2,3,4,5
;
