/*#######################################################################
#  Script        :  Transform_OLAP_PMT_PMT_DAIL_PMT_CHNL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PMT_DAIL_PMT_CHNL 
#  Team          :  BI
#  Developer     :  Gun Thep-injai
#  SA            :  Gun Thep-injai
#  Description   :  Summary Payment By Channel
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.DAIL_PMT_CHNL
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Gun.T     		  2020-09-08         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/



INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     PAID_DATE          
    ,PMT_CHNL_GRP_CD    
    ,PMT_CHNL_GRP_NM    
    ,PMT_CHNL_CD        
    ,PMT_CHNL_NM        
    ,PMT_METH_CHNL_CD   
    ,PMT_METH_CHNL_NM   
    ,PMT_METH_TYPE_CD   
    ,PMT_METH_TYPE_NM   
    ,PMT_TRSN_TYPE_CD   
    ,PMT_TRSN_TYPE_DESC 
    ,PMT_BANK_NM        
    ,PMT_LOC_NM         
    ,COMP_CD            
    ,COMP_SHRT_NM       
    ,UNIQ_SUB           
    ,NTRNS              
    ,PAID_AMNT  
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
SELECT 
    PMT.PAID_DATE AS PAID_DATE          
    ,NULL AS PMT_CHNL_GRP_CD    
    ,NULL AS PMT_CHNL_GRP_NM    
    ,PMT.CHNL_NM AS PMT_CHNL_CD        
    ,PMT.CHNL_DESC AS PMT_CHNL_NM        
    ,NULL AS PMT_METH_CHNL_CD   
    ,NULL AS PMT_METH_CHNL_NM   
    ,PMT.PMT_METH_TYPE_NM AS PMT_METH_TYPE_CD
    ,PMT.PMT_METH_TYPE_DESC AS PMT_METH_TYPE_NM
    ,PMT.PMT_TRSN_TYPE_CD AS PMT_TRSN_TYPE_CD
    ,PMT.PMT_TRSN_TYPE_DESC AS PMT_TRSN_TYPE_DESC
    ,CASE 
		WHEN IFNULL(PMT.PMT_BANK_CD,'000') NOT IN ('001','002','004','005','006','007','071','008','009','010','011','014','015','017','018','020','022','023','024','025','026','027','028','029','030','031','032','033','034','035','039','040','041','045','047','052','053','065','066','067','069','070','071','073','098') 
		THEN 'Other' ELSE PMT.PMT_BANK_NM 
	END AS PMT_BANK_NM         
    ,PMT.PMT_LOC_NM AS PMT_LOC_NM         
    ,PMT.COMP_CD AS COMP_CD            
    ,PMT.COMP_SHRT_NM AS COMP_SHRT_NM       
    ,COUNT(DISTINCT IFNULL(P.RCPT_SBSCRPN_ID, P.PAYER_SBSCRPN_ID)) AS UNIQ_SUB        
    ,Count(DISTINCT TRIM(PMT.COMP_CD)||TRIM(PMT.HOST_PMT_NUM)) AS NTRNS              
    ,Sum(PMT.PAID_AMNT) AS PAID_AMNT          
	,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT  
	,'9999-12-31 23:59:59' AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,0 AS CTL_ID    
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID       
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE 
FROM ${DB_AGG}.DAIL_PMT AS PMT  
LEFT JOIN ${DB_COMMON}.PMT_T_PAYMENT_POSPAID_DAILY AS P
	ON PMT.PMT_ID = P.PMT_ID
WHERE CAST(PMT.PAID_DATE AS DATE) = '${DATE_DATE}'::DATE 
AND PMT.PMT_METH_TYPE_CD is not null 
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15 ;
