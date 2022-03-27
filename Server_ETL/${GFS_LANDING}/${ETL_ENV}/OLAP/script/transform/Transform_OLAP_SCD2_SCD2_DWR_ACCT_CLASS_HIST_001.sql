/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_DWR_ACCT_CLASS_HIST_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  ${DB_BASE}.DWR_ACCT_CLASS_HIST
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
#  1.0  	 Krailas s.            28-08-2020    Initial Version

########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 CREATE TABLE TEMP > DWR_ACCT_CLASS_HIST_TEMP
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE DWR_ACCT_CLASS_HIST_TEMP  ON COMMIT PRESERVE ROWS AS
SELECT CUST.CUST_NUMB AS ACCT_ID
		,CASE WHEN CORP.SGMT_CODE =  1000 THEN 'C'
		-- WHEN CORP.SGMT_CODE =  2000 THEN 'S'
				WHEN CORP.SGMT_CODE IN  (2000,3000) THEN 'S'
			ELSE 'I'
		END AS CLSSFCN_TYP_CD
		,CASE WHEN CORP.SGMT_CODE =  1000 THEN 'Corporate'
			WHEN CORP.SGMT_CODE IN  (2000,3000) THEN 'SME'
			ELSE 'Individual' 
		END AS CLSSFCN_TYP_DSC
		,CUST.GRUP_CODE AS CORP_GRP_CD
		,CUST.FILE_NAME AS FILE_NAME
		,'${DATE_DATE}'::DATE AS FILE_DATE
		,CASE WHEN ACH.ACCT_ID IS NULL THEN CUST.CRTD_DTTM 
			 WHEN CORP.GRUP_CODE IS NULL THEN CUST.LAST_CHNG_DTTM 
			 WHEN CUST.LAST_CHNG_DTTM > CORP.LAST_CHNG_DTTM THEN CUST.LAST_CHNG_DTTM
			 ELSE CORP.LAST_CHNG_DTTM
		END AS RCRD_STRT_DT
		
FROM ${DB_ODS}.DWO_CCB_CS_CUST CUST

	LEFT OUTER JOIN ${DB_ODS}.DWO_CCB_CS_CORP_MAST AS CORP
	ON CUST.GRUP_CODE = CORP.GRUP_CODE
	AND CORP.FILE_DATE = '${DATE_DATE}'::DATE

	LEFT OUTER JOIN ${DB_BASE}.DWR_ACCT_CLASS_HIST AS ACH
	ON CUST.CUST_NUMB = ACH.ACCT_ID
	AND ACH.RCRD_END_DT = '9999-12-31 23:59:59'

WHERE CUST.FILE_DATE = '${DATE_DATE}'::DATE
GROUP BY 1,2,3,4,5,6,7
UNION
SELECT CUST.CUST_NUMB AS ACCT_ID
		,CASE WHEN CORP.SGMT_CODE =  1000 THEN 'C'
		--	WHEN CORP.SGMT_CODE =  2000 THEN 'S'
			WHEN CORP.SGMT_CODE IN (2000,3000) THEN 'S'
			ELSE 'I'
		END AS ACCT_CLASS_CD
		,CASE WHEN CORP.SGMT_CODE =  1000 THEN 'Corporate'
			WHEN CORP.SGMT_CODE IN  (2000,3000) THEN 'SME'
			ELSE 'Individual'
		END AS CLSSFCN_TYP_DSC
		,CUST.GRUP_CODE AS CORP_GRP_CD
		,CUST.FILE_NAME AS FILE_NAME
		,'${DATE_DATE}'::DATE AS FILE_DATE
		,CASE WHEN ACH.ACCT_ID IS NULL THEN CUST.CRTD_DTTM 
     			  WHEN CUST.LAST_CHNG_DTTM > CORP.LAST_CHNG_DTTM THEN CUST.LAST_CHNG_DTTM
     			 ELSE CORP.LAST_CHNG_DTTM
		END AS RCRD_STRT_DT 

FROM ${DB_ODS}.DWO_CCB_CS_CORP_MAST AS CORP

	INNER JOIN ${DB_BASE}.DWR_CCB_CS_CUST AS CUST
	ON CUST.GRUP_CODE = CORP.GRUP_CODE
	
	--INNER JOIN ${DB_ODS}.DWO_CCB_CS_CUST AS CUST 
	--ON CUST.GRUP_CODE = CORP.GRUP_CODE
	--AND CUST.FILE_DATE = '${DATE_DATE}'::DATE
	
	LEFT OUTER JOIN ${DB_BASE}.DWR_ACCT_CLASS_HIST AS ACH
	ON CUST.CUST_NUMB = ACH.ACCT_ID	
	AND ACH.RCRD_END_DT = '9999-12-31 23:59:59'
	
WHERE CORP.FILE_DATE = '${DATE_DATE}'::DATE 
GROUP BY 1,2,3,4,5,6,7;

/* -------------------------------------------------------------
 -- 
--------------------------------------------------------------*/ 

CREATE LOCAL TEMPORARY TABLE DWR_ACCT_CLASS_HIST_TEMP_2  ON COMMIT PRESERVE ROWS AS
SELECT  
	ACCT_ID
	,CLSSFCN_TYP_CD
	,CLSSFCN_TYP_DSC
	,CORP_GRP_CD
	,RCRD_STRT_DT
	,FILE_NAME
	,FILE_DATE
	,ROW_NUMBER() OVER (PARTITION BY ACCT_ID
        	,CLSSFCN_TYP_CD
        	,CLSSFCN_TYP_DSC
        	,CORP_GRP_CD
        	,RCRD_STRT_DT
		,FILE_DATE ORDER BY FILE_NAME ) AS ROW_N
FROM DWR_ACCT_CLASS_HIST_TEMP ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_ACCT_CLASS_HIST
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
ACCT_ID 
,CLSSFCN_TYP_CD
,CLSSFCN_TYP_DSC
,CORP_GRP_CD
,RCRD_STRT_DT
,FILE_NAME
,FILE_DATE
)
SELECT  ACCT_ID 
,CLSSFCN_TYP_CD
,CLSSFCN_TYP_DSC
,CORP_GRP_CD
,RCRD_STRT_DT
,FILE_NAME
,FILE_DATE

FROM DWR_ACCT_CLASS_HIST_TEMP_2
WHERE ROW_N = 1 ;
