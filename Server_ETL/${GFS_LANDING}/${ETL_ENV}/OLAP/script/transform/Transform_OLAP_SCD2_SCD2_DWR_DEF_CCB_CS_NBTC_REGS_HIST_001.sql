/*#######################################################################
#  Project         :  DTAC - AEP
#  Process name    :  SCD2_DWR_DEF_CCB_CS_NBTC_REGS_HIST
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
#  1.0       Nattawut K.            2024-01-11      Initial Version
########################################################################*/
truncate table ${DB_STAGE}.${RTG_TABLE_NAME};


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	SEQN,
    CUST_NUMB,
    SUBR_NUMB,
    TELP_TYPE,
    ID_NUMB,
    REGS_DTTM,
    RETL_CODE,
    TRNS_STTS,
    MSSG_CODE,
    CRTD_DTTM,
    CRTD_BY,
    LAST_CHNG_DTTM,
    LAST_CHNG_BY,
    SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE,
	RCRD_STRT_DT

)
SELECT SEQN,
       CUST_NUMB,
       SUBR_NUMB,
       TELP_TYPE,
       ID_NUMB,
       REGS_DTTM,
       RETL_CODE,
       TRNS_STTS,
       MSSG_CODE,
       CRTD_DTTM,
       CRTD_BY,
       LAST_CHNG_DTTM,
       LAST_CHNG_BY,
       SBSCRPN_ID,	
       FILE_NAME,
       FILE_DATE,
	   '${DATE_DATE} 00:00:00' AS RCRD_STRT_DT
FROM  ${DB_ODS}.DWO_CCB_CS_NBTC_REGS
WHERE FILE_DATE = '${DATE_DATE}'::DATE ;

