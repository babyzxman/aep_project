/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CCB_CS_PMPT_REGN.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To To maintain transaction partner person.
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
#  1.0       Puvadee I.            21-00-2020      Initial Version
#  2.0       Kanokwan R.           2022-03-16      [Database Optimization]: change step Reduce update amount
########################################################################*/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_CCB_CS_PMPT_REGN_SCD1
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;
/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_PMPT_REGN_SCD1
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	SEQN,
	CUST_NUMB,
	SUBR_NUMB,
	BLPD_CODE,
	STRT_DTTM,
	END_DTTM,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	CARD_NUMB,
	REGS_FLAG,
	SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)
/*
SELECT 
	SEQN,
	CUST_NUMB,
	SUBR_NUMB,
	BLPD_CODE,
	STRT_DTTM,
	END_DTTM,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	CARD_NUMB,
	REGS_FLAG,
	SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
 FROM ${DB_ODS}.DWO_CCB_CS_PMPT_REGN 
 WHERE FILE_DATE = '${DATE_DATE}'::date ; 
 */ 
 
 SELECT A.SEQN,
        A.CUST_NUMB,
        A.SUBR_NUMB,
        A.BLPD_CODE,
        A.STRT_DTTM,
        A.END_DTTM,
        A.CRTD_DTTM,
        A.CRTD_BY,
        A.LAST_CHNG_DTTM,
        A.LAST_CHNG_BY,
        A.CARD_NUMB,
        A.REGS_FLAG,
        A.SBSCRPN_ID,
        A.FILE_NAME,
        A.FILE_DATE,
        '${DATE_DATE}'::DATE AS BUSINESS_DATE
 FROM ${DB_ODS}.DWO_CCB_CS_PMPT_REGN A
 LEFT JOIN ${DB_BASE}.DWR_CCB_CS_PMPT_REGN B
 ON    A.SEQN = B.SEQN
 AND   B.FILE_DATE = '${DATE_DATE}'::DATE -1
 WHERE A.FILE_DATE = '${DATE_DATE}'::DATE 
 AND ( B.SEQN IS NULL
    OR COALESCE(A.CUST_NUMB,-1)                         <> COALESCE(B.CUST_NUMB,-1)
    OR COALESCE(A.SUBR_NUMB,'-')                        <> COALESCE(B.SUBR_NUMB,'-')
    OR COALESCE(A.BLPD_CODE,'-')                        <> COALESCE(B.BLPD_CODE,'-')
    OR COALESCE(A.STRT_DTTM,'1900-01-01 00:00:00')      <> COALESCE(B.STRT_DTTM,'1900-01-01 00:00:00')
    OR COALESCE(A.END_DTTM,'1900-01-01 00:00:00')       <> COALESCE(B.END_DTTM,'1900-01-01 00:00:00')
    OR COALESCE(A.CRTD_DTTM,'1900-01-01 00:00:00')      <> COALESCE(B.CRTD_DTTM,'1900-01-01 00:00:00')
    OR COALESCE(A.CRTD_BY,'-')                          <> COALESCE(B.CRTD_BY,'-')
    OR COALESCE(A.LAST_CHNG_DTTM,'1900-01-01 00:00:00') <> COALESCE(B.LAST_CHNG_DTTM,'1900-01-01 00:00:00')
    OR COALESCE(A.LAST_CHNG_BY,'-')                     <> COALESCE(B.LAST_CHNG_BY,'-')
    OR COALESCE(A.CARD_NUMB,'-')                        <> COALESCE(B.CARD_NUMB,'-')
    OR COALESCE(A.REGS_FLAG,'-')                        <> COALESCE(B.REGS_FLAG,'-')
    OR COALESCE(A.SBSCRPN_ID,-1)                        <> COALESCE(B.SBSCRPN_ID,-1)
    );
