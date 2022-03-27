/*######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CCB_RD_SIM_VALD.sql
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
#  1.0    Krailas s.            18-08-2020      Initial Version
#  2.0    Kanokwan R.           2022-03-16      [Database Optimization]: change step Reduce update amount
######################################################################## */
/* -------------------------------------------------------------
 --TRUNCATE => DWR_CCB_RD_SIM_VALD
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_RD_SIM_VALD
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	SEQN,
	TELP_NUMB,
	CARD_NUMB,
	SPCL_TYPE,
	TRNS_STTS,
	EXPR_DATE,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)
/*SELECT 
	SEQN,
        TELP_NUMB,
        CARD_NUMB,
        SPCL_TYPE,
        TRNS_STTS,
        EXPR_DATE,
        CRTD_DTTM,
        CRTD_BY,
        LAST_CHNG_DTTM,
        LAST_CHNG_BY,
        FILE_NAME,
        FILE_DATE, 
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
--,${EXECUTION_ID} AS  EXECUTION_ID
--,NULL AS PROCESS_NAME --wait for config parameter in framework
--,NULL AS DW_LAST_UPDATE_TIME --wait for config parameter in framework

FROM ${DB_ODS}.DWO_CCB_RD_SIM_VALD
WHERE FILE_DATE = '${DATE_DATE}'::date ; 
*/ 

SELECT  SRC.SEQN,
        SRC.TELP_NUMB,
        SRC.CARD_NUMB,
        SRC.SPCL_TYPE,
        SRC.TRNS_STTS,
        SRC.EXPR_DATE,
        SRC.CRTD_DTTM,
        SRC.CRTD_BY,
        SRC.LAST_CHNG_DTTM,
        SRC.LAST_CHNG_BY,
        SRC.FILE_NAME,
        SRC.FILE_DATE,
        '${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_ODS}.DWO_CCB_RD_SIM_VALD SRC
LEFT JOIN ${DB_BASE}.DWR_CCB_RD_SIM_VALD TGT
ON    SRC.SEQN = TGT.SEQN
AND   TGT.FILE_DATE = '${DATE_DATE}'::DATE -1 
WHERE SRC.FILE_DATE = '${DATE_DATE}'::DATE  
AND ( TGT.SEQN IS NULL       
   OR COALESCE(SRC.TELP_NUMB,'-')						 <> COALESCE(TGT.TELP_NUMB,'-')
   OR COALESCE(SRC.CARD_NUMB,'-')						 <> COALESCE(TGT.CARD_NUMB,'-')
   OR COALESCE(SRC.SPCL_TYPE,'-')						 <> COALESCE(TGT.SPCL_TYPE,'-')
   OR COALESCE(SRC.TRNS_STTS,'-')						 <> COALESCE(TGT.TRNS_STTS,'-')
   OR COALESCE(SRC.EXPR_DATE,'1900-01-01')				 <> COALESCE(TGT.EXPR_DATE,'1900-01-01')
   OR COALESCE(SRC.CRTD_DTTM,'1900-01-01 00:00:00')		 <> COALESCE(TGT.CRTD_DTTM,'1900-01-01 00:00:00')
   OR COALESCE(SRC.CRTD_BY,'-')							 <> COALESCE(TGT.CRTD_BY,'-')
   OR COALESCE(SRC.LAST_CHNG_DTTM,'1900-01-01 00:00:00') <> COALESCE(TGT.LAST_CHNG_DTTM,'1900-01-01 00:00:00')
   OR COALESCE(SRC.LAST_CHNG_BY,'-')					 <> COALESCE(TGT.LAST_CHNG_BY,'-')
    );