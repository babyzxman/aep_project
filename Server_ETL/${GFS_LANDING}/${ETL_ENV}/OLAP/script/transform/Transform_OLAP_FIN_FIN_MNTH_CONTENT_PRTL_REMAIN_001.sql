/*#######################################################################
#  Script          :  Transform_OLAP_FIN_FIN_MNTH_CONTENT_PRTL_REMAIN_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  FIN_MNTH_CONTENT_PRTL_REMAIN
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.MNTH_CONTENT_PRTL_REMAIN
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  ${DB_COMMON}
#      ${DB_COMMON}   =  ${DB_COMMON}
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0        Krailas S.        09-09-2022       Initial Version
#  1.1        Kosin Y.        	07-11-2022       Modify step of join Table DWR_DPDP_PRODUCT_PROFILE_REPORT_DOB_PARTIAL_HIST
#  ---------------------------------------------------------------------
########################################################################*/ 


DROP TABLE IF EXISTS TEMP_BLNC_FRWRD ;
DROP TABLE IF EXISTS TEMP_BLNC_CURR ;
DROP TABLE IF EXISTS TEMP_BLNC_ON_MNTH ;


CREATE LOCAL TEMPORARY TABLE TEMP_BLNC_FRWRD ON COMMIT PRESERVE ROWS	 
AS (
	SELECT 
		${MONTH_ID} AS MNTH_ID 
		,COMP_CD
		,SUM(ZEROIFNULL(REMAIN_BLNC_AMT)) AS BLNC_FRWRD_AMT
		,SUM(0.0000) AS DEBT_AMT
		,SUM(0.0000) AS RETURN_AMT
		,SUM(0.0000) AS WRITE_OFF_AMT
	FROM ${DB_AGG}.MNTH_CONTENT_PRTL_REMAIN  AS A 
	WHERE MNTH_ID = ${PREV_MONTH_ID}
	GROUP BY 1,2
) SEGMENTED BY hash(MNTH_ID) ALL NODES;


CREATE LOCAL TEMPORARY TABLE TEMP_BLNC_CURR ON COMMIT PRESERVE ROWS	 
AS (
	SELECT 
		${MONTH_ID} AS MNTH_ID 
		,A.COMP_CD
		,SUM(0.0000) AS BLNC_FRWRD_AMT
		,SUM(A.DEBT_AMT) AS DEBT_AMT
		,SUM(A.RETURN_AMT) AS RETURN_AMT
		,SUM(A.WRITE_OFF_AMT) AS WRITE_OFF_AMT 
	FROM ${DB_AGG}.DAIL_CONTENT_PRTL_REMAIN AS A
	--INNER JOIN ${DB_AGG}.MAPP_SRVC_PROFL AS B
	--	ON A.SRVC_PROD_CD = B.SRVC_PROD_ID
	INNER JOIN ${DB_BASE}.DWR_DPDP_PRODUCT_PROFILE_REPORT_DOB_PARTIAL_HIST AS C
		--ON B.SRVC_ID = C.TARIFF_CODE_FOR_TRX_USAGE_FEE 
		ON SPLIT_PART(A.SRVC_PROD_CD, '_', 2) = C.TARIFF_CODE_FOR_TRX_USAGE_FEE
		AND DATE '${DATE_DATE}' BETWEEN CAST(C.SUBSCRIBE_START_TIME AS DATE) AND CAST(C.SUBSCRIBE_END_TIME AS DATE) 
		AND DATE '${DATE_DATE}' BETWEEN CAST(C.RCRD_STRT_DT AS DATE) AND CAST(C.RCRD_END_DT AS DATE)
	WHERE TO_CHAR(A.DAY_ID, 'YYYYMM')::INT = ${MONTH_ID} 
	GROUP BY 1,2
) SEGMENTED BY hash(MNTH_ID) ALL NODES;


CREATE LOCAL TEMPORARY TABLE TEMP_BLNC_ON_MNTH ON COMMIT PRESERVE ROWS	 
AS (
	SELECT * FROM TEMP_BLNC_FRWRD 
	UNION ALL
	SELECT * FROM TEMP_BLNC_CURR 
) SEGMENTED BY hash(MNTH_ID) ALL NODES;


/* -------------------------------------------------------------
 -- Monthly Summary => MNTH_CONTENT_PRTL_REMAIN
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(	 
	MNTH_ID  
	,BLNC_FRWRD_AMT
	,DEBT_AMT 
	,RETURN_AMT 
	,WRITE_OFF_AMT
	,REMAIN_BLNC_AMT
	,COMP_CD
	,BUSINESS_DATE
)
SELECT    
	MNTH_ID 
	,SUM(BLNC_FRWRD_AMT) AS BLNC_FRWRD_AMT 
	,SUM(DEBT_AMT) AS DEBT_AMT
	,SUM(RETURN_AMT) AS RETURN_AMT
	,SUM(WRITE_OFF_AMT) AS WRITE_OFF_AMT
	,SUM(BLNC_FRWRD_AMT)
		+ SUM(DEBT_AMT)
		- SUM(RETURN_AMT)
		- SUM(WRITE_OFF_AMT)
	AS REMAIN_BLNC_AMT 
	,COMP_CD
	,'${DATE_DATE}' AS BUSINESS_DATE
FROM TEMP_BLNC_ON_MNTH  AS A  
GROUP BY 1,7 ;
