/*#######################################################################
#  Script          :  Transform_OLAP_FIN_FIN_DAIL_CONTENT_PRTL_REMAIN_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  FIN_DAIL_CONTENT_PRTL_REMAIN
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.DAIL_CONTENT_PRTL_REMAIN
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
#  ---------------------------------------------------------------------
########################################################################*/


DROP TABLE IF EXISTS TEMP_CONTENT_CHARGE ;
DROP TABLE IF EXISTS TEMP_CONTENT_RETURN ;
DROP TABLE IF EXISTS TEMP_CONTENT_WRITE_OFF ;
DROP TABLE IF EXISTS TEMP_CONTENT_REMAINING_BALANCE ;


/* -------------------------------------------------------------
 --Create => TEMP_CONTENT_CHARGE
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_CONTENT_CHARGE ON COMMIT PRESERVE ROWS	 
AS (
	SELECT 
		DATA_DT AS DAY_ID
		,CHRGD_SBSCRPN_ID AS SBSCRPN_ID 
		,CONTNT_ITEM_PROD_ID as SRVC_PROD_CD
		,'Content' AS SRVC_TYPE
		,COMP_CD
		,SUM(NCALL) AS NO_OF_CHARG
		,SUM(CAST(NTWK_ACTY_CHRG_AMT AS DECIMAL(18,4))) AS CHARG_AMT
		,SUM(CAST(NTWK_ACTY_CHRG_DEBT_AMT AS DECIMAL(18,4))) AS DEBT_AMT 
	FROM ${DB_COMMON}.USG_A_USAGE_DAILY
	WHERE NTWK_ACTY_CHRG_DEBT_AMT <> 0
	AND DATA_DT = DATE '${DATE_DATE}' 
	AND PRE_PST_NOW_PMT_CD = 0
GROUP BY 1,2,3,4,5
) SEGMENTED BY hash(DAY_ID , SRVC_PROD_CD) ALL NODES; 


/* -------------------------------------------------------------
 --Create => TEMP_CONTENT_RETURN
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_CONTENT_RETURN ON COMMIT PRESERVE ROWS	 
AS (
	SELECT 
		BUSINESS_DATE AS DAY_ID
		,SBSCRPN_ID AS SBSCRPN_ID 
		,SRVC_PROD_CD
		,'Return' AS SRVC_TYPE
		,COMP_CD
		,SUM(NO_OF_TXN) AS NO_OF_RETURN
		,SUM(CAST(RETURN_AMT AS DECIMAL(18,4))) AS RETURN_AMT 
	FROM ${DB_COMMON}.FINANCE_A_RETURN_DAILY
	WHERE BUSINESS_DATE = DATE '${DATE_DATE}'
	AND RETURN_TYPE_DESC = 'Content'
	GROUP BY 1,2,3,4,5
) SEGMENTED BY hash(DAY_ID , SBSCRPN_ID, SRVC_PROD_CD) ALL NODES;

 

/* -------------------------------------------------------------
 --Create => TEMP_CONTENT_WRITE_OFF
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_CONTENT_WRITE_OFF ON COMMIT PRESERVE ROWS	 
AS (
	SELECT 
		BUSINESS_DATE AS DAY_ID
		,SBSCRPN_ID AS SBSCRPN_ID 
		,SRVC_PROD_CD 
		,'Write Off' AS SRVC_TYPE
		,COMP_CD
		,SUM(NO_OF_TXN) AS NO_OF_WRITE_OFF
		,SUM(CAST(ADJ_AMT AS DECIMAL(18,4))) AS WRITE_OFF_AMT 
	FROM ${DB_COMMON}.FINANCE_A_ADJUSTMENT_DAILY
	WHERE BUSINESS_DATE = DATE '${DATE_DATE}'
	AND ADJ_TYPE_DESC = 'Content Write off From Subr Expire'
	GROUP BY 1,2,3,4,5
) SEGMENTED BY hash(DAY_ID , SBSCRPN_ID , SRVC_PROD_CD) ALL NODES;


/* -------------------------------------------------------------
 --Create => TEMP_CONTENT_REMAINING_BALANCE
----------------------------------------------------------------*/
-- Usage Conntent
CREATE LOCAL TEMPORARY TABLE TEMP_CONTENT_REMAINING_BALANCE ON COMMIT PRESERVE ROWS	 
AS (
	SELECT 
		DAY_ID
		,SBSCRPN_ID
		,SRVC_PROD_CD
		,COMP_CD
		,SUM(NO_OF_CHARG) AS NO_OF_CHARG
		,SUM(CAST(CHARG_AMT AS DECIMAL(18,4))) AS CHARG_AMT
		,SUM(CAST(DEBT_AMT AS DECIMAL(18,4))) AS DEBT_AMT
		,SUM(0) AS NO_OF_RETURN
		,SUM(CAST(0.00 AS DECIMAL(18,4))) AS RETURN_AMT
		,SUM(0) AS NO_OF_WRITE_OFF
		,SUM(CAST(0.00 AS DECIMAL(18,4))) AS WRITE_OFF_AMT
	FROM TEMP_CONTENT_CHARGE 
	GROUP BY 1,2,3,4
) SEGMENTED BY hash(DAY_ID , SBSCRPN_ID , SRVC_PROD_CD) ALL NODES;


/* -------------------------------------------------------------
 --Insert/Update => TEMP_CONTENT_REMAINING_BALANCE
----------------------------------------------------------------*/
-- Content Return
INSERT INTO TEMP_CONTENT_REMAINING_BALANCE
SELECT 
	DAY_ID
	,SBSCRPN_ID
	,SRVC_PROD_CD
	,COMP_CD
	,SUM(0) AS NO_OF_CHRG
	,SUM(CAST(0.00 AS DECIMAL(18,4))) AS CHARG_AMT
	,SUM(CAST(0.00 AS DECIMAL(18,4))) AS DEBT_AMT
	,SUM(NO_OF_RETURN) AS NO_OF_RETURN
	,SUM(CAST(RETURN_AMT AS DECIMAL(18,4))) AS RETURN_AMT
	,SUM(0) AS NO_OF_WRITE_OFF
	,SUM(CAST(0.00 AS DECIMAL(18,4))) AS WRITE_OFF_AMT
FROM TEMP_CONTENT_RETURN 
GROUP BY 1,2,3,4 ; 


/* -------------------------------------------------------------
 --Insert/Update => TEMP_CONTENT_REMAINING_BALANCE
----------------------------------------------------------------*/
-- Content Write-Off
INSERT INTO TEMP_CONTENT_REMAINING_BALANCE
SELECT 
	DAY_ID
	,SBSCRPN_ID
	,SRVC_PROD_CD
	,COMP_CD
	,SUM(0) AS NO_OF_CHARG
	,SUM(CAST(0.00 AS DECIMAL(18,4))) AS CHARG_AMT
	,SUM(CAST(0.00 AS DECIMAL(18,4))) AS DEBT_AMT
	,SUM(0) AS NO_OF_RETURN
	,SUM(CAST(0.00 AS DECIMAL(18,4))) AS RETURN_AMT
	,SUM(NO_OF_WRITE_OFF) AS NO_OF_WRITE_OFF
	,SUM(CAST(WRITE_OFF_AMT AS DECIMAL(18,4))) AS WRITE_OFF_AMT
FROM TEMP_CONTENT_WRITE_OFF 
GROUP BY 1,2,3,4 ; 


/* -------------------------------------------------------------
 -- Daily Summary => DAIL_CONTENT_PRTL_REMAIN
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(	 
	DAY_ID 
	,SBSCRPN_ID
	,SRVC_PROD_CD
	,NO_OF_CHARG
	,CHARG_AMT
	,DEBT_AMT
	,NO_OF_RETURN
	,RETURN_AMT
	,NO_OF_WRITE_OFF
	,WRITE_OFF_AMT
	,COMP_CD
	,BUSINESS_DATE
)
SELECT    
	DAY_ID 
	,SBSCRPN_ID
	,SRVC_PROD_CD 
	,SUM(ZEROIFNULL(NO_OF_CHARG)) AS NO_OF_CHARG
	,SUM(ZEROIFNULL(CHARG_AMT)) AS CHARG_AMT
	,SUM(ZEROIFNULL(DEBT_AMT)) AS DEBT_AMT
	,SUM(ZEROIFNULL(NO_OF_RETURN)) AS NO_OF_RETURN
	,SUM(ZEROIFNULL(RETURN_AMT)) AS RETURN_AMT
	,SUM(ZEROIFNULL(NO_OF_WRITE_OFF)) AS NO_OF_WRITE_OFF
	,SUM(ZEROIFNULL(WRITE_OFF_AMT)) AS WRITE_OFF_AMT
	,A.COMP_CD
	,'${DATE_DATE}' AS BUSINESS_DATE
FROM TEMP_CONTENT_REMAINING_BALANCE  AS A  
GROUP BY 1,2,3,11 ;
