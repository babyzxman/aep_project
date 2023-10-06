/*#######################################################################
# Script Name           : Transform_OLAP_RPT_RPT_DAIL_CREDIT_LIMIT_001.sql
# Project               : Qlik Report (T4)
# Area                  : RPT 
# Process Name          : RPT_SLEEP_MODE
# Team                  : BI
# Description           : 
# --------------------------------------------------------------------
# Source table          :  ${DB_AGG}.MAST_CORP_GRP
#                          ${DB_AGG}.MAST_CORP_GRP_CONTACT
#                          ${DB_AGG}.ODS_DEF_MAST_GRP_NM
#                          ${DB_AGG}.ODS_DEF_MAST_SRVC_TYPE
#                          ${DB_AGG}.CORP_CUST_PROF
#                          ${DB_AGG}.CURR_SBSCRPN_POP
# ---------------------------------------------------------------------
# Target Table          :  ${DB_TRG}.CNTCT_MSTR
# ---------------------------------------------------------------------
# Substitute Values And Database Variables
#          VERTICA       =  ${DB_RUNNING}
#          BUSINESSDATE  =  ${DATE_DATE}
#          CYCLE_NO      =  ${CYCLE_NO}
#          MONTH_ID      =  ${MONTH_ID}
#          PREV_MONTH_ID =  ${PREV_MONTH_ID}
#          DTPVTT        =  ${DB_STAGE}
#          DTPVTO        =  ${DB_ODS}
#          DTPVTA        =  ${DB_AGG}
#          DTPVTR        =  ${DB_TRG}
#          DTPVTR        =  ${DB_RPT}
#          DTPVTC        =  ${DB_COMMON}
#          DTPVTB        =  ${DB_BASE}
#          DTPVTA_OPR    =  ${DB_OPR}
#          DTPVTA_MN     =  ${DB_MN}
# ---------------------------------------------------------------------
# Change History:
# Version   Changed By              Date               Descriptions
# ---------------------------------------------------------------------
# 1.0       Naruebej H.           2023-10-05        Initial Version
# ---------------------------------------------------------------------
########################################################################*/

TRUNCATE TABLE ${DB_TRG}.CREDIT_LIMIT_BEJ;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT 
    COM.CORP_GRP_CDASCORPORATEGROUPCODE,
    COM.ORG_NMAS CORPORATEGROUPNAME,
    MG.MAST_GRP_CD,
    MG.MAST_GRP_NM,
    MG.GRP_OF_COMP,
    PROF.ACCT_IDAS ACCOUNT_NUMBER,
    COM.CORP_SGMT_SRC_CDAS SEGMENTCODE,
    COM.CORP_SGMT_NMAS SEGMENTNAME,
    ${DB_BASE}.SECUREACCESS('Unicode',prof.SB_CUST_NM) as CustomerName,
    id.PARTY_IDFCN_SRC_VALas IdentificationType,
    ${DB_BASE}.SECUREACCESS('Alphanumeric',prof.IDFCN_NUM) as BRN,
    prof.SBSCRPN_CLASS_NMas SBSCRPN_CLASS_NM,
    ${DB_BASE}.SECUREACCESS('Alphanumeric',prof.SUBR_NUMB) as SubscriberNumber,
    PROF.COMP_CDAS COMPANYCODE,
    PROF.SBSCRPN_STAT_TYPE_NMAS SUBSCRIBERSTATUSNAME,
    BP.PROD_NMASBILLPRODUCTNAME,
    PROF.ACCT_ARRRS_PLAN_CDAS ARREARPLANCODE,
    PROF.ACCT_ARRRS_PLAN_NMAS ARREARPLANNAME,
    PROF.ACCT_CR_LMT_AMTAS CREDITLIMITAMOUNT,
    COM.CCS_AGENT_CDAS CCS_AGENTCODE,
    COM.CCS_AGENT_NMAS CCS_AGENTNAME,
    COM.SLTM_CDAS SALESTEAMCODE,
    COM.SLTM_NMAS SALESTEAMNAME,
    COM.SLMN_CDAS SALESMANCODE,
    COM.SLMN_NMAS SALESMANNAME,
    CUR_PROF.CURR_PKG_CD AS CUR_PACK_CODE,
    CUR_PROF.CURR_PKG_NM AS CUR_PACK_NAME,
    CUR_PROF.CURR_PKG_START_DT AS CURR_PKG_START_DT,
    CUR_PROF.CURR_PKG_END_DT AS CURR_PKG_END_DT,
    CUR_PROF.SWON_DT AS SWON_DT,
    case when mg.grp_type like '%EDC%' then 'Y' else 'N' end as EDC,
    case when mg.grp_type like '%ALC%' then 'Y' else 'N' end as ALC,
    CURRENT_DATE AS LOAD_DATE,
    'AEPDEV',
    CURRENT_TIMESTAMP AS LOAD_TIME
FROM ${DB_AGG}.MAST_CORP_GRP  COM
INNER JOIN ${DB_AGG}.CORP_CUST_PROF PROF 
    ON PROF.CORP_GRP_CD=COM.CORP_GRP_CD
INNER JOIN ${DB_AGG}.CURR_SBSCRPN_POP CUR_PROF 
   ON CUR_PROF.SBSCRPN_ID = PROF.SBSCRPN_ID
LEFT OUTER JOIN ${DB_AGG}.MAPP_BILL_PROD BP 
   ON  BP.PROD_ID=PROF.PROD_ID
LEFT OUTER JOIN ${DB_AGG}.PARTY_IDFCN_TYPE ID 
   ON ID.PARTY_IDFCN_TYPE_CD=PROF.IDFCN_TYPE_CD
LEFT OUTER JOIN ${DB_AGG}.ODS_DEF_MAST_GRP_NM MG 
    ON MG.CORP_GRP_CD=PROF.CORP_GRP_CD   
WHERE PROF.SBSCRPN_STAT_TYPE_NM  IN  ( 'Active','Suspend')
;
