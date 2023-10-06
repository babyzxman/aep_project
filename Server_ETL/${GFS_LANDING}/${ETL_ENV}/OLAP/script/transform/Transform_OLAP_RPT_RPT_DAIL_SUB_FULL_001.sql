/*#######################################################################
# Script Name           : Transform_OLAP_RPT_RPT_DAIL_SUB_FULL_001.sql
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

TRUNCATE TABLE ${DB_TRG}.SUB_FULL_BEJ;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT
        DEMO.ORG_GRP_CD                                             ,
        DEMO.ORG_NM                                                 ,
        MG.MAST_GRP_CD                                              ,
        MG.MAST_GRP_NM                                              ,
        MG.GRP_OF_COMP                                              ,
        prof.ACCT_ID                                                ,
        ${DB_BASE}.SECUREACCESS('UNICODE',prof.SB_CUST_NM)     AS SB_CUST_NM,
        ${DB_BASE}.SECUREACCESS('Alphanumeric',prof.IDFCN_NUM) AS IDFCN_NUM ,
        SNP_SBS.BLPD_CD                                                 ,
        SNP_SBS.BRAND                                                   ,
        DEMO.BUS_CAT_NM                                                 ,
        prof.COMP_CD                                                    ,
        DEMO.CORP_SGMT                                                  ,
        SNP_SBS.CURR_PKG_CD                                             ,
        SNP_SBS.CURR_PKG_NM                                             ,
        SNP_SBS.CURR_PKG_START_DT                                       ,
        SNP_SBS.CURR_PKG_END_DT                                         ,
        SNP_SBS.DLR_CD                                                  ,
        SNP_SBS.DLR_NM                                                  ,
        SNP_SBS.DTAC_RWRD_SEGMENT                                       ,
        ${DB_BASE}.SECUREACCESS('Alphanumeric',SNP_SBS.IMSI_NUM) AS IMSI_NUM,
        SNP_SBS.MODEL                                                   ,
        ${DB_BASE}.SECUREACCESS('Alphanumeric',SNP_SBS.MSISDN)AS MSISDN     ,
        SNP_SBS.NEXT_PKG_CD                                             ,
        SNP_SBS.NEXT_PKG_NM                                             ,
        SNP_SBS.NEXT_PKG_START_DT                                       ,
        SNP_SBS.NEXT_PKG_END_DT                                         ,
        SNP_SBS.PREV_PKG_CD                                             ,
        SNP_SBS.PREV_PKG_NM                                             ,
        SNP_SBS.PREV_PKG_START_DT                                       ,
        SNP_SBS.PREV_PKG_END_DT                                         ,
        SNP_SBS.SBSCRPN_LAST_SSPND_CD                                   ,
        SNP_SBS.SBSCRPN_LAST_SSPND_NM                                   ,
        prof.SBSCRPN_STAT_TYPE_NM                                       ,
        SNP_SBS.SCNDR_SIM_CNT                                           ,
        SNP_SBS.SCNDR_SIM_IND                                           ,
        SNP_SBS.SIM_CARD_STYL_NM                                        ,
        SNP_SBS.SIM_SRL_NUM                                             ,
        DEMO.SLMN_CD                                                    ,
        DEMO.SLMN_NM                                                    ,
        DEMO.SLTM_NM                                                    ,
        SNP_SBS.SPCL_TYPE_CD                                            ,
        SNP_SBS.SPCL_TYPE_NM                                            ,
        SNP_SBS.SWOF_RSN_ANLS_NM                                        ,
        SNP_SBS.SWOF_RSN_CD                                             ,
        SNP_SBS.SWOF_RSN_NM                                             ,
        SNP_SBS.SWOF_RSN_TYPE_NM                                        ,
        SNP_SBS.SWOF_DT                                                 ,
        SNP_SBS.SWON_ANLS_NM                                            ,
        SNP_SBS.SWON_RSN_CD                                             ,
        SNP_SBS.SWON_RSN_NM                                             ,
        SNP_SBS.SWON_RSN_TYPE_NM                                        ,
        SNP_SBS.SWON_DT                                                 ,
        ${DB_BASE}.SECUREACCESS('Alphanumeric',prof.IMEI_NUM) AS IMEI_NUM   ,
        SNP_SBS.SIM_CARD_STYL_CD                                        ,
        CASE
        WHEN
                ${DB_AGG}.DIM_SUBR_PROFL.SIM_CARD_STYLE_NM LIKE 'U%'
        THEN
                '4G SIM'
        ELSE
                '3G SIM'
        END AS SIM_NTWK_FLG
FROM
        ${DB_AGG}.CORP_CUST_PROF prof
INNER JOIN
        ${DB_AGG}.CURR_SBSCRPN_POP SNP_SBS
on
        prof.sbscrpn_id = SNP_SBS.sbscrpn_id
LEFT JOIN
        ${DB_AGG}.DIM_ORG_DEMO demo
ON
        prof.corp_grp_cd= demo.ORG_GRP_CD
LEFT JOIN
        ${DB_AGG}.DIM_SUBR_PROFL
on
        DIM_SUBR_PROFL .curr_sbscrpn_id = prof.sbscrpn_id
LEFT JOIN
        ${DB_AGG}.ODS_DEF_MAST_GRP_NM mg
on
        mg.corp_grp_cd=prof.corp_grp_cd
LEFT JOIN
        ${DB_AGG}.MAST_CORP_GRP mast
on
        mast.corp_grp_cd=prof.corp_grp_cd;