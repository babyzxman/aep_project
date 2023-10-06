/*#######################################################################
# Script Name           : Transform_OLAP_RPT_RPT_DAIL_SUB_BY_PACKAGE_001.sql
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

TRUNCATE TABLE ${DB_TRG}.SUB_BY_PACKAGE_BEJ;

insert into ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT 
${DB_BASE}.SECUREACCESS('Alphanumeric',prof.SUBR_NUMB) as SUBR_NUMB,
${DB_BASE}.SECUREACCESS('Alphanumeric',prof.idfcn_num) as BRN,
pop.pkg_cd,
pop.pkg_nm,
pop.pkg_start_dt,
pop.pkg_end_dt,
m.MAST_GRP_CD,
m.MAST_GRP_NM,
prof.CORP_GRP_CD,
prof.acct_id,
ma.sltm_nm,
ma.slmn_nm,
ma.slmn_cd,
ma.org_nm,
m.GRP_OF_COMP,
${DB_BASE}.SECUREACCESS('UNICODE',prof.SB_CUST_NM) AS SB_CUST_NM,
current_date,
'AEPDEV',
current_timestamp
from ${DB_AGG}.DIM_PKG_SPLMNTRY     pop
inner join ${DB_AGG}.CORP_CUST_PROF prof on prof.sbscrpn_id = pop.sbscrpn_id
   left join ${DB_AGG}.ODS_DEF_MAST_GRP_NM m on m.corp_grp_cd = prof.corp_grp_cd
   left join ${DB_AGG}.MAST_CORP_GRP ma on ma.corp_grp_cd = prof.corp_grp_cd
where pop.EXPR_FLAG = 'N'  and prof.SBSCRPN_STAT_TYPE_CD in ('A','S');
