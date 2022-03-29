/*#######################################################################
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_SCD2_DWR_SIM_ACTVN_HIST_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load SCD2
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTDVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTDVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTDVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTDVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       NARUEBEJ H.            29-09-2020      Initial Version
########################################################################*/

/*------------------------------------------------------------
CRETAE TEMP TABLE > DWR_SIM_ACTVN_HIST_TEMP
------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE DWR_SIM_ACTVN_HIST_TEMP ON COMMIT PRESERVE ROWS AS
SELECT
	ODS.CARD_NUMB as SIM_INSTC_ID
	,ODS.CARD_STTS as SIM_ACTVN_TYPE_CD
	,ODS.FILE_DATE
        ,ODS.FILE_NAME
	,CASE WHEN DWR.SIM_INSTC_ID IS NULL THEN ODS.CRTD_DTTM
	     ELSE ODS.LAST_CHNG_DTTM END AS RCRD_STRT_DT
FROM ${DB_ODS}.DWO_CCB_RD_CARD			AS ODS
LEFT JOIN ${DB_BASE}.DWR_SIM_ACTVN_HIST		AS DWR
ON ODS.CARD_NUMB = DWR.SIM_INSTC_ID
LEFT JOIN (
	SELECT * FROM  ${DB_BASE}.DWR_SIM_ACTVN_HIST
	WHERE RCRD_END_DT = '9999-12-31 23:59:59'
	) 					AS PREV
ON ODS.CARD_NUMB = PREV.SIM_INSTC_ID
WHERE ODS.FILE_DATE = '${DATE_DATE}'::DATE
AND (	DWR.SIM_INSTC_ID IS NULL 
	OR ODS.CARD_STTS <> PREV.SIM_ACTVN_TYPE_CD
    )
AND (	LAST_CHNG_DTTM >= '${DATE_DATE}||00:00:00' OR  
	CRTD_DTTM >=  '${DATE_DATE}||00:00:00' ) ;


/* -------------------------------------------------------------
 --Insert/Update => DWR_SIM_ACTVN_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	SIM_INSTC_ID,
	SIM_ACTVN_TYPE_CD,
    	FILE_DATE,
    	FILE_NAME,
    	RCRD_STRT_DT
)
SELECT
	SIM_INSTC_ID,
        SIM_ACTVN_TYPE_CD,
	FILE_DATE,
	FILE_NAME,
	RCRD_STRT_DT
FROM  DWR_SIM_ACTVN_HIST_TEMP
GROUP BY 1,2,3,4,5;

