/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_ACCT_GROUP_CD_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_ACCT_GROUP_CD_HIST.sql
#  Team            :  BI
#  Developer       :  SASIPIN S.
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script 
#  Target Table    :  DTPVTB.DWR_ACCT_GROUP_CD_HIST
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
#  1.0       sasipin s.         2020-11-16       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
 /*---------------------------------------------------------------
---------------------PROCESS MAIN OF USER_HIST-------------------
---------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_MAIN ON COMMIT PRESERVE ROWS AS 
SELECT 
	ODS.CUST_NUMB as ACCT_ID
	,ODS.GRUP_CODE as GROUP_CD
	,CASE 	WHEN HIST.ACCT_ID IS NULL THEN ODS.CRTD_DTTM
		ELSE ODS.LAST_CHNG_DTTM END AS RCRD_STRT_DT
	,ODS.FILE_NAME
	,ODS.FILE_DATE
FROM ${DB_ODS}.DWO_CCB_CS_CUST AS ODS
LEFT JOIN ${DB_BASE}.DWR_ACCT_GROUP_CD_HIST AS HIST		----- FINDIGN NEW RECORDS
ON ODS.CUST_NUMB = HIST.ACCT_ID

LEFT JOIN 
	(	SELECT * 
		FROM ${DB_BASE}.DWR_ACCT_GROUP_CD_HIST
		WHERE RCRD_END_DT = '9999-12-31 23:59:59'
	) AS PREV						----- FINDING CHANGED RECORDS
ON ODS.CUST_NUMB = PREV.ACCT_ID

WHERE ODS.FILE_DATE = '${DATE_DATE}'::DATE
AND (	HIST.ACCT_ID IS NULL 
		OR 
		(	PREV.GROUP_CD <> ODS.GRUP_CODE
		)
	)
group by 1,2,3,4,5; 

/*---------------------------------------------------------------
------insert/ update --> DTPVTT.DWR_ACCT_GROUP_CD_HIST_SCD2 -------
---------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
	ACCT_ID
	,GROUP_CD
	,FILE_NAME 
	,FILE_DATE
	,RCRD_STRT_DT
) 
SELECT DISTINCT
        ACCT_ID
        ,GROUP_CD
        ,FILE_NAME
        ,FILE_DATE
        ,RCRD_STRT_DT
FROM TEMP_MAIN;
	
