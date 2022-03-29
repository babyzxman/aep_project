/*#######################################################################
#  Script        :  Transform_OLAP_PRM_DAIL_PRP_SUM_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PRM_DAIL_PRP_SUM
#  Team          :  BI
#  Developer     :  Gun Thep-injai
#  SA            :  Gun Thep-injai
#  Description   :  Pretpaid Revenue Summary
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.DAIL_PRP_SUM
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
#  1.0       Gun.T            2020-08-09         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	USG_DT
	,PAID_DT
	,PROD_ID
	,CO_TYPE_CD
	,SBSCRPN_CLASS_CD
	,ORG_PARTY_ID
	,USG_SRVC_PROD_ID
	,SRVC_PROD_ID
	,EFFC_DT
	,EXPR_DT
	,SRVC_RATE
	,SHRE_RATE
	,SRVC_ALLW_PRTL_INDC
	,DEBT_MIG_CD
	,NDURN
	,NCALL
	,NCALL_CHRG
	,NCALL_REFUND
	,NTWK_ACTY_ACTL_AMT
	,NTWK_ACTY_CHRG_AMT
	,NTWK_ACTY_ALLC_AMT
	,NTWK_ACTY_SHRE_AMT
	,REC_START_DT
	,REC_END_DT
	,REC_DELETED_FLAG
	,CTL_ID
	,INS_PROC_NAME
	,INS_TXF_BATCHID
	,UPD_PROC_NAME
	,UPD_TXF_BATCHID
	,BUSINESS_DATE 
	,EXECUTION_ID
	,PROCESS_NAME
    	,DW_LAST_UPDATE_TIME
)
SELECT
    A.USG_DTTM::DATE     AS USG_DTTM
    ,DATE '${DATE_DATE}' AS PAID_DT
    ,'02' AS PROD_ID
    ,A.COMP_CD::INT AS CO_TYPE_CD
    ,A.SUBR_CLASSF_CD
    ,A.PRTNR_CD
    ,A.USG_SRVC_TYPE_CD
    ,A.SRVC_PROD_CD
    ,A.SRVC_EFFC_DT
    ,A.SRVC_EXPR_DT
    ,ZEROIFNULL(B.CONTNT_PRICE) AS CONTNT_PRICE
    ,A.PRTNR_SHRE_RATE
    ,A.SRVC_ALLW_PARTIAL_INDC
    ,A.STLMNT_TYPE_CD::INT
    ,CAST(SUM(CAST(A.DUR_MEAS AS DECIMAL(18,4)) / 60.0000) AS DECIMAL(18,4)) AS NDURN
    ,SUM(A.NO_OF_TXN) AS NCALL
    ,SUM(CASE WHEN A.CHRG_TYPE_DESC = 'Deduct fees' THEN A.NO_OF_TXN ELSE 0.00 END) AS NCALL_CHRG
    ,SUM(CASE WHEN A.CHRG_TYPE_DESC <> 'Deduct fees' THEN A.NO_OF_TXN ELSE 0.00 END) AS NCALL_REFUND
    ,CAST(SUM((CAST(A.PROD_PRICE_AMT AS DECIMAL (18,4)) * 100.0000) / (100.0000 + COALESCE(B.TAX_PCT,7.0000))) AS DECIMAL(18,4)) AS NTWK_ACTY_ACTL_AMT
    ,CAST(SUM((CAST(A.ACTL_CHRG_AMT AS DECIMAL (18,4)) * 100.0000) / (100.0000 + COALESCE(B.TAX_PCT,7.0000))) AS DECIMAL(18,4)) AS NTWK_ACTY_CHRG_AMT
    ,SUM(
              CASE WHEN (COALESCE(A.SRVC_ALLW_PARTIAL_INDC,'N') = 'N' /* Not allow partial*/ )
                       OR (A.SRVC_ALLW_PARTIAL_INDC = 'Y' AND A.PAY_TYPE_DESC = 'Full' /* Full */ ) 
					THEN A.PRTNR_SHRE_AMT
                ELSE (CAST((CAST(A.PROD_PRICE_AMT AS DECIMAL (18,4)) * 100.0000) / (100.0000 + COALESCE(B.TAX_PCT,7.0000)) AS DECIMAL(18,4)) - ZEROIFNULL(B.DTAC_COST)) * A.NO_OF_TXN
              END 
             ) AS NTWK_ACTY_ALLC_AMT
    ,SUM(
             CASE
                  WHEN (COALESCE(A.SRVC_ALLW_PARTIAL_INDC,'N') = 'N' /* Not allow partial*/ )
                       OR (A.SRVC_ALLW_PARTIAL_INDC = 'Y' AND A.PAY_TYPE_DESC = 'Full' /* Full */ ) 
					THEN A.ACTL_PRTNR_SHRE_AMT
                  ELSE ((CAST((CAST(A.PROD_PRICE_AMT AS DECIMAL (18,4)) * 100.0000) / (100.0000 + COALESCE(B.TAX_PCT,7.0000)) AS DECIMAL(18,4)) - ZEROIFNULL(B.DTAC_COST)) * CAST(A.PRTNR_SHRE_RATE AS DECIMAL(18,4))) * A.NO_OF_TXN
             END 
	) AS NTWK_ACTY_SHRE_AMT
	,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT  
	,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,0 AS CTL_ID    
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID       
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE 
    	,'${EXECUTION_ID}'   	AS EXECUTION_ID
    	,'${PROCESS_NAME}'   	AS PROCESS_NAME
    	,CURRENT_TIMESTAMP(0)	AS DW_LAST_UPDATE_TIME
FROM  ${DB_COMMON}.PRM_A_REV_SHARE_DAILY AS A
LEFT JOIN ${DB_COMMON}.PRM_D_PRODUCT_SERVICE AS B
  ON  A.SRVC_PROD_CD = B.SRVC_PROD_CD
  AND A.SUBR_TYPE = B.SUBR_TYPE
WHERE A.SUBR_TYPE = 'Prepaid'
AND A.SRVC_TYPE_DESC <> 'Rental'
AND A.WROF_OFF_INDC = 'N'
AND A.RECORD_APPLY_FLG = 'Y'
AND A.BUSINESS_DATE = '${DATE_DATE}'::DATE
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,23,24;
