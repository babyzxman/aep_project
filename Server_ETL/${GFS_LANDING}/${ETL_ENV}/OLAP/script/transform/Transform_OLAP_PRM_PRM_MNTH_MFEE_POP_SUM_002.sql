/*#######################################################################
#  Script        :  Transform_OLAP_PRM_MNTH_MFEE_POP_SUM_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PRM_MNTH_MFEE_POP_SUM
#  Team          :  BI
#  Developer     :  Gun Thep-injai
#  SA            :  Gun Thep-injai
#  Description   :  Postpaid Monthly Fee Summary
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.MNTH_MFEE_POP_SUM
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
	COALESCE(TGT.DAY_ID,SRC.DAY_ID) AS DAY_ID
        ,COALESCE(TGT.BILL_CYC_ID,SRC.BILL_CYC_ID) AS BILL_CYC_ID
	,ZEROIFNULL(TGT.NCALL) AS NCALL_TGT
	,ZEROIFNULL(SRC.NCALL) AS NCALL_SRC
	,ZEROIFNULL(TGT.CHRG_AMT) AS CHRG_AMNT_TGT
	,ZEROIFNULL(SRC.CHRG_AMT) AS CHRG_AMNT_SRC
	,CASE WHEN ZEROIFNULL(TGT.NCALL) =  ZEROIFNULL(SRC.NCALL) THEN 'T' ELSE 'F' END AS COMPARE_NCALL
	,CASE WHEN ZEROIFNULL(TGT.CHRG_AMT) = ZEROIFNULL(SRC.CHRG_AMT) THEN 'T' ELSE 'F'END AS COMPARE_CHRG
	,'MNTH_MFEE_POP_SUM' AS SEMANTIC_NAME
	,Cast(Current_Date AS TIMESTAMP(2))+ ((Current_Time - TIME '00:00:00') HOUR TO SECOND) AS LAST_CHNG_DTTM
	,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT  
	,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,0 AS CTL_ID    
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID       
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
	,'${MONTH_LDATE}'::DATE AS BUSINESS_DATE 
	,'${PROCESS_NAME}' AS PROCESS_NAME
	,'${EXECUTION_ID}' AS EXECUTION_ID
	,Cast(Current_Date AS TIMESTAMP(2))+ ((Current_Time - TIME '00:00:00') HOUR TO SECOND) AS DW_LAST_UPDATE_TIME
FROM
(    SELECT  DATE '${MONTH_LDATE}' AS DAY_ID
            ,A.BILL_CYC_ID 
			,Cast(Sum(A.NCALL) AS DECIMAL(18,0)) AS NCALL
            ,Cast(Sum(A.MFEE_AMT) AS DECIMAL(18,4)) AS CHRG_AMT
     
     FROM
     (
          SELECT
				INV_MNTH
			   ,BILL_MNTH
			   ,BILL_CYC_ID
			   ,PAID_MNTH
			   ,PROD_ID
			   ,CO_TYPE_CD
			   ,SBSCRPN_CLASS_CD
			   ,USG_SRVC_PROD_ID
			   ,PKG_PROD_ID
			   ,CHRG_PROD_ID
			   ,CHRG_OFFER_ID
			   ,EFFC_DT
			   ,EXPR_DT
			   ,BILL_TYPE_CD
			   ,SLED_FLAG
			   ,MAX(NCALL) AS NCALL
			   ,MAX(MFEE_AMT) AS MFEE_AMT
          FROM ${DB_STAGE}.${RTG_TABLE_NAME}
          GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
      ) AS A
     GROUP BY 1,2
) AS TGT

FULL JOIN

(    
	SELECT  
		DATE '${MONTH_LDATE}' AS DAY_ID
		,A.BILL_CYC_ID
	    ,Cast(Sum(A.NCALL) AS DECIMAL(18,0)) AS NCALL
	    ,Cast(Sum(A.MFEE_AMT) AS DECIMAL(18,4)) AS CHRG_AMT
	FROM (
		-- NON-PAY --
		SELECT 
			(CASE WHEN CAST(SUBSTR(A.BILLCYCLEID,7,2) AS INTEGER) BETWEEN 1 AND 4 THEN 1
			  WHEN CAST(SUBSTR(A.BILLCYCLEID,7,2) AS INTEGER) BETWEEN 5 AND 8 THEN 2
			  WHEN CAST(SUBSTR(A.BILLCYCLEID,7,2) AS INTEGER) BETWEEN 9 AND 12 THEN 3
			  WHEN CAST(SUBSTR(A.BILLCYCLEID,7,2) AS INTEGER) BETWEEN 13 AND 16 THEN 4
			  WHEN CAST(SUBSTR(A.BILLCYCLEID,7,2) AS INTEGER) BETWEEN 17 AND 20 THEN 5
			  WHEN CAST(SUBSTR(A.BILLCYCLEID,7,2) AS INTEGER) BETWEEN 21 AND 24 THEN 6
			  WHEN CAST(SUBSTR(A.BILLCYCLEID,7,2) AS INTEGER) BETWEEN 25 AND 28 THEN 7
			END) AS BILL_CYC_ID
			,Count(*) AS NCALL
			,SUM(CAST(A.ACTUALCHARGE AS DEC(18,4))) AS MFEE_AMT
		FROM ${DB_ODS}.DWO_PRM_NON_PAYMENT AS A 
		INNER JOIN ${DB_BASE}.DWR_CBS_BILLCYCLEID AS F
			ON A.BILLCYCLEID = F.BILL_CYCLE_ID
                       AND F.COMP_CD = 20
		WHERE F.BILL_CYCLE_MONTH = '${PREV_MONTH_ID}'
		AND (CASE WHEN CAST(SUBSTR(A.BILLCYCLEID,7,2) AS INTEGER) BETWEEN 1 AND 4 THEN 1
		  WHEN CAST(SUBSTR(A.BILLCYCLEID,7,2) AS INTEGER) BETWEEN 5 AND 8 THEN 2
		  WHEN CAST(SUBSTR(A.BILLCYCLEID,7,2) AS INTEGER) BETWEEN 9 AND 12 THEN 3
		  WHEN CAST(SUBSTR(A.BILLCYCLEID,7,2) AS INTEGER) BETWEEN 13 AND 16 THEN 4
		  WHEN CAST(SUBSTR(A.BILLCYCLEID,7,2) AS INTEGER) BETWEEN 17 AND 20 THEN 5
		  WHEN CAST(SUBSTR(A.BILLCYCLEID,7,2) AS INTEGER) BETWEEN 21 AND 24 THEN 6
		  WHEN CAST(SUBSTR(A.BILLCYCLEID,7,2) AS INTEGER) BETWEEN 25 AND 28 THEN 7
		END) ='${CYCLE_NO}'
		AND A.PRODUCTID IS NOT NULL 
		AND A.REQUEST_ACTION <> '2'   
		AND F.STATUS = 50 /* Billing Confirm */
		AND F.EFFECTIVE = '2'
		GROUP BY 1 
	) AS A
	GROUP BY 1,2
) AS SRC
ON TGT.DAY_ID = SRC.DAY_ID
AND TGT.BILL_CYC_ID = SRC.BILL_CYC_ID ;
