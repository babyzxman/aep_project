/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_SPKD_PCN_001.sql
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
#  1.0  Krailas s.            17-08-2020    Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DTPVTB.DWR_CCB_CS_SPKD_PCN
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DTPVTB.DWR_CCB_CS_SPKD_PCN 
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}(
        SEQN,
        CUST_NUMB,
        SUBR_NUMB,
        PKGP_CODE,
        PACK_CODE,
        PACK_TYPE,
        ARTM_CODE,
        DISC_CODE,
        PACK_STRT_DTTM,
        PACK_END_DTTM,
        SWOF_DTTM,
        EXPR_FLAG,
        CRTD_DTTM,
        CRTD_BY,
        LAST_CHNG_DTTM,
        LAST_CHNG_BY,
        PROV_STRT_DTTM,
        SBSCRPN_ID,
        FILE_NAME,
        FILE_DATE,
        BUSINESS_DATE 
        )
SELECT
        SEQN,
        CUST_NUMB,
        SUBR_NUMB,
        PKGP_CODE,
        PACK_CODE,
        PACK_TYPE,
        ARTM_CODE,
        DISC_CODE,
        PACK_STRT_DTTM,
        PACK_END_DTTM,
        SWOF_DTTM,
        EXPR_FLAG,
        CRTD_DTTM,
        CRTD_BY,
        LAST_CHNG_DTTM,
        LAST_CHNG_BY,
        PROV_STRT_DTTM,
        SBSCRPN_ID,
        FILE_NAME,
        FILE_DATE,
        '${DATE_DATE}'::date AS BUSINESS_DATE
FROM  (
        SELECT  ODS.*
                ,ROW_NUMBER() OVER(PARTITION BY SEQN, SUBR_NUMB ORDER BY COL1 ASC, EXPR_FLAG DESC) AS ROW_NUM
        FROM (  SELECT  SEQN,
                        CUST_NUMB,
                        SUBR_NUMB,
                        PKGP_CODE,
                        PACK_CODE,
                        PACK_TYPE,
                        ARTM_CODE,
                        DISC_CODE,
                        PACK_STRT_DTTM,
                        PACK_END_DTTM,
                        SWOF_DTTM,
                        EXPR_FLAG,
                        CRTD_DTTM,
                        CRTD_BY,
                        LAST_CHNG_DTTM,
                        LAST_CHNG_BY,
                        PROV_STRT_DTTM,
                        SBSCRPN_ID,
                        FILE_NAME,
                        FILE_DATE,
                        1 AS COL1
                FROM ${DB_ODS}.DWO_CCB_PMPT_SPKD
		WHERE FILE_DATE = '${DATE_DATE}'::date 

                UNION ALL
                SELECT  SEQN,
                        CUST_NUMB,
                        SUBR_NUMB,
                        PKGP_CODE,
                        PACK_CODE,
                        PACK_TYPE,
                        ARTM_CODE,
                        DISC_CODE,
                        PACK_STRT_DTTM,
                        PACK_END_DTTM,
                        SWOF_DTTM,
                        EXPR_FLAG,
                        CRTD_DTTM,
                        CRTD_BY,
                        LAST_CHNG_DTTM,
                        LAST_CHNG_BY,
                        PROV_STRT_DTTM,
                        SBSCRPN_ID,
                        FILE_NAME,
                        FILE_DATE,
                        2 AS COL1
                FROM ${DB_ODS}.DWO_CCB_CS_SPKD_PCN     
		WHERE FILE_DATE = '${DATE_DATE}'::date  ) ODS
) TB_MAIN
WHERE   ROW_NUM = 1;














