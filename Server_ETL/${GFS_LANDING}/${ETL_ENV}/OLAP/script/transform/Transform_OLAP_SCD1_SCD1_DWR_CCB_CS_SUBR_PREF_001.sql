/* #######################################################################
#  Script        :  Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_SUBR_PREF_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  SCD1_DWR_CCB_CS_SUBR_PREF 
#  Team          :  BI
#  Developer     :  Puvadee
#  SA            :  Kosin Yodped
#  Description   :  Transaction Finance
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Vertica for Preparing SCD1
#  Target Table  :  DTPVTB.DWR_CCB_CS_SUBR_PREF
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
#  1.0       Puvade I.        2020-12-29         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */ 

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    SEQN,
    CUST_NUMB,
    SUBR_NUMB,
    CHNL_CODE,
    SRVC_CATG,
    DAY_PERD_CODE,
    STRT_DTTM,
    END_DTTM,
    CRTD_DTTM,
    CRTD_BY,
    LAST_CHNG_DTTM,
    LAST_CHNG_BY,
    SBSCRPN_ID,
    FILE_NAME,
    FILE_DATE,
    BUSINESS_DATE
)
SELECT 
    SEQN,
    CUST_NUMB,
    SUBR_NUMB,
    CHNL_CODE,
    SRVC_CATG,
    DAY_PERD_CODE,
    STRT_DTTM,
    END_DTTM,
    CRTD_DTTM,
    CRTD_BY,
    LAST_CHNG_DTTM,
    LAST_CHNG_BY,
    SBSCRPN_ID,
    FILE_NAME,
    FILE_DATE,
    DATE '${DATE_DATE}' AS BUSINESS_DATE
 FROM ${DB_ODS}.DWO_CCB_CS_SUBR_PREF
WHERE FILE_DATE = '${DATE_DATE}'::date ;
