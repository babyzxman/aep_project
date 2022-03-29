
/* #######################################################################
#  Script        :  Transform_OLAP_SCD2_SCD2_DWR_CCB_CS_BRBN_SBSP_HIST_FAT_Mercury_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  SCD2_DWR_CCB_CS_BRBN_SBSP_HIST_FAT_Mercury
#  Team          :  BI
#  Developer     :  Krailas S.
#  SA            :  Ugrit H.
#  Description   :  SQL Script for Mercury Project
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script for Mercury Project
#  Target Table  :  DTPVTB.DWR_CCB_CS_BRBN_SBSP_HIST_FAT_Mercury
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
#  1.0       Krailas S.     2021-09-27         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */

/*------------------------------------------------------------
CRETAE TEMP TABLE > DWR_CCB_CS_BRBN_SBSP_HIST_FAT_Mercury_TEMP
------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE DWR_CCB_CS_BRBN_SBSP_HIST_FAT_Mercury_TEMP ON COMMIT PRESERVE ROWS AS
SELECT
	ODS.SEQN
	,ODS.REFN_ID  
	,ODS.SBSP_TYPE
	,ODS.SBSP_CODE
	,ODS.STRT_DTTM
	,ODS.END_DTTM
	,ODS.CNCL_DESC
	,ODS.CRTD_DTTM
	,ODS.CRTD_BY
	,ODS.LAST_CHNG_DTTM
	,ODS.LAST_CHNG_BY
	,ODS.FILE NAME
	,ODS.FILE_DATE
	,ODS.LAST_CHNG_DTTM AS RCRD_STRT_DT
FROM ${DB_STAGE}.DWO_CCB_CS_BRBN_SBSP_FAT_Mercury AS ODS
LEFT JOIN ${DB_STAGE}.DWR_CCB_CS_BRBN_SBSP_FAT_Mercury AS HIST
	ON ODS.REFN_ID = HIST.REFN_ID
LEFT JOIN ${DB_STAGE}.DWR_CCB_CS_BRBN_SBSP_FAT_Mercury AS PREV
	ON ODS.REFN_ID = PREV.REFN_ID
	AND PREV.RCRD_END_DT = CAST('9999-12-31 23:59:59' AS TIMESTAMP)
WHERE ODS.FILE_DATE = '${DATE_DATE}'::DATE
AND ( DWR.SIM_INSTC_ID IS NULL
	OR
	PREV.LAST_CHNG_DTTM <> ODS.LAST_CHNG_DTTM );


/* -------------------------------------------------------------
--Insert/Update => DWR_CCB_CS_BRBN_SBSP_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	SEQN
	,REFN_ID
	,SBSP_TYPE
	,SBSP_CODE
	,SBSP_STRT_DTTM
	,SBSP_END_DTTM
	,CANCEL_DESC
	,CREATED_DTTM
	,CREATED_BY
	,LAST_CHNG_DTTM
	,LAST_CHNG_BY
	,FILE_NAME
	,FILE_DATE
	,BUSINESS_DATE
	,RCRD_STRT_DT
)
SELECT DISTINCT
	SEQN
	,REFN_ID
	,SBSP_TYPE
	,SBSP_CODE
	,STRT_DTTM AS SBSP_STRT_DTTM
	,END_DTTM AS SBSP_END_DTTM
	,CNCL_DESC AS CANCEL_DESC
	,CRTD_DTTM AS CREATED_DTTM
	,CRTD_BY AS CREATED_BY
	,LAST_CHNG_DTTM
	,LAST_CHNG_BY
	,FILE_NAME
	,FILE_DATE
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,RCRD_STRT_DT
FROM DWR_CCB_CS_BRBN_SBSP_HIST_FAT_Mercury_TEMP;


