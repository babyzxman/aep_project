/*#######################################################################
# Script Name           : Transform_OLAP_RPT_RPT_DAIL_SUB_LEASING_001.sql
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

TRUNCATE TABLE ${DB_TRG}.SUB_LEASING_BEJ;

insert into ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT
        com.CORP_GRP_CD  as CORP_GRP_CD          ,
        com.ORG_NM       as GROUP_NM             ,
        mast.GRP_OF_COMP as GRP_OF_COMP          ,
        mast.MAST_GRP_CD                         ,
        mast.MAST_GRP_NM                         ,
        com.CORP_SGMT_NM                                      as CORP_SGMT_NM         ,
        com.SLTM_NM                                           as SLTM_NM              ,
        com.SLMN_CD                                           as SLMN_CD              ,
        com.SLMN_NM                                           as SLMN_NM              ,
        prof.ACCT_ID                                          as ACCT_ID              ,
        ${DB_BASE}.SECUREACCESS('UNICODE',prof.SB_CUST_NM)        as SB_CUST_NM           ,
        ${DB_BASE}.SECUREACCESS('Alphanumeric',prof.idfcn_num)    as BRN                  ,
        ${DB_BASE}.SECUREACCESS('Alphanumeric',prof.SUBR_NUMB)    as SUBR_NUMB            ,
        sbw.SWTCH_ON_DT                                       as SWTCH_ON_DT          ,
        prof.SBSCRPN_STAT_TYPE_NM                             as SBSCRPN_STAT_TYPE_NM ,
        bp.PROD_NM                                            as PROD_NM              ,
        pack.PACK_CD                                          as PACK_CD              ,
        pack.PACK_NM                                          as PACK_NM              ,
        sbs.CURR_PKG_START_DT                                 as CURR_PKG_START_DT    ,
        sbs.CURR_PKG_END_DT                                   as CURR_PKG_END_DT      ,
        prof.LEASING_CD                                       as LEASING_CD           ,
        prof.LEASING_DESC                                     as LEASING_DESC         ,
        prof.LEASING_START_DT                                 as LEASING_START_DT     ,
        prof.LEASING_EXPR_DT                                  as LEASING_EXPR_DT      ,
        hnd.EQUIP_BRAND_NM                                    as EQUIP_BRAND_NM       ,
        hnd.HNDST_MODEL_NM                                    as HNDST_MODEL_NM       ,
        ${DB_BASE}.SECUREACCESS('Alphanumeric',prof.PCN_HNDST_ID) as PCN_HNDST_ID         ,
        pcn.LEAS_CODE                                         as LEAS_CODE            ,
        pcn.LEAS_STRT_DATE                                    as START_DATE           ,
        pcn.LEAS_EXPR_DATE                                    as EXPIRE_DATE          ,
        pcn.LEAS_ACEX_DATE                                    as ActualExpiryDate     ,
        pcn.CARD_NUMB                                         as CARD_NUMB            ,
        pcn.CUST_NUMB                                         as CUST_NUMB            ,
        ${DB_BASE}.SECUREACCESS('UNICODE',pcn.FRST_NAME)          as FRST_NAME            ,
        ${DB_BASE}.SECUREACCESS('UNICODE',pcn.LAST_NAME)          as LAST_NAME            ,
        pcn.SUBR_STTS                                         as SUBR_STTS            ,
        ${DB_BASE}.SECUREACCESS('Alphanumeric',pcn.HRDW_NUMB)     as HRDW_NUMB            ,
        ${DB_BASE}.SECUREACCESS('Alphanumeric',prof.IMSI_NUM)     as IMSI                 ,
        CURRENT_DATE                                                                  ,
        'AEPDEV'                                                                      ,
        CURRENT_TIMESTAMP
FROM
        ${DB_AGG}.MAST_CORP_GRP com
INNER JOIN
        ${DB_AGG}.CORP_CUST_PROF prof
ON
        (
                prof.CORP_GRP_CD = com.CORP_GRP_CD)
LEFT OUTER JOIN
        ${DB_AGG}.ODS_DEF_MAST_GRP_NM mast
ON
        (
                com.CORP_GRP_CD = mast.CORP_GRP_CD)
LEFT OUTER JOIN
        ${DB_AGG}.MAPP_BILL_PROD bp
ON
        bp.PROD_ID = prof.PROD_ID
LEFT OUTER JOIN
        ${DB_AGG}.MAPP_PACK pack
ON
        (
                prof.OFFER_ID = pack.OFFER_ID)
LEFT OUTER JOIN
        ${DB_AGG}.CORP_CUST_PROF_SB_HNDST hnd
ON
        (
                prof.SBSCRPN_ID = hnd.SBSCRPN_ID)
LEFT OUTER JOIN
        ${DB_AGG}.CORP_CUST_PROF_SB_SW_ON sbw
ON
        (
                sbw.SBSCRPN_ID = prof.SBSCRPN_ID)
INNER JOIN
        ${DB_AGG}.CURR_SNP_SBSCRPN_CORP sbs
ON
        (
                sbs.SBSCRPN_ID = prof.SBSCRPN_ID)
LEFT OUTER JOIN
        ${DB_AGG}.ODS_CCB_CS_SUBR_PCN pcn
ON
        prof.SUBR_NUMB = pcn.SUBR_NUMB
AND     SUBR_STTS in ('A',
                     'S')
AND     LEAS_ACEX_DATE IS Not NULL
WHERE
        prof.SBSCRPN_STAT_TYPE_NM IN ( 'Suspend',
                                     'Active' );