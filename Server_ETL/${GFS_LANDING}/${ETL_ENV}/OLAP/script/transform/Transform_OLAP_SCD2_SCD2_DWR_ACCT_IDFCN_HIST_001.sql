/*#######################################################################
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_SCD2_DWR_ACCT_IDFCN_HIST_001.sql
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
CRETAE TEMP TABLE > DWR_ACCT_IDFCN_HIST_TEMP
------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE DWR_ACCT_IDFCN_HIST_TEMP ON COMMIT PRESERVE ROWS AS
SELECT
	CUST_NUMB AS ACCT_ID,
        ODS.ID_NUMB,
	ODS.ID_TYPE,
	ODS.FILE_DATE,
        ODS.FILE_NAME,
	CASE WHEN DWR.ACCT_ID IS NULL THEN ODS.CRTD_DTTM
	     ELSE ODS.LAST_CHNG_DTTM END AS RCRD_STRT_DT
FROM ${DB_ODS}.DWO_CCB_CS_CUST			AS ODS
LEFT JOIN ${DB_BASE}.DWR_ACCT_IDFCN_HIST	AS DWR
ON ODS.CUST_NUMB = DWR.ACCT_ID
LEFT JOIN (
	SELECT * FROM  ${DB_BASE}.DWR_ACCT_IDFCN_HIST
	WHERE RCRD_END_DT = '9999-12-31 23:59:59'
	) 					AS PREV
ON ODS.CUST_NUMB = PREV.ACCT_ID
WHERE ODS.FILE_DATE = '${DATE_DATE}'::DATE
AND (	DWR.ACCT_ID IS NULL 
	OR ODS.ID_NUMB <> PREV.ID_NUMB
	OR ODS.ID_TYPE <> PREV.ID_TYPE
    );

/* -------------------------------------------------------------
 --Insert/Update => DWR_ACCT_IDFCN_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	ACCT_ID,
	ID_NUMB,
	ID_TYPE,
    	FILE_DATE,
    	FILE_NAME,
    	RCRD_STRT_DT
)
SELECT
	ACCT_ID,
        ID_NUMB,
	ID_TYPE,
	FILE_DATE,
	FILE_NAME,
	RCRD_STRT_DT
FROM  DWR_ACCT_IDFCN_HIST_TEMP
group by 1,2,3,4,5,6;

