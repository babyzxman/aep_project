/***********************************************************************
#######################################################################
# Script Name           : Transform_OLAP_SCD1_DWR_MNP_PORT_OUT_TRANSACTION_001.sql
# Project               : PELATRO
# Area                  : SCD1
# Process Name          : DWR_MNP_PORT_OUT_TRANSACTION
# Team                  : BI
# Developer             : Naruebej H.
# SA                    : Naruebej H.
# Description           :
# --------------------------------------------------------------------
# Source table          :  ${DB_ODS}.DWO_MNP_PORT_OUT_TRANSACTION
# ---------------------------------------------------------------------
# Target Table          :  ${DB_BASE}.DWR_MNP_PORT_OUT_TRANSACTION
# ---------------------------------------------------------------------
# Substitute Values And Database Variables
#          VERTICA       =  ${DB_RUNNING}
#          BUSINESSDATE  =  ${DATE_DATE}
#          DTDVTT        =  ${DB_STAGE}
#          DTDVTO        =  ${DB_ODS}
#          DTDVTA        =  ${DB_AGG}
#          DTDVTC        =  ${DB_TRG}
#          DTDVTB        =  ${DB_BASE}
# ---------------------------------------------------------------------
# Change History:
# Version   Changed By              Date               Descriptions
# ---------------------------------------------------------------------
# 1.0       Naruebej H.           2022-09-06         Initial Version
# --------------------------------------------------------------------
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DTDVTB.DWR_MNP_PORT_OUT_TRANSACTION
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DTDVTB.DWR_MNP_PORT_OUT_TRANSACTION
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
  REQUEST_ID
,MNP_ORDER_ID
,TOTAL_SUBR
,MSISDN
,SUBR_STTS
,RECP_OPTR_CODE
,RECP_AREA
,PORT_TYPE
,DONR_CUST_TYPE
,ASSET_TYPE
,DONR_TELP_TYPE
,PACK_GRUP_CODE
,PACK_GRUP_DESC
,GRUP_CODE
,REGS_ID_NUMB
,CUST_NAME
,CUST_NUMB
,CUST_VALUE
,FULL_VAL_STTS
,PIN_VAL_STTS
,RETN_STTS
,PORT_STTS
,FULL_VAL_RESN_CODE
,PIN_VAL_RESN_CODE
,CLH_RESN_CODE
,FULL_VAL_COMPL_DTTM
,PIN_VAL_COMPL_DTTM
,RETN_COMPL_DTTM
,FULL_VAL_EXPT_DTTM
,PIN_VAL_EXPT_DTTM
,RETN_EXPT_DTTM
,DONR_SEND_DTTM
,DONR_DEAD_LINE
,REQS_DTTM
,CLH_CONF_DTTM
,PORT_DTTM
,UPDT_DTTM
,MNUL_FLAG
,COMPT_MNUL_BY
,COMPT_MNUL_DTTM
,PIN_CODE
,SEGMENT
,ID_TYPE
,SBSCRPN_ID
,FILE_DATE
,FILE_NAME
,BUSINESS_DATE
)
SELECT 
     MNP.REQUEST_ID
    ,MNP.MNP_ORDER_ID
    ,MNP.TOTAL_SUBR
    ,MNP.MSISDN
    ,MNP.SUBR_STTS
    ,MNP.RECP_OPTR_CODE
    ,MNP.RECP_AREA
    ,MNP.PORT_TYPE
    ,MNP.DONR_CUST_TYPE
    ,MNP.ASSET_TYPE
    ,MNP.DONR_TELP_TYPE
    ,MNP.PACK_GRUP_CODE
    ,MNP.PACK_GRUP_DESC
    ,MNP.GRUP_CODE
    ,MNP.REGS_ID_NUMB
    ,MNP.CUST_NAME
    ,MNP.CUST_NUMB
    ,MNP.CUST_VALUE
    ,MNP.FULL_VAL_STTS
    ,MNP.PIN_VAL_STTS
    ,MNP.RETN_STTS
    ,MNP.PORT_STTS
    ,MNP.FULL_VAL_RESN_CODE
    ,MNP.PIN_VAL_RESN_CODE
    ,MNP.CLH_RESN_CODE
    ,TO_TIMESTAMP(MNP.FULL_VAL_COMPL_DTTM,'DD/MM/YYYY HH:MI:SS')
    ,TO_TIMESTAMP(MNP.PIN_VAL_COMPL_DTTM,'DD/MM/YYYY HH:MI:SS')
    ,TO_TIMESTAMP(MNP.RETN_COMPL_DTTM,'DD/MM/YYYY HH:MI:SS')
    ,TO_TIMESTAMP(MNP.FULL_VAL_EXPT_DTTM,'DD/MM/YYYY HH:MI:SS')
    ,TO_TIMESTAMP(MNP.PIN_VAL_EXPT_DTTM,'DD/MM/YYYY HH:MI:SS')
    ,TO_TIMESTAMP(MNP.RETN_EXPT_DTTM,'DD/MM/YYYY HH:MI:SS')
    ,TO_TIMESTAMP(MNP.DONR_SEND_DTTM,'DD/MM/YYYY HH:MI:SS')
    ,TO_TIMESTAMP(MNP.DONR_DEAD_LINE,'DD/MM/YYYY HH:MI:SS')
    ,TO_TIMESTAMP(MNP.REQS_DTTM,'DD/MM/YYYY HH:MI:SS')
    ,TO_TIMESTAMP(MNP.CLH_CONF_DTTM,'DD/MM/YYYY HH:MI:SS')
    ,TO_TIMESTAMP(MNP.PORT_DTTM,'DD/MM/YYYY HH:MI:SS')
    ,TO_TIMESTAMP(MNP.UPDT_DTTM,'DD/MM/YYYY HH:MI:SS')
    ,MNP.MNUL_FLAG
    ,MNP.COMPT_MNUL_BY
    ,TO_TIMESTAMP(MNP.COMPT_MNUL_DTTM,'DD/MM/YYYY HH:MI:SS')
    ,MNP.PIN_CODE
    ,MNP.SEGMENT
    ,MNP.ID_TYPE
    ,MNP.SBSCRPN_ID
    ,MNP.FILE_DATE
    ,MNP.FILE_NAME
    ,'${DATE_DATE}'::DATE      AS BUSINESS_DATE
FROM   ${DB_ODS}.DWO_MNP_PORT_OUT_TRANSACTION AS MNP
WHERE  MNP.FILE_DATE = '${DATE_DATE}'::DATE;


