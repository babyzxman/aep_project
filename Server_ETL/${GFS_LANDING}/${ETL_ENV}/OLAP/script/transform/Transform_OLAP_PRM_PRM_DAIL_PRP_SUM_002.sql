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

---------------------------------------------------------------------------------------------------
--                                  PROCESS RECONCILE DATA                                       --
---------------------------------------------------------------------------------------------------
--                             STEP RECONCILE DAIL_PRP_SHRE                                      --

INSERT INTO ${DB_AGG}.DAIL_RECONCILE_RVSH 
(
	DAY_ID
	,BILL_CYC_ID
	,NCALL_TGT
	,NCALL_SRC
	,CHRG_AMNT_TGT
	,CHRG_AMNT_SRC
	,COMPARE_NCALL
	,COMPARE_CHRG
	,SEMANTIC_NAME
	,LAST_CHNG_DTTM
	,REC_START_DT
	,REC_END_DT
	,REC_DELETED_FLAG
	,CTL_ID
	,INS_PROC_NAME
	,INS_TXF_BATCHID
	,UPD_PROC_NAME
	,UPD_TXF_BATCHID
	,BUSINESS_DATE
	,PROCESS_NAME 
	,EXECUTION_ID
	,DW_LAST_UPDATE_TIME
)
SELECT
	'${DATE_DATE}' AS DAY_ID
	,NULL AS BILL_CYC_ID
	,ZEROIFNULL(TGT.NCALL) AS NCALL_TGT
	,ZEROIFNULL(SRC.NCALL) AS NCALL_SRC
	,ZEROIFNULL(TGT.CHRG_AMT) AS CHRG_AMNT_TGT
	,ZEROIFNULL(SRC.CHRG_AMT) AS CHRG_AMNT_SRC
	,CASE WHEN ZEROIFNULL(TGT.NCALL) =  ZEROIFNULL(SRC.NCALL) THEN 'T' ELSE 'F' END AS COMPARE_NCALL
	,CASE WHEN ABS(ZEROIFNULL(TGT.CHRG_AMT) - ZEROIFNULL(SRC.CHRG_AMT)) < 1.0  THEN 'T' ELSE 'F'END AS COMPARE_CHRG
	,'DAIL_PRP_SUM' AS SEMANTIC_NAME
	,Cast(Current_Date AS TIMESTAMP(2))+ ((Current_Time - TIME '00:00:00') HOUR TO SECOND) AS LAST_CHNG_DTTM
	,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT  
	,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,0 AS CTL_ID    
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID       
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE 
	,'${PROCESS_NAME}' AS PROCESS_NAME
	,'${EXECUTION_ID}' AS EXECUTION_ID
	,Cast(Current_Date AS TIMESTAMP(2))+ ((Current_Time - TIME '00:00:00') HOUR TO SECOND) AS DW_LAST_UPDATE_TIME
FROM
(    SELECT  PAID_DT
            ,Cast(Sum(A.NCALL) AS DECIMAL(18,0)) AS NCALL
            ,Cast(Sum(A.NTWK_ACTY_CHRG_AMT) AS DECIMAL(18,4)) AS CHRG_AMT
     
     FROM
     (
          SELECT
            USG_DT
           ,PAID_DT
           ,PROD_ID
           ,CO_TYPE_CD
           ,SBSCRPN_CLASS_CD
           ,USG_SRVC_PROD_ID
           ,SRVC_PROD_ID
           ,EFFC_DT
           ,EXPR_DT
           ,SRVC_ALLW_PRTL_INDC
           ,MAX(NCALL) AS NCALL
           ,MAX(NTWK_ACTY_CHRG_AMT) AS NTWK_ACTY_CHRG_AMT
           ,SUM(SHRE_RATE) AS SHRE_RATE
           ,MAX(SRVC_RATE) AS SRVC_RATE
          FROM ${DB_STAGE}.${RTG_TABLE_NAME} 
          GROUP BY 1,2,3,4,5,6,7,8,9,10
      ) AS A
     GROUP BY 1
) AS TGT

FULL JOIN

(    
	SELECT  
		DATE '${DATE_DATE}' AS PAID_DT
	    ,Cast(Sum(A.NCALL) AS DECIMAL(18,0)) AS NCALL
	    ,Cast(Sum(A.NTWK_ACTY_CHRG_AMT) AS DECIMAL(18,4)) AS CHRG_AMT
	FROM (
		SELECT 
			Count(*) AS NCALL
			,Cast(Sum((Cast(A.ACTUALCHARGE AS DECIMAL (18,4)) * 100.0000) / (100.0000 + Coalesce(B.TAX_PCT,7.0000))) AS DECIMAL(18,4)) AS NTWK_ACTY_CHRG_AMT
		FROM ${DB_ODS}.DWO_PRM_REV_SHARE AS A 
		INNER JOIN ${DB_COMMON}.PRM_D_PRODUCT_SERVICE AS B
			ON Trim(A.CPID)|| '_' || Trim(A.SERVICEID)|| '_' || Trim(A.CONTENTID)|| '_' || Trim(A.SERVICETYPE)|| '_' || Trim(A.CONTENTTYPE)
			 = B.SRVC_PROD_CD
			 AND B.SUBR_TYPE = 'Prepaid'
		WHERE A.FILE_DATE = DATE '${NEXT_DATE_DATE}'
		AND A.WRITEOFFLAG = 'N'
		AND CASE WHEN (
		(COALESCE(A.ALLOWPARTIALCHARGE, 'N') = 'N' OR COALESCE(A.ALLOWPARTIALCHARGE, 'N') IS NULL)
		OR (
					COALESCE(A.ALLOWPARTIALCHARGE, 'N') = 'Y'
					AND A.CHARGED_DTTM = A.DEDUCTED_DTTM
					AND A.DEBTCLEARANCEFLAG NOT IN ('1','2')
				)
		) THEN 'Y' ELSE 'N' END = 'Y'

		UNION ALL

		SELECT 
			Count(*) AS NCALL
			,Cast(Sum((Cast(A.ACTUALCHARGE AS DECIMAL (18,4)) * 100.0000) / (100.0000 + Coalesce(B.TAX_PCT,7.0000))) AS DECIMAL(18,4)) AS NTWK_ACTY_CHRG_AMT
		FROM ${DB_ODS}.DWO_PRM_REV_SHARE AS A 
		INNER JOIN ${DB_COMMON}.PRM_D_PRODUCT_SERVICE AS B
			ON Coalesce(Trim(A.CALLEDNUMBERMASTER),'-1') = B.SRVC_PROD_CD
			 AND B.SUBR_TYPE = 'Prepaid'
		WHERE A.FILE_DATE = DATE '${NEXT_DATE_DATE}'
		AND A.WRITEOFFLAG = 'N'
		AND CASE WHEN (
		(COALESCE(A.ALLOWPARTIALCHARGE, 'N') = 'N' OR COALESCE(A.ALLOWPARTIALCHARGE, 'N') IS NULL)
		OR (
					COALESCE(A.ALLOWPARTIALCHARGE, 'N') = 'Y'
					AND A.CHARGED_DTTM = A.DEDUCTED_DTTM
					AND A.DEBTCLEARANCEFLAG NOT IN ('1','2')
				)
		) THEN 'Y' ELSE 'N' END = 'Y'
	) AS A
) AS SRC
ON TGT.PAID_DT = SRC.PAID_DT;
