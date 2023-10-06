/*#######################################################################
# Script Name           : Transform_OLAP_RPT_RPT_DAIL_ICT_PACK_001.sql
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

TRUNCATE TABLE ${DB_TRG}.ICT_PACK_BEJ;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT P.CORP_GRP_CD AS CORP_GROUP_CODE,
 M.CORP_GRP_NM AS CORP_GROUP_NAME,
 M.MAST_GRP_CD AS MASTER_GROUP_CODE,
 M.CORP_GRP_NM AS MASTER_GROUP_NAME,
 M.GRP_OF_COMP ,
 ${DB_BASE}.SECUREACCESS('Alphanumeric', p.IDFCN_NUM) AS BRN_Number,
 ${DB_BASE}.SECUREACCESS('Unicode', p.SB_CUST_NM ) as Account_First_Name,
 ${DB_BASE}.SECUREACCESS('Alphanumeric', p.IMEI_NUM) as IMEI_NUM,
 ${DB_BASE}.SECUREACCESS('Alphanumeric', p.IMSI_NUM)  as IMSI_NUM,
 p.ACCT_ID AS Billing_Account_Number, 
 ${DB_BASE}.SECUREACCESS('Alphanumeric', p.SUBR_NUMB) AS Subscriber_Number,
 P.SBSCRPN_STAT_TYPE_NM  AS SUBSCRIBER_STATUS,
 DIM_COMPANY.SLTM_NM AS SALES_TEAM_NAME,
 DIM_COMPANY.SLMN_CD AS SALES_MAN_CODE,
 DIM_COMPANY.SLMN_NM AS SALES_MAN_NAME,
 PROD.PROD_GRP_LV_2 AS PRODUCT,
 MAIN.CURR_PKG_CD AS PACKAGE_CODE_CURRENT,
 MAIN.CURR_PKGP_CD AS PACKAGE_GROUP_CURRENT,
 MAIN.CURR_PKG_NM AS PACKAGE_NAME_CURRENT,
 MAIN.CURR_PKG_START_DT AS PACKAGE_START_CURRENT,
 MAIN.CURR_PKG_END_DT AS PACKAGE_END_CURRENT,
 CAST(ADDPACK.PKG_CD AS VARCHAR(15)) AS ADDPACK_CODE,
 CAST(ADDPACK.PKG_NM AS VARCHAR(100)) AS ADDPACK_NAME,
 ADDPACK.PKG_START_DT AS ADDPACK_START,
 ADDPACK.PKG_END_DT AS ADDPACK_END,
 CURRENT_DATE,
 'AEPDEV',
 CURRENT_TIMESTAMP 
 FROM ${DB_AGG}.CURR_SBSCRPN_POP MAIN
 INNER JOIN ${DB_AGG}.CORP_CUST_PROF P 
 ON P.SBSCRPN_ID = MAIN.SBSCRPN_ID 
 LEFT JOIN ${DB_AGG}.MAST_CORP_GRP AS DIM_COMPANY 
 ON  DIM_COMPANY.CORP_GRP_CD = P.CORP_GRP_CD 
 LEFT JOIN ${DB_AGG}.MAPP_PACK MP  
 ON MAIN.CURR_PKG_CD  = MP.PACK_CD 
 LEFT JOIN ${DB_AGG}.ODS_DEF_MAST_GRP_NM  M 
 ON P.CORP_GRP_CD  = M.CORP_GRP_CD 
 LEFT JOIN ${DB_AGG}.ODS_DEF_MAST_SRVC_TYPE PROD 
 ON MAIN.CURR_PKG_CD = PROD.PACK_CD   
 LEFT JOIN ${DB_AGG}.DIM_PKG_SPLMNTRY ADDPACK 
 ON ADDPACK.SBSCRPN_ID = P.SBSCRPN_ID  
 LEFT JOIN ${DB_AGG}.MAPP_PACK SP  
 ON ADDPACK.PKG_CD  = SP.PACK_CD 
 WHERE ADDPACK.EXPR_FLAG = 'N' 
 and ( main.CURR_PKG_CD in ( '12067751', '12067761', '12067821', '12079641', '12079651', '12092481', '12094121', '12094451', '12094491', '12099381', '12099391', 
                 '12099401', '12100261', '12101981', '12102841', '12102951', '12103241', '12103671', '12104211', '12106311', '12106321', '12106831', '12106841') 
    or addpack.pkg_cd  in  (  '31002842', '31002843', '31002855', '31002878', '31002943', '31002952', '31002953', '31002954', '31002955', '31002956', '31002957', 
	             '31003013', '31003014', '31003022', '31003023', '31003044', '31003064', '31003131', '31003239', '31003475', '31003514', '31003515', '31003620', 
				 '31003621', '31003679', '31003680', '31003681', '31003682', '31003712', '31003714', '31003715', '31003716', '31003717', '31003786', '31003787', 
				 '31003788', '31003789') );
