/*#######################################################################
#  Script        :  Transform_OLAP_PRM_DAIL_VAS_PRP_SHRE_DTL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PRM_DAIL_VAS_PRP_SHRE_DTL
#  Team          :  BI
#  Developer     :  Gun Thep-injai
#  SA            :  Gun Thep-injai
#  Description   :  Daily Prepaid Vas Sharing Detail
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.DAIL_VAS_PRP_SHRE_DTL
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
#  1.0       Gun.T            2020-08-17         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	NTWK_ACTY_START_DT
	,SBSCRPN_ID
	,USG_SRVC_PROD_ID
	,SRVC_PROD_ID
	,ORG_PARTY_ID
	,ORG_NM
	,PRTL_FLAG
	,NCALL
	,NCALL_CHRG
	,NCALL_REFUND
	,CHRG_AMNT
	,ALLC_AMNT
	,SHRE_AMNT
	,SHRE_RATE
	,SRVC_RATE
	,ACTL_DUR_TM
	,COMP_CD
	,COMP_SHRT_NM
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
    CAST(A.USG_DTTM AS DATE) AS NTWK_ACTY_START_DT
    ,A.SBSCRPN_ID AS SBSCRPN_ID
    ,C.USG_SRVC_PROD_ID AS USG_SRVC_PROD_ID
    ,A.SRVC_PROD_CD AS SRVC_PROD_ID
    ,A.PRTNR_CD 
    ,D.PROVIDERNAME AS ORG_NM 
    ,CASE 
     	WHEN A.ACTL_CHRG_AMT >=0 AND A.DEBT_CLR_INDC NOT IN ('1','2') AND A.PAY_TYPE_INDC = '1' THEN 'N'
	    WHEN A.ACTL_CHRG_AMT < 0 AND ABS(A.ACTL_CHRG_AMT) = COALESCE(B.CONTNT_PRICE,0.0000) THEN 'N'
        ELSE 'Y' 
    END AS PRTL_FLAG
	,SUM(A.NO_OF_TXN) AS NCALL
    ,SUM(CASE WHEN A.CHRG_TYPE_DESC = 'Deduct fees'  THEN A.NO_OF_TXN ELSE 0.00 END) AS NCALL_CHRG
    ,SUM(CASE WHEN A.CHRG_TYPE_DESC <> 'Deduct fees' THEN A.NO_OF_TXN ELSE 0.00 END) AS NCALL_REFUND
    ,CAST(SUM(A.ACTL_CHRG_AMT) AS DECIMAL(18,4)) AS CHRG_AMNT
    ,CAST(SUM(A.PRTNR_SHRE_AMT) AS DECIMAL(18,4)) AS ALLC_AMNT
    ,CAST(SUM(A.ACTL_PRTNR_SHRE_AMT) AS DECIMAL(18,4)) AS SHRE_AMNT
	,A.PRTNR_SHRE_RATE AS SHRE_RATE 
	,ZEROIFNULL(B.CONTNT_PRICE) AS SRVC_RATE
    ,CAST(SUM(A.DUR_MEAS) AS DECIMAL(18,4))      AS ACTL_DUR_TM
	,A.COMP_CD AS COMP_CD
	,E.CO_TYPE_SHRT_NM AS COMP_SHRT_NM
	,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT  
	,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,0 AS CTL_ID    
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID       
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE  
FROM ${DB_COMMON}.PRM_A_REV_SHARE_DAILY AS A
LEFT JOIN ${DB_COMMON}.PRM_D_PRODUCT_SERVICE AS B
   	ON A.SRVC_PROD_CD = B.SRVC_PROD_CD
   	AND A.SUBR_TYPE = B.SUBR_TYPE
LEFT JOIN  DTPVTA.MAPP_USG_SRVC_PRM AS C
   ON (CASE WHEN A.SRVC_TYPE_DESC = 'Content' THEN B.SRVC_TYPE_ID 
		WHEN A.SRVC_TYPE_DESC = 'AudioText' THEN B.SRVC_PROD_CD ELSE '-1' END) = C.SRVC_TYPE_SRC_CD  
LEFT JOIN ${DB_ODS}.DIM_PRM_PARTNER_PROFILE AS D
   ON A.PRTNR_CD = TRIM(D.PROVIDERCODE)
   AND A.USG_DTTM BETWEEN D.EFFECTIVE_DTTM AND D.EXPIRED_DTTM
   AND D.FILE_DATE = DATE '${DATE_DATE}'
LEFT JOIN ${DB_AGG}.DIM_CO_TYPE AS E
   ON A.COMP_CD = E.CO_TYPE_CD
WHERE A.SUBR_TYPE = 'Prepaid'
  AND A.SRVC_TYPE_DESC <> 'Rental'
  AND A.WROF_OFF_INDC = 'N'
  AND A.BUSINESS_DATE = DATE '${DATE_DATE}' 
GROUP BY 1,2,3,4,5,6,7,14,15,17,18;


DELETE FROM ${DB_STAGE}.${RTG_TABLE_NAME} WHERE NCALL_CHRG - NCALL_REFUND = 0  AND CHRG_AMNT = 0 ;  
