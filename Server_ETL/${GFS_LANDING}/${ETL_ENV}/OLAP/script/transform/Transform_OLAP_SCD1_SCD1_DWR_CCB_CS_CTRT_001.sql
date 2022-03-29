/*#######################################################################
# Script Name           : Transform_OLAP_DWR_CCB_CS_CTRT_SCD1_001.sql
# Project               : Debt Device Collection
# Area                  : SCD1
# Process Name          : SCD1_DWR_CCB_CS_CTRT
# Team                  : BI
# Developer             : Watcharin KO.
# SA                    : Paradee Leelasettakul
# Description           :
# --------------------------------------------------------------------
# Source table          :  ${DB_ODS}.DWO_CCB_CS_CTRT
# ---------------------------------------------------------------------
# Target Table          :  ${DB_BASE}.DWR_CCB_CS_CTRT
# ---------------------------------------------------------------------
# Substitute Values And Database Variables
#          VERTICA       =  ${DB_RUNNING}
#          BUSINESSDATE  =  ${DATE_DATE}
#          DTPVTT        =  ${DB_STAGE}
#          DTPVTO        =  ${DB_ODS}
#          DTPVTA        =  ${DB_AGG}
#          DTPVTC        =  ${DB_TRG}
#          DTPVTB        =  ${DB_BASE}
# ---------------------------------------------------------------------
# Change History:
# Version   Changed By              Date               Descriptions
# ---------------------------------------------------------------------
# 1.0       Watcharin KO.           2021-07-23         Initial Version
# ---------------------------------------------------------------------
########################################################################*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
 (
     CTRT_NUMB
    ,CUST_NUMB
    ,SUBR_NUMB
    ,CTRT_TYPE
    ,STRT_DTTM
    ,END_DTTM
    ,INIT_END_DTTM
    ,CTRT_PERD
    ,CTRT_UNIT
    ,FEE_AMNT
    ,DEBT_AMNT
    ,REFN_NUMB
    ,CTRT_DESC
    ,SPKD_SEQN
    ,PACK_CODE
    ,END_CTRT_RESN
    ,END_REQS_BY
    ,END_APRV_BY
    ,CRTD_DTTM
    ,CRTD_BY
    ,LAST_CHNG_DTTM
    ,LAST_CHNG_BY
    ,SBSCRPN_ID
    ,FILE_NAME
    ,FILE_DATE
    ,BUSINESS_DATE
 )
SELECT
     CTRT_NUMB
    ,CUST_NUMB
    ,SUBR_NUMB
    ,CTRT_TYPE
    ,STRT_DTTM
    ,END_DTTM
    ,INIT_END_DTTM
    ,CTRT_PERD
    ,CTRT_UNIT
    ,FEE_AMNT
    ,DEBT_AMNT
    ,REFN_NUMB
    ,CTRT_DESC
    ,SPKD_SEQN
    ,PACK_CODE
    ,END_CTRT_RESN
    ,END_REQS_BY
    ,END_APRV_BY
    ,CRTD_DTTM
    ,CRTD_BY
    ,LAST_CHNG_DTTM
    ,LAST_CHNG_BY
    ,SBSCRPN_ID
    ,FILE_NAME
    ,FILE_DATE
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM  ${DB_ODS}.DWO_CCB_CS_CTRT
WHERE FILE_DATE = '${DATE_DATE}'::DATE;

