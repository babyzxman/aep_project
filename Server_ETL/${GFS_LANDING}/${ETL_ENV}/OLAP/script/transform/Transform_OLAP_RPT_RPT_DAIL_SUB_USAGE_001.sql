/*#######################################################################
# Script Name           : Transform_OLAP_RPT_RPT_DAIL_SUB_USAGE_001.sql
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

TRUNCATE TABLE ${DB_TRG}.SUB_USAGE_BEJ;

insert into ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT
        OUTPOP.MNTH_ID                    as MNTH_ID   ,
        CAST(CORP.CORP_GRP_CD AS INTEGER) as Group_Code,
        CORP.ORG_NM                       as GROUP_Name,
        MTGRPM.MAST_GRP_CD         ,
        MTGRPM.MAST_GRP_NM         ,
        MTGRPM.GRP_OF_COMP         ,
        OUTPOP.ACCT_ID                                                                                                                                  as ACCT_ID                      ,
        ${DB_BASE}.SECUREACCESS('UNICODE',prof.SB_CUST_NM)                                                                                                  as Customer_Name                ,
        ${DB_BASE}.SECUREACCESS('Alphanumeric',prof.IDFCN_NUM)                                                                                              as brn                          ,
        ${DB_BASE}.SECUREACCESS('Alphanumeric',prof.SUBR_NUMB)                                                                                              as MSISDN                       ,
        prof.SBSCRPN_STAT_TYPE_NM                                                                                                                       as Sub_Status                   ,
        SUM (CAST(ZEROIFNULL(OUTPOP.VC_ONET_DURN) + ZEROIFNULL(OUTPOP.VC_OFNET_DURN) + ZEROIFNULL(OUTPOP.VC_FREENUMB_DURN) AS DECIMAL (18,2)) / 60.00 ) as Voice_Mins                   ,
        CAST(SUM(OUTPOP.GPRS_BYTE_ACTL_NBYTE) AS DECIMAL(18,2))                                                                                         as Actual_GPRS_Byte             ,
        CAST(SUM(OUTPOP.GPRS3G_BYTE_ACTL_KBYTE) AS DECIMAL(18,2))                                                                                       as Actual_3G_Byte               ,
        CAST(SUM(OUTPOP.GPRS4G_BYTE_ACTL_KBYTE) AS DECIMAL(18,2))                                                                                       as Actual_4G_Byte               ,
        CURRENT_DATE                                                                                                                                                                    ,
        'AEPDEV'                                                                                                                                                                        ,
        CURRENT_TIMESTAMP
FROM
        ${DB_AGG}.MNTH_USG_OUT_POP_ALL outpop
RIGHT OUTER JOIN
        ${DB_AGG}.CORP_CUST_PROF prof
ON
        (
                PROF.SBSCRPN_ID=OUTPOP.SBSCRPN_ID)
INNER JOIN
        ${DB_AGG}.MAST_CORP_GRP corp
ON
        (
                PROF.CORP_GRP_CD=CORP.CORP_GRP_CD)
INNER JOIN
        ${DB_AGG}.ODS_DEF_MAST_GRP_NM AS MTGRPM
ON
        (
                PROF.CORP_GRP_CD=MTGRPM.CORP_GRP_CD)
WHERE
        MNTH_ID >= CAST(to_char(ADD_MONTHS(CURRENT_DATE,-12 )::date, 'YYYYMM' ) || '' AS INT)
GROUP BY
        1,2 ,
        3,4 ,
        5,6 ,
        7,8 ,
        9,10,
        11;