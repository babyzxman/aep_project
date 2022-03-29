/* #######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CCB_CS_RSET_NXCL.sql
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
#  1.0  Krailas s.            18-08-2020    Initial Version
#  2.0    Kanokwan R.           2022-03-16      [Database Optimization]: change step Reduce update amount
######################################################################## */
/* -------------------------------------------------------------
 --TRUNCATE => DWR_CCB_CS_RSET_NXCL
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_RSET_NXCL
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	SEQN,
	CUST_NUMB,
	SUBR_NUMB,
	BLPD_CODE,
	EXST_PKGP_CODE,
	NEXT_PKGP_CODE,
	STRT_DATE,
	CHRG_FLAG,
	TRNS_STTS,
	MSSG_CODE,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)
/*SELECT 
	SEQN,
	CUST_NUMB,
	SUBR_NUMB,
	BLPD_CODE,
	EXST_PKGP_CODE,
	NEXT_PKGP_CODE,
	STRT_DATE,
	CHRG_FLAG,
	TRNS_STTS,
	MSSG_CODE,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	SBSCRPN_ID,
        FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
--,${EXECUTION_ID} AS  EXECUTION_ID
--,NULL AS PROCESS_NAME --wait for config parameter in framework
--,NULL AS DW_LAST_UPDATE_TIME --wait for config parameter in framework

FROM ${DB_ODS}.DWO_CCB_CS_RSET_NXCL
WHERE FILE_DATE = '${DATE_DATE}'::date ;
*/

SELECT  SRC.SEQN,
        SRC.CUST_NUMB,
        SRC.SUBR_NUMB,
        SRC.BLPD_CODE,
        SRC.EXST_PKGP_CODE,
        SRC.NEXT_PKGP_CODE,
        SRC.STRT_DATE,
        SRC.CHRG_FLAG,
        SRC.TRNS_STTS,
        SRC.MSSG_CODE,
        SRC.CRTD_DTTM,
        SRC.CRTD_BY,
        SRC.LAST_CHNG_DTTM,
        SRC.LAST_CHNG_BY,
        SRC.SBSCRPN_ID,
        SRC.FILE_NAME,
        SRC.FILE_DATE,
        '${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_ODS}.DWO_CCB_CS_RSET_NXCL SRC
LEFT JOIN ${DB_BASE}.DWR_CCB_CS_RSET_NXCL TGT
ON    SRC.SEQN = TGT.SEQN
AND   TGT.FILE_DATE = '${DATE_DATE}'::DATE -1 
WHERE SRC.FILE_DATE = '${DATE_DATE}'::DATE  
AND  (TGT.SEQN IS NULL
     OR COALESCE(SRC.CUST_NUMB,-1)       <> COALESCE(TGT.CUST_NUMB,-1)
     OR COALESCE(SRC.SUBR_NUMB,'-')      <> COALESCE(TGT.SUBR_NUMB,'-')
     OR COALESCE(SRC.BLPD_CODE,'-')      <> COALESCE(TGT.BLPD_CODE,'-')
     OR COALESCE(SRC.EXST_PKGP_CODE,'-') <> COALESCE(TGT.EXST_PKGP_CODE,'-')
     OR COALESCE(SRC.NEXT_PKGP_CODE,'-') <> COALESCE(TGT.NEXT_PKGP_CODE,'-')
     OR COALESCE(SRC.STRT_DATE,'1900-01-01')      <> COALESCE(TGT.STRT_DATE,'1900-01-01') 
     OR COALESCE(SRC.CHRG_FLAG,'-')      <> COALESCE(TGT.CHRG_FLAG,'-')
     OR COALESCE(SRC.TRNS_STTS,'-')      <> COALESCE(TGT.TRNS_STTS,'-')
     OR COALESCE(SRC.MSSG_CODE,-1)       <> COALESCE(TGT.MSSG_CODE,-1)
     OR COALESCE(SRC.CRTD_DTTM,'1900-01-01 00:00:00')     <> COALESCE(TGT.CRTD_DTTM,'1900-01-01 00:00:00')
     OR COALESCE(SRC.CRTD_BY,'-')        <> COALESCE(TGT.CRTD_BY,'-')
     OR COALESCE(SRC.LAST_CHNG_DTTM,'1900-01-01 00:00:00') <> COALESCE(TGT.LAST_CHNG_DTTM,'1900-01-01 00:00:00')
     OR COALESCE(SRC.LAST_CHNG_BY,'-')   <> COALESCE(TGT.LAST_CHNG_BY,'-')
     OR COALESCE(SRC.SBSCRPN_ID,-1)      <> COALESCE(TGT.SBSCRPN_ID,-1)
);
