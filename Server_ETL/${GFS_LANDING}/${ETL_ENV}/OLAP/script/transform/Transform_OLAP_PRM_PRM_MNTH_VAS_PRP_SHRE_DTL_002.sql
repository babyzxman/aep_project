/*#######################################################################
#  Script        :  Transform_OLAP_PRM_PRM_MNTH_VAS_PRP_SHRE_DTL_002.sql
#  Project       :  DTAC - AEP
#  Process name  :  PRM_MNTH_VAS_PRP_SHRE_DTL
#  Team          :  BI
#  Developer     :  Gun Thep-injai
#  SA            :  Gun Thep-injai
#  Description   :  Monthly Prepaid Vas Sharing Detail (RECONCILE)
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.MNTH_VAS_PRP_SHRE_DTL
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
#  1.0       Gun.T            2020-08-17         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/


-----------------------------------------------------------------------------------------
-------------------------PROCESS RECONCILE DATA  -------------------------------
-----------------------------------------------------------------------------------------
---     	  STEP  RECONCILE MNTH_MFEE_PRP_SHRE_DTL                    ---
------------------------------------------------------------------------------------------


DELETE FROM ${DB_AGG}.RECONCILE_RVSH WHERE SEMANTIC_NAME = 'MNTH_VAS_PRP_SHRE_DTL' 
AND MNTH_ID = CAST(TO_CHAR(ADD_MONTHS(DATE '${MONTH_FDATE}',-4),'YYYYMM') AS INT) ;



INSERT INTO ${DB_AGG}.RECONCILE_RVSH 
(
	MNTH_ID
	,PERD_MNTH
	,AIRTM_ANLS_CD
	,AIRTM_ANLS_DESC
	,NCALL_TGT
	,NCALL_SRC
	,CHRG_AMNT_TGT
	,CHRG_AMNT_SRC
	,COMPARE_NCALL
	,COMPARE_CHRG
	,SEMANTIC_NAME
	,LAST_CHNG_DTTM
	,REC_START_DT
	,REC_END_DT
	,CTL_ID
	,INS_PROC_NAME
	,INS_TXF_BATCHID
	,UPD_PROC_NAME
	,UPD_TXF_BATCHID
)
SELECT
	${MONTH_ID} AS  MNTH_ID
	,COALESCE(TGT.PERD_MNTH, SRC.PERD_MNTH) AS PERD_MNTH
	,-1 AS AIRTM_ANLS_APP_CD
	,'N/A' AS AIRTM_ANLS_APP_DESC
	,TGT.NCALL AS NCALL_TGT
	,SRC.NCALL AS NCALL_SRC
	,TGT.CHRG_AMT AS CHRG_AMNT_TGT
	,SRC.CHRG_AMT AS CHRG_AMNT_SRC
	,CASE
		WHEN TGT.NCALL =  SRC.NCALL THEN 'T' ELSE 'F'
	END AS COMPARE_NCALL
	,CASE
		WHEN TGT.CHRG_AMT =  SRC.CHRG_AMT THEN 'T' ELSE 'F'
	END AS COMPARE_CHRG
	,'MNTH_VAS_PRP_SHRE_DTL' AS SEMANTIC_NAME
	,CAST(CURRENT_DATE AS TIMESTAMP(2))+ ((CURRENT_TIME - TIME '00:00:00') HOUR TO SECOND) AS LAST_CHNG_DTTM
	,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
	,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT    
	,NULL AS CTL_ID                
	,NULL AS INS_PROC_NAME      
	,NULL AS INS_TXF_BATCHID         
	,NULL AS UPD_PROC_NAME        
	,NULL AS UPD_TXF_BATCHID
FROM
(
	SELECT
	 	 A.MNTH_ID AS MNTH_ID
		,A.NTWK_ACTY_START_MNTH AS PERD_MNTH
		,-1 AS NCALL
		,CAST(SUM(A.CHRG_AMNT) AS  DECIMAL(18,4)) AS CHRG_AMT
	FROM   ${DB_AGG}.MNTH_VAS_PRP_SHRE_DTL  A
	WHERE   A.MNTH_ID = '${MONTH_ID}' 
	GROUP BY 1,2,3  
) TGT
FULL JOIN 
(
	  SELECT 
	     CAST('${MONTH_ID}' AS INT) AS MNTH_ID , 
	     CAST(TO_CHAR (NTWK_ACTY_START_DT,'YYYYMM') AS INT)  AS PERD_MNTH ,  
	     -1 AS NCALL ,
	     CAST(SUM(CHRG_AMNT) AS DECIMAL(18,4)) AS CHRG_AMT
	  FROM    ${DB_AGG}.DAIL_VAS_PRP_SHRE_DTL 
	WHERE  TO_CHAR(REC_START_DT,'YYYYMM')  = '${MONTH_ID}' 
	GROUP BY 1,2,3
) SRC
  ON TGT.MNTH_ID = SRC.MNTH_ID
AND TGT.PERD_MNTH = SRC.PERD_MNTH ;


