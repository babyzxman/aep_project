/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_CCB_SC_USER_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CCB_SC_USER_HIST.sql
#  Team            :  BI
#  Developer       :  SASIPIN S.
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script 
#  Target Table    :  DTPVTB.DWR_CCB_SC_USER_HIST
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
#  1.1       Watcharin KO       2023-08-22       change condtition case join null
#  ---------------------------------------------------------------------
########################################################################*/
 /*---------------------------------------------------------------
---------------------PROCESS MAIN OF USER_HIST-------------------
---------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_MAIN_USER ON COMMIT PRESERVE ROWS AS 
SELECT 
	ODS.USER_CODE
	,ODS.GRUP_CODE 
	,ODS.LOCN_CODE 
	,ODS.DATA_GRUP 
	,ODS.USER_NAME 
	,ODS.WEB_GRUP_CODE 
	,ODS.USER_CHNL
	,ODS.EFFC_DATE 
	,ODS.EXPR_DATE 
	,ODS.CRTD_DTTM 
	,ODS.CRTD_BY 
	,ODS.LAST_CHNG_DTTM 
	,ODS.LAST_CHNG_BY
	,CASE 	WHEN HIST.USER_CODE IS NULL THEN ODS.CRTD_DTTM
		ELSE ODS.LAST_CHNG_DTTM END AS RCRD_STRT_DT
	,ODS.FILE_NAME
	,ODS.FILE_DATE
FROM ${DB_ODS}.DIM_CCB_SC_USER AS ODS
LEFT JOIN ${DB_BASE}.DWR_CCB_SC_USER_HIST AS HIST		----- FINDIGN NEW RECORDS
ON ODS.USER_CODE = HIST.USER_CODE

LEFT JOIN 
	(	SELECT * 
		FROM ${DB_BASE}.DWR_CCB_SC_USER_HIST
		WHERE RCRD_END_DT = '9999-12-31 23:59:59'
	) AS PREV						----- FINDING CHANGED RECORDS
ON ODS.USER_CODE = PREV.USER_CODE

WHERE ODS.FILE_DATE = '${DATE_DATE}'::DATE
AND (	HIST.USER_CODE IS NULL 
		OR 
		(	   PREV.GRUP_CODE      <=> ODS.GRUP_CODE
			OR PREV.LOCN_CODE      <=> ODS.LOCN_CODE
			OR PREV.DATA_GRUP      <=> ODS.DATA_GRUP
			OR PREV.USER_NAME      <=> ODS.USER_NAME
			OR PREV.WEB_GRUP_CODE  <=> ODS.WEB_GRUP_CODE
			OR PREV.USER_CHNL      <=> ODS.USER_CHNL
			OR PREV.EFFC_DATE      <=> ODS.EFFC_DATE
			OR PREV.EXPR_DATE      <=> ODS.EXPR_DATE
			OR PREV.CRTD_DTTM      <=> ODS.CRTD_DTTM
			OR PREV.CRTD_BY        <=> ODS.CRTD_BY
			OR PREV.LAST_CHNG_DTTM <=> ODS.LAST_CHNG_DTTM
			OR PREV.LAST_CHNG_BY   <=> ODS.LAST_CHNG_BY
		)
	); 

/*---------------------------------------------------------------
------insert/ update --> DTPVTT.DWR_CCB_SC_USER_HIST_SCD2 -------
---------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
	USER_CODE
	,GRUP_CODE 
	,LOCN_CODE 
	,DATA_GRUP 
	,USER_NAME 
	,WEB_GRUP_CODE 
	,USER_CHNL
	,EFFC_DATE 
	,EXPR_DATE 
	,CRTD_DTTM 
	,CRTD_BY 
	,LAST_CHNG_DTTM 
	,LAST_CHNG_BY
	,FILE_NAME 
	,FILE_DATE
	,RCRD_STRT_DT
) 
SELECT 
	USER_CODE
	,GRUP_CODE 
	,LOCN_CODE 
	,DATA_GRUP 
	,USER_NAME 
	,WEB_GRUP_CODE 
	,USER_CHNL
	,EFFC_DATE 
	,EXPR_DATE 
	,CRTD_DTTM 
	,CRTD_BY 
	,LAST_CHNG_DTTM 
	,LAST_CHNG_BY
	,FILE_NAME 
	,FILE_DATE
	,RCRD_STRT_DT
FROM TEMP_MAIN_USER
GROUP by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16;
	
  






