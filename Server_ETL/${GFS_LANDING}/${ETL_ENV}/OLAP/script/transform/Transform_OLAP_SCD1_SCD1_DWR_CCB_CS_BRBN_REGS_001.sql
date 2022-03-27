
/* #######################################################################
#  Script        :  Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_BRBN_REGS_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  SCD1_DWR_CCB_CS_BRBN_REGS
#  Team          :  BI
#  Developer     :  Sasipin S.
#  SA            :  Ugrit H.
#  Description   :  SQL Script for Mercury Project
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script for Mercury Project
#  Target Table  :  DTPVTB.DWR_CCB_CS_BRBN_REGS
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
#  1.0       Sasipin S.     2021-08-17         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */


/* -------------------------------------------------------------
 --TRUNCATE => DTPVTT.DWR_CCB_CS_BRBN_REGS_SCD1
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_BRBN_REGS
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
        REFN_ID
        ,CUST_NUMB
        ,SUBR_NUMB
        ,SBSCRPN_ID
        ,SERVICE_STATUS
        ,SERVICE_STRT_DTTM
        ,SERVICE_END_DTTM
        ,CANCEL_DESC
        ,CREATED_DTTM
        ,CREATED_BY
        ,LAST_CHNG_DTTM
        ,LAST_CHNG_BY
        ,FILE_NAME
        ,FILE_DATE
        ,BUSINESS_DATE
)
SELECT
        REGS.REFN_ID
        ,REGS.CUST_NUMB
        ,REGS.SUBR_NUMB
        ,REGS.SBSCRPN_ID
        ,REGS.SRVC_STTS AS SERVICE_STATUS
        ,REGS.STRT_DTTM AS SERVICE_STRT_DTTM
        ,REGS.END_DTTM AS SERVICE_END_DTTM
        ,REGS.CNCL_DESC AS CANCEL_DESC
        ,REGS.CRTD_DTTM AS CREATED_DTTM
        ,REGS.CRTD_BY AS CREATED_BY
        ,REGS.LAST_CHNG_DTTM
        ,REGS.LAST_CHNG_BY
        ,REGS.FILE_NAME
        ,REGS.FILE_DATE
        ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM DTPVTO.DWO_CCB_CS_BRBN_REGS AS REGS
WHERE REGS.FILE_DATE = '${DATE_DATE}'::DATE
AND REGS.CUST_NUMB IS NOT NULL;

