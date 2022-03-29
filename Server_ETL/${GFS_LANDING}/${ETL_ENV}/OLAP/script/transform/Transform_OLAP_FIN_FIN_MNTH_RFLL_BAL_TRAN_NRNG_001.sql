/*#######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_MNTH_RFLL_BAL_TRAN_NRNG_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  FIN_MNTH_RFLL_BAL_TRAN_NRNG
#  Team          :  BI
#  Developer     :  Puvadee.I 
#  SA            :  Kosin Yodped    
#  Description   :  Summary of Monthly Outgoing Balance Transfer By Rank
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.MNTH_RFLL_BAL_TRAN_NRNG 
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
#  1.0       Puvadee.I        2020-10-20         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

CREATE LOCAL TEMP TABLE T_SUM_TRANSFER ON COMMIT PRESERVE ROWS  AS 
(
	SELECT 
		TO_CHAR(A.BUSINESS_DATE, 'YYYYMM') AS TRANSF_MNTH
		,A.MSISDN
		,A.COMP_CD AS CMPNY_CD  
		,CASE 
			WHEN (A.TRNF_AMT) >= 1 AND (A.TRNF_AMT)  <= 50 THEN 1
			WHEN (A.TRNF_AMT) >= 51 AND (A.TRNF_AMT)  <= 100 THEN 2 
			WHEN (A.TRNF_AMT) >= 101 AND (A.TRNF_AMT)  <= 150 THEN 3
			WHEN (A.TRNF_AMT) >= 151 AND (A.TRNF_AMT)  <= 200 THEN 4 
			ELSE 5
		END AS KEY_RNGE
		,(NO_OF_TXN)AS NO_OF_TXN 
		,(TRNF_AMT)AS TRANSFER_AMNT
		,(TRNF_FEE_AMT)AS TRANSFER_FEE_AMNT
	FROM ${DB_COMMON}.FINANCE_A_TRANSFER_DAILY AS A
	WHERE TO_CHAR(A.BUSINESS_DATE, 'YYYYMM') = '${MONTH_ID}'
	AND A.SUBR_TYPE = 'Prepaid'
	AND A.TRNF_TYPE_DESC = 'Outgoing Transfer' 
) SEGMENTED BY HASH (TRANSF_MNTH, MSISDN) ALL NODES;


CREATE LOCAL TEMP TABLE T_SUM_TRANSFER_UNIQ_SUBR ON COMMIT PRESERVE ROWS  AS 
(
	SELECT 
		TRANSF_MNTH 
		,CMPNY_CD  
		,COUNT(DISTINCT MSISDN) AS SUM_NO_UNIQ_SUBR
	FROM T_SUM_TRANSFER
	GROUP BY 1,2
) SEGMENTED BY HASH (TRANSF_MNTH, CMPNY_CD) ALL NODES;


SELECT DROP_PARTITIONS('${DB_COMMON}.MNTH_RFLL_BAL_TRAN_NRNG','${MONTH_ID}','${MONTH_ID}','true');
SELECT PARTITION_TABLE('${DB_COMMON}.MNTH_RFLL_BAL_TRAN_NRNG');


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    GREG_MTH_ID
	,BAL_TRAN_RNG
	,NO_UNIQ_SUBR
	,NO_TRAN_SUBR
	,SUM_NO_UNIQ_SUBR
	,SUM_SUBR_AMNT
	,SUM_TRAN_FEE_AMNT
	,CO_TYPE_CD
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
 	CAST(A.TRANSF_MNTH AS INT) AS GREG_MTH_ID
 	,B.BLTF_RNGE AS BAL_TRAN_RNG
 	,COUNT (DISTINCT A.MSISDN) AS NO_UNIQ_SUBR
 	,SUM(A.NO_OF_TXN) AS NO_TRAN_SUBR
	,(C.SUM_NO_UNIQ_SUBR) AS SUM_NO_UNIQ_SUBR
 	,SUM(A.TRANSFER_AMNT) AS SUM_SUBR_AMNT
 	,SUM(A.TRANSFER_FEE_AMNT) AS SUM_TRAN_FEE_AMNT
	,CAST(A.CMPNY_CD AS INT) AS CO_TYPE_CD
	,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT  
	,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,0 AS CTL_ID    
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID       
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
    ,'${MONTH_LDATE}'::DATE AS BUSINESS_DATE 
FROM T_SUM_TRANSFER AS A
LEFT JOIN T_SUM_TRANSFER_UNIQ_SUBR AS C
	ON A.TRANSF_MNTH = C.TRANSF_MNTH
	AND A.CMPNY_CD = C.CMPNY_CD
LEFT JOIN ${DB_BASE}.DEF_MAST_REAL_RNGE AS B
	ON A.KEY_RNGE = B.KEY_REAL_RNGE
GROUP BY 1,2,5,8
;
