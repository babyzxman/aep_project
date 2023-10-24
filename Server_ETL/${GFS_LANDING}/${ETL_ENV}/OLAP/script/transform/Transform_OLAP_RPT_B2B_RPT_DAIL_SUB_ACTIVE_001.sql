/*#######################################################################
# Script Name           : Transform_OLAP_RPT_RPT_DAIL_SUB_ACTIVE_001.sql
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

TRUNCATE TABLE ${DB_TRG}.SUB_ACTIVE_BEJ;

insert into ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT DISTINCT
        CAST(MCGP.CORP_GRP_CD AS INTEGER)                     ,
        MCGP.ORG_NM                                           ,
        MGPM.MAST_GRP_CD                                ,
        MGPM.MAST_GRP_NM                                ,
        MGPM.GRP_OF_COMP                                ,
        MCGP.CORP_SGMT_NM                                     ,
        MCGP.SLTM_NM                                          ,
        MCGP.SLMN_CD                                          ,
        MCGP.SLMN_NM                                          ,
        CCPF.ACCT_ID                                         ,
        ${DB_BASE}.SECUREACCESS('UNICODE',CCPF.SB_CUST_NM)            AS SB_CUST_NM,
        ${DB_BASE}.SECUREACCESS('Alphanumeric',CCPF.SUBR_NUMB) as SUBR_NUMB ,
        ${DB_BASE}.SECUREACCESS('Alphanumeric',CCPF.IDFCN_NUM) as BRN       ,
        CCPFSWON.SWTCH_ON_DT                                       ,
        CCPF.SBSCRPN_STAT_TYPE_NM                                       ,
        ${DB_BASE}.SECUREACCESS('Alphanumeric',CCPF.IMSI_NUM) as IMSI_NUM   ,
        MBPRD.PROD_NM                                                    ,
        MPPK.PACK_CD                                                         ,
        MPPK.PACK_NM                                                         ,
        CSNPSCP.CURR_PKG_START_DT                                   ,
        CSNPSCP.CURR_PKG_END_DT                                     ,
        CCPF.LEASING_CD                                                 ,
        CCPF.LEASING_DESC                                               ,
        CCPF.LEASING_START_DT                                           ,
        CCPF.LEASING_EXPR_DT                                            ,
        CCPFHT.EQUIP_BRAND_NM                                    ,
        CCPFHT.HNDST_MODEL_NM                                    ,
        CCPF.PCN_HNDST_ID                                               ,
        CSSBRP.LEAS_CODE                                             ,
        CSSBRP.LEAS_STRT_DATE AS START_DATE                          ,
        CSSBRP.LEAS_EXPR_DATE AS EXPIRE_DATE                         ,
        CSSBRP.LEAS_ACEX_DATE as ActualExpiryDate                    ,
        CSSBRP.CARD_NUMB                                             ,
        CURRENT_DATE                                                                     ,
        'AEPDEV'                                                                         ,
        CURRENT_TIMESTAMP
FROM
        ${DB_AGG}.MAST_CORP_GRP AS MCGP
INNER JOIN
        ${DB_AGG}.CORP_CUST_PROF AS CCPF
ON
        (
                CCPF.CORP_GRP_CD=MCGP.CORP_GRP_CD)
LEFT OUTER JOIN
        ${DB_AGG}.ODS_DEF_MAST_GRP_NM AS MGPM
ON
        (
                MCGP.CORP_GRP_CD=MGPM.CORP_GRP_CD)
LEFT OUTER JOIN
        ${DB_AGG}.MAPP_BILL_PROD AS MBPRD
ON
        ( TRIM(MBPRD.PROD_SRC_CD) IN ('01', '02' , '03' , '04')
        AND MBPRD.PROD_ID=CCPF.PROD_ID)
LEFT OUTER JOIN
        ${DB_AGG}.MAPP_PACK AS MPPK
ON
        (
                CCPF.OFFER_ID=MPPK.OFFER_ID)
LEFT OUTER JOIN
        ${DB_AGG}.CORP_CUST_PROF_SB_HNDST AS CCPFHT
ON
        (
                CCPF.SBSCRPN_ID=CCPFHT.SBSCRPN_ID)
LEFT OUTER JOIN
        ${DB_AGG}.CORP_CUST_PROF_SB_SW_ON AS CCPFSWON
ON
        (
                CCPFSWON.SBSCRPN_ID=CCPF.SBSCRPN_ID)
INNER JOIN
        ${DB_AGG}.CURR_SNP_SBSCRPN_CORP AS CSNPSCP
ON
        (
                CSNPSCP.SBSCRPN_ID=CCPF.SBSCRPN_ID)
LEFT OUTER JOIN
        ${DB_AGG}.ODS_CCB_CS_SUBR_PCN AS CSSBRP
ON
        CCPF.SUBR_NUMB= CSSBRP.SUBR_NUMB
AND     SUBR_STTS in ('A',
                     'S')
AND     LEAS_ACEX_DATE IS Not NULL
WHERE
        ( CCPF.SBSCRPN_STAT_TYPE_NM IN ( 'Suspend', 'Active' ) );