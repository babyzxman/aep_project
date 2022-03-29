/*######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_PMPT_RWRD_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain daily master Sale Profile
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
#  1.0  Sasipin  s.           	 21-08-2020    Initial Version
#  2.0    Kanokwan R.           2022-03-16      [Database Optimization]: change step Reduce update amount
#######################################################################*/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_CCB_CS_PTRW_BRTH
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_PTRW_BRTH 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	HRDW_NUMB,
	BRND_CODE,
	MODL_CODE,
	LIVE_FLAG,
	HRDW_STTS,
	SWOF_DATE,
	SNGL_INDC,
	XTNL_HRDW_FLAG,
	IMPT_BY,
	BTCH_NUMB,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)
/*
SELECT
	HRDW_NUMB,
	BRND_CODE,
	MODL_CODE,
	LIVE_FLAG,
	HRDW_STTS,
	SWOF_DATE,
	SNGL_INDC,
	XTNL_HRDW_FLAG,
	IMPT_BY,
	BTCH_NUMB,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DWO_CCB_RD_HRDW_PCN
WHERE FILE_DATE = '${DATE_DATE}'::date ;
*/ 

SELECT  SRC.HRDW_NUMB,
        SRC.BRND_CODE,
        SRC.MODL_CODE,
        SRC.LIVE_FLAG,
        SRC.HRDW_STTS,
        SRC.SWOF_DATE,
        SRC.SNGL_INDC,
        SRC.XTNL_HRDW_FLAG,
        SRC.IMPT_BY,
        SRC.BTCH_NUMB,
        SRC.CRTD_DTTM,
        SRC.CRTD_BY,
        SRC.LAST_CHNG_DTTM,
        SRC.LAST_CHNG_BY,
        SRC.FILE_NAME,
        SRC.FILE_DATE,
        '${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM  ${DB_ODS}.DWO_CCB_RD_HRDW_PCN SRC
LEFT JOIN ${DB_BASE}.DWR_CCB_RD_HRDW_PCN TGT
ON    SRC.HRDW_NUMB = TGT.HRDW_NUMB
AND   TGT.FILE_DATE = '${DATE_DATE}'::DATE -1 
WHERE SRC.FILE_DATE = '${DATE_DATE}'::DATE  
AND  ( TGT.HRDW_NUMB IS NULL
    OR COALESCE(SRC.BRND_CODE,'-')                         <> COALESCE(TGT.BRND_CODE,'-')
    OR COALESCE(SRC.MODL_CODE,'-')                         <> COALESCE(TGT.MODL_CODE,'-')
    OR COALESCE(SRC.LIVE_FLAG,'-')                         <> COALESCE(TGT.LIVE_FLAG,'-')
    OR COALESCE(SRC.HRDW_STTS,'-')                         <> COALESCE(TGT.HRDW_STTS,'-')
    OR COALESCE(SRC.SWOF_DATE,'1900-01-01')                <> COALESCE(TGT.SWOF_DATE,'1900-01-01')
    OR COALESCE(SRC.SNGL_INDC,'-')                         <> COALESCE(TGT.SNGL_INDC,'-')
    OR COALESCE(SRC.XTNL_HRDW_FLAG,'-')                    <> COALESCE(TGT.XTNL_HRDW_FLAG,'-')
    OR COALESCE(SRC.IMPT_BY,'-')                           <> COALESCE(TGT.IMPT_BY,'-')
    OR COALESCE(SRC.BTCH_NUMB,'-')                         <> COALESCE(TGT.BTCH_NUMB,'-')
    OR COALESCE(SRC.CRTD_DTTM,'1900-01-01 00:00:00')       <> COALESCE(TGT.CRTD_DTTM,'1900-01-01 00:00:00') 
    OR COALESCE(SRC.CRTD_BY,'-')                           <> COALESCE(TGT.CRTD_BY,'-')
    OR COALESCE(SRC.LAST_CHNG_DTTM,'1900-01-01 00:00:00')  <> COALESCE(TGT.LAST_CHNG_DTTM,'1900-01-01 00:00:00') 
    OR COALESCE(SRC.LAST_CHNG_BY,'-')                      <> COALESCE(TGT.LAST_CHNG_BY,'-')
     );
