/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_SNRO_DIY_001.sql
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
#  1.0       Sunisa N.             13-05-2021      Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DTPVTB.DWR_CCB_CS_SNRO_DIY
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DTPVTB.DWR_CCB_CS_SNRO_DIY 
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}(
        SNRO_ID,
        TRIF_VALD_PERD,
        TRIF_QTTY_VOCD,
        TRIF_QTTY_DATD,
        SRVC_BNFT_SOCL,
        SRVC_BNFT_ENTR,
        SRVC_BNFT_GAME,
        SRVC_BNFT_SHOP,
        TRIF_REGS_AMNT,
        MRP_AMNT,
        DISC_AMNT,
        DISC_PERC,
        PACK_CODE,
        TRIF_OFFR_VOCD,
        TRIF_OFFR_DATD,
        TRIF_OFFR_SOCL,
        TRIF_OFFR_ENTR,
        TRIF_OFFR_GAME,
        TRIF_OFFR_SHOP,
        CRTD_DTTM,
        CRTD_BY,
        LAST_CHNG_DTTM,
        LAST_CHNG_BY,
        FILE_NAME,
        FILE_DATE,
        BUSINESS_DATE 
        )
SELECT  SNRO_ID,
        TRIF_VALD_PERD,
        TRIF_QTTY_VOCD,
        TRIF_QTTY_DATD,
        SRVC_BNFT_SOCL,
        SRVC_BNFT_ENTR,
        SRVC_BNFT_GAME,
        SRVC_BNFT_SHOP,
        TRIF_REGS_AMNT,
        MRP_AMNT,
        DISC_AMNT,
        DISC_PERC,
        PACK_CODE,
        TRIF_OFFR_VOCD,
        TRIF_OFFR_DATD,
        TRIF_OFFR_SOCL,
        TRIF_OFFR_ENTR,
        TRIF_OFFR_GAME,
        TRIF_OFFR_SHOP,
        CRTD_DTTM,
        CRTD_BY,
        LAST_CHNG_DTTM,
        LAST_CHNG_BY,
        FILE_NAME,
        FILE_DATE,
        '${DATE_DATE}'::date AS BUSINESS_DATE
FROM   ${DB_ODS}.DIM_CCB_CS_SNRO_DIY
WHERE  FILE_DATE = '${DATE_DATE}'::date;

