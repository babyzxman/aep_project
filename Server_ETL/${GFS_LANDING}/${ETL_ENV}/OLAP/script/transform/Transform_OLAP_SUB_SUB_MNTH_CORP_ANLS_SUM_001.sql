/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_MNTH_CORP_ANLS_SUM.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_MNTH_CORP_ANLS_SUM
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.MNTH_CORP_ANLS_SUM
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
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0	     Kanokwan R.        14-06-2022        Initial Version
########################################################################*/

/*---------------------------------------------------*/
--     DELETE & INSERT TARGET TABLE
/*---------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 MNTH_ID
,CORP_GRP_CD
,CORP_NM
,CORP_SGMT_CD
,CORP_SGMT_NM
,SLMN_CD
,SLMN_NM
,SLMN_CD_REG
,SLMN_NM_REG
,SLTM_NM
,SBSCRPN_STAT_CD
,CURR_PKGP_CD
,CURR_PKG_CD
,CURR_PKG_NM
,CURR_PKG_START_DT
,CURR_PKG_END_DT
,NEXT_PKG_CD
,NEXT_PKG_NM
,NEXT_PKG_START_DT
,NEXT_PKG_END_DT
,MAIN_PKG_EXPR_IN_3M
,MAIN_PKG_FEE
,ADDL_PKG_FEE
,OVERDUE30D_AMT
,CURR_INV_AMT
,PREV_INV_AMT
,INV_AMT_AVG3M
,CURR_MAIN_FEE_AMT
,CURR_ADDL_FEE_AMT
,CURR_USG_EXCESS_AMT
,CURR_DVC_BNDL_AMT
,CURR_DVC_LEAS_AMT
,MAIN_FEE_AMT_AVG3M
,ADDL_FEE_AMT_AVG3M
,USG_EXCESS_AMT_AVG3M
,DVC_BUNDLE_AMT_AVG3M
,DVC_LEAS_AMT_AVG3M
,VC_DOM_MOU_AVG3M
,DATA_DOM_MB_AVG3M
,SMS_DOM_CNT_AVG3M
,MMS_DOM_CNT_AVG3M
,NSUBR
,REC_START_DT    
,REC_END_DT      
,REC_DELETED_FLAG
,CTL_ID          
,INS_PROC_NAME   
,INS_TXF_BATCHID 
,UPD_PROC_NAME   
,UPD_TXF_BATCHID 
,BUSINESS_DATE
)
SELECT 	MNTH_ID	 AS MNTH_ID
       ,CORP_GRP_CD	 AS CORP_GRP_CD
       ,CORP_NM	 AS CORP_NM
       ,CORP_SGMT_CD AS CORP_SGMT_CD
       ,CORP_SGMT_NM AS CORP_SGMT_NM
       ,SLMN_CD	 AS SLMN_CD
       ,SLMN_NM	 AS SLMN_NM
       ,SLMN_CD_REG	 AS SLMN_CD_REG
       ,SLMN_NM_REG	 AS SLMN_NM_REG
       ,SLTM_NM	 AS SLTM_NM
       ,SBSCRPN_STAT_CD	 AS SBSCRPN_STAT_CD
       ,CURR_PKGP_CD	 AS CURR_PKGP_CD
       ,CURR_PKG_CD	 AS CURR_PKG_CD
       ,CURR_PKG_NM	 AS CURR_PKG_NM
       ,CURR_PKG_START_DT	 AS CURR_PKG_START_DT
       ,CURR_PKG_END_DT	 AS CURR_PKG_END_DT
       ,NEXT_PKG_CD	 AS NEXT_PKG_CD
       ,NEXT_PKG_NM	 AS NEXT_PKG_NM
       ,NEXT_PKG_START_DT	 AS NEXT_PKG_START_DT
       ,NEXT_PKG_END_DT	 AS NEXT_PKG_END_DT
       ,MAIN_PKG_EXPR_IN_3M	 AS MAIN_PKG_EXPR_IN_3M
       ,SUM(MAIN_PKG_FEE) AS MAIN_PKG_FEE
       ,SUM(ADDL_PKG_FEE) AS ADDL_PKG_FEE
       ,SUM(OVERDUE30D_AMT) AS OVERDUE30D_AMT
       ,SUM(CURR_INV_AMT) AS CURR_INV_AMT
       ,SUM(PREV_INV_AMT) AS PREV_INV_AMT
       ,SUM(INV_AMT_AVG3M) AS INV_AMT_AVG3M
       ,SUM(CURR_MAIN_FEE_AMT) AS CURR_MAIN_FEE_AMT
       ,SUM(CURR_ADDL_FEE_AMT) AS CURR_ADDL_FEE_AMT
       ,SUM(CURR_USG_EXCESS_AMT) AS CURR_USG_EXCESS_AMT
       ,SUM(CURR_DVC_BNDL_AMT) AS CURR_DVC_BNDL_AMT
       ,SUM(CURR_DVC_LEAS_AMT) AS CURR_DVC_LEAS_AMT
       ,SUM(MAIN_FEE_AMNT_AVG3M) AS MAIN_FEE_AMT_AVG3M
       ,SUM(ADDL_FEE_AMNT_AVG3M) AS ADDL_FEE_AMT_AVG3M
       ,SUM(USG_EXCESS_AMNT_AVG3M) AS USG_EXCESS_AMT_AVG3M
       ,SUM(DVC_BUNDLE_AMNT_AVG3M) AS DVC_BUNDLE_AMT_AVG3M
       ,SUM(DVC_LEAS_AMNT_AVG3M) AS DVC_LEAS_AMT_AVG3M
       ,SUM(VC_DOM_MOU_AVG3M) AS VC_DOM_MOU_AVG3M
       ,SUM(DATA_DOM_MB_AVG3M) AS DATA_DOM_MB_AVG3M
       ,SUM(SMS_DOM_CNT_AVG3M) AS SMS_DOM_CNT_AVG3M
       ,SUM(MMS_DOM_CNT_AVG3M) AS MMS_DOM_CNT_AVG3M
       ,COUNT(DISTINCT SBSCRPN_ID) AS NSUBR
	   ,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
       ,'9999-12-31 23:59:59' AS REC_END_DT
       ,0    AS REC_DELETED_FLAG
       ,0    AS CTL_ID
       ,NULL AS INS_PROC_NAME
       ,NULL AS INS_TXF_BATCHID
       ,NULL AS UPD_PROC_NAME
       ,NULL AS UPD_TXF_BATCHID
	   ,DATE'${DATE_DATE}' AS BUSINESS_DATE
       
FROM ${DB_AGG}.MNTH_CORP_ANLS
WHERE MNTH_ID = '${MONTH_ID}'
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21
;