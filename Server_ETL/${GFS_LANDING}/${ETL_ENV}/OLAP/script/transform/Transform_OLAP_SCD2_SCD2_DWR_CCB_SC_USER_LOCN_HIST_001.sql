/***********************************************************************
###################################################################################
#
# Project         :  DTAC - AEP
# Process name    :  DWR_CCB_SC_USER_LOCN_HIST
# Team            :  BI
# --------------------------------------------------------------------
# Purpose         :  SQL Script to load T3 To maintain daily master Sale Profile
# 
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  SOURCE TABLE : DTPVTO.DIM_CCB_SC_USER
# --------------------------------------------------------------------
#  TARGET TABLE : DTPVTB.DWR_CCB_SC_USER_LOCN_HIST
# ---------------------------------------------------------------------
# DATABASE VARIABLES AND SUBSTITUTE VALUES
#     ${DB_ODS}   =  DTDVTT    ** TO READ FROM T2 TABLE      **
#     ${DB_STAGE} =  DTDVTT    ** STAGING WORK DB            **
#     ${DB_TMP}   =  DTDVTT    ** TO CREATE TEMP TABLE       **
#     ${DB_LOG}   =  DTDVTL    ** TO INSERT LOG TABLE        **
#     ${DB_AGG}   =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3 **
#     ${DB_OPR}   =  DTDVTA_OPR** TO DELETE/INSERT/UPDATE T3 **
#  ---------------------------------------------------------------------
# Change History  :
# Version   Changed By            Date            Descriptions
# ---------------------------------------------------------------------
# 1.0       Sasipin S.            02-03-2021      Initial Version
###################################################################################
***********************************************************************/
CREATE LOCAL TEMPORARY TABLE TEMP_DIM_CCB_SC_USER ON COMMIT PRESERVE ROWS AS
SELECT 
	ODS.USER_CODE
        ,ODS.LOCN_CODE
        ,ODS.FILE_NAME
        ,ODS.FILE_DATE
        ,CASE 	WHEN HIST.USER_CODE IS NULL OR HIST.LOCN_CODE IS NULL THEN ODS.CRTD_DTTM
		ELSE ODS.LAST_CHNG_DTTM END AS RCRD_STRT_DT
FROM ${DB_ODS}.DIM_CCB_SC_USER AS ODS
LEFT JOIN ${DB_BASE}.DWR_CCB_SC_USER_LOCN_HIST AS HIST 
	ON ODS.USER_CODE = HIST.USER_CODE

WHERE ODS.FILE_DATE = '${DATE_DATE}'::DATE
	AND 
	( HIST.USER_CODE IS NULL OR HIST.LOCN_CODE <> ODS.LOCN_CODE );


-- INSERT INTO READY to TARGET
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	USER_CODE
	,LOCN_CODE
	,FILE_NAME
	,FILE_DATE
	,RCRD_STRT_DT
)
SELECT
	USER_CODE
        ,LOCN_CODE
        ,FILE_NAME
        ,FILE_DATE
        ,RCRD_STRT_DT
FROM TEMP_DIM_CCB_SC_USER
GROUP BY 1,2,3,4,5;
