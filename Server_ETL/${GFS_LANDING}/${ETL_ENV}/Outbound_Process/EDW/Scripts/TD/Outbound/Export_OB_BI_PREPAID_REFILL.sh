#!/bin/ksh  
#----------------------------------------------------------------------------------------------------
#-- SCRIPT NAME : Export_OB_BI_PREPAID_REFILL.sql
#-- DESCRIPTION : 
#-- AUTHOR        :  Piyanat K.
#-- CREATED DATE: 2017-09-13
#-- USAGE    
#--           ${TGTVDB} : PDUVREDW
#--
#--OUTPUT 
#--           YYYYMMDDHHMISS_BI_PREPAID_REFILL.txt
#----------------------------------------------------------------------------------------------------
#-- CHANGED REVISION  : 
#--  
#    2021-01-08 : Suebsaukl.A Migrate to Vertica
#----------------------------------------------------------------------------------------------------
#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

TOTAL_ROWS=0

Usage()
{
  echo "usage: ${PROGNAME} [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]"
}

if [ $# -eq 6 ]
then
  PROCESS_NAME=$1
  DB=$2
  TABLE_NAME=$3
  EXPORT_FILE_NAME=$4
  LOG_FILE_EXPORT=$5
  BUSINESSDATE=$6
else
  Usage
  return 9
fi

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc
 
# ======================================================================== #
# Query for get data from database							      				  			  #
# ======================================================================== #
CURR_DATE=$(date '+%Y%m%d%H%M%S')
CURR_TIME=$(date '+%H%M%S')

EXPORT_FILE_NAME=`echo  "${FullFileName}" |  sed s/235959/${CURR_TIME}/`
FullFileName=${EXPORT_FILE_NAME}

#--Header--
#-- Company code, Transaction date, CDR_TYPE, Usage Service Type, Trade type, Trade channel, Reason Code, Sum of No. CDR, Sum charge amount  or Sum Fee amount

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
ExpQry=`echo "  
SELECT
     COALESCE(TO_CHAR(A.COMP_CD),'')
	 ,COALESCE(A.DAY_ID,'')
     -- ,COALESCE(TRIM(CAST(TO_CHAR(A.DAY_ID, 'YYYYMMDD')||''  AS VARCHAR(255))),'')
     ,COALESCE(TO_CHAR(A.SRC_TYPE),'')
     ,COALESCE(TO_CHAR(A.USG_SRVC_PROD_SRC_CD),'')
     ,COALESCE(TO_CHAR(A.TRADE_TYPE_CD),'')
     ,COALESCE(TO_CHAR(A.TRADE_CHNL_CD),'')    
     ,COALESCE(TO_CHAR(A.REASON_CODE),'')          
     ,COALESCE(TO_CHAR(SUM(A.NTRAN)::DECIMAL(18,0) ),'')
     ,COALESCE(TO_CHAR(SUM(A.RFLL_MAIN)::DECIMAL(18,2) ),'')

FROM 
(
	SELECT 
		 A.COMP_CD		
		,TO_CHAR(A.DAY_ID, 'YYYYMMDD')||'' AS DAY_ID
		,A.SRC_TYPE		
		,A.USG_SRVC_PROD_SRC_CD		
		,COALESCE(TRIM(A.TRADE_TYPE_CD) ,'') AS TRADE_TYPE_CD
		,COALESCE(TRIM(A.TRADE_CHNL_CD),'')  AS TRADE_CHNL_CD
		,TRIM(CASE 
			     WHEN A.USG_SRVC_PROD_SRC_CD = '3906' AND A.RFLL_TYPE = 'Happy Online' THEN '7003'	/* TPM240500005 TMN Proserm Improvement */
			     WHEN A.USG_SRVC_PROD_SRC_CD = '3906' AND A.RFLL_TYPE = 'AIRTIME-BULK' THEN '8000' 
				 WHEN A.USG_SRVC_PROD_SRC_CD = '3906' AND A.RFLL_TYPE = 'Adjust Proserm' THEN '4310'	/* TPM240500005 TMN Proserm Improvement */
			  ELSE '' END) AS  REASON_CODE
		,SUM(A.NTRAN) AS NTRAN
		,SUM(CAST(A.RFLL_MAIN AS DEC(18,2))) AS RFLL_MAIN
	FROM  ${TGTVDB}.DAIL_RFLL_SRC_SUM AS A

	WHERE A.DAY_ID = DATE '${BUSINESSDATE}'
	GROUP BY 1,2,3,4,5,6,7

	UNION ALL 

	SELECT 
		 CAST(A.COMP_CD AS VARCHAR(2)) AS  COMP_CD
		,TO_CHAR(A.DAY_ID, 'YYYYMMDD')||'' AS DAY_ID
		,A.SRC_TYPE
		,A.USG_SRVC_PROD_CD
		,''  AS TRADE_TYPE_CD
		,''  AS TRADE_CHNL_CD
		,COALESCE(TRIM(A.REASONCODE::VARCHAR(30)) ,'') AS REASON_CODE
		,SUM(A.NCALL) AS NCALL
		,SUM(CAST(A.REVN_AMNT AS DEC(18,2)) + CAST(A.FEE_AMNT AS DEC(18,2))) AS RFLL_MAIN

	FROM  ${TGTVDB}.DAIL_CDR_SRC_SUM AS A

	WHERE A.TELP_TYPE = 'P'
	AND A.SRC_TYPE IN ('MGR', 'MON')
	AND A.DAY_ID = DATE '${BUSINESSDATE}'
	GROUP BY 1,2,3,4,5,6,7

	UNION ALL 

	SELECT 
		CAST(A.COMP_CODE AS VARCHAR(2)) AS  COMP_CD
		-- ,TO_CHAR(A.START_DATE, 'YYYYMMDD')||'' AS DAY_ID
		,TO_CHAR(A.FILE_DATE, 'YYYYMMDD')||'' AS DAY_ID
		,CASE WHEN TRX_TYPE IN ('rtr_topup') THEN 'ERT' ELSE  'ERR' END AS SRC_TYPE
		,'' AS USG_SRVC_PROD_CD
		,''  AS TRADE_TYPE_CD
		,''  AS TRADE_CHNL_CD
		,'' AS REASON_CODE
		,COUNT(*) AS NCALL
	  ,SUM(CAST(
	  	CASE 
			WHEN A.TRX_TYPE IN ('rtr_topup') THEN A.TOPUP_PRCE_SELL
			WHEN A.TRX_TYPE IN ('topup_rectify','dtac_rectify') THEN A.PREPAID_AMOUNT * (-1)
			WHEN A.TRX_TYPE IN ('transfer_rectify') THEN A.AMOUNT * (-1)
			ELSE A.AMOUNT 
		END AS DEC(18,2))
	  ) AS RFLL_MAIN 
	-- FROM ${ODSVWDB}.HP_STG_HP_ER_TRX AS A
	FROM ${DB_ODS}.DWO_ER_TRANSACTION AS A
	-- WHERE START_DATE = DATE '${BUSINESSDATE}'
	WHERE FILE_DATE = DATE '${BUSINESSDATE}'
	AND (
			(UPPER(TRX_TYPE) = 'RTR_TOPUP' AND UPPER(FROM_TYPE) = 'RTR' AND UPPER(TO_TYPE) = 'AIRTIME')
	      OR (UPPER(TRX_TYPE) IN ('TOPUP_RECTIFY','DTAC_RECTIFY') AND UPPER(FROM_TYPE) = 'AIRTIME' AND UPPER(TO_TYPE) = 'RTR')
	)
	GROUP BY 1,2,3,4,5,6,7
	 
	UNION ALL 
	 
	  SELECT 
		CAST(SUBSTR(COALESCE(B.APPL_CODE, A.APPL_CODE),2,2) AS VARCHAR(2)) AS  COMP_CD
		-- ,TO_CHAR(A.START_DATE, 'YYYYMMDD')||'' AS DAY_ID
		,TO_CHAR(A.FILE_DATE, 'YYYYMMDD')||'' AS DAY_ID
		,CASE WHEN COALESCE(B.TRX_TYPE, A.TRX_TYPE) IN ('withdraw') THEN 'HPT' ELSE  'HPR' END AS SRC_TYPE
		,'' AS USG_SRVC_PROD_CD
		,''  AS TRADE_TYPE_CD
		,''  AS TRADE_CHNL_CD
		,'' AS REASON_CODE
		,COUNT(*) AS NCALL
	  ,SUM(CAST(
	  	CASE 
			WHEN COALESCE(B.TRX_TYPE, A.TRX_TYPE) IN ('withdraw') THEN  COALESCE(B.PRCE_SELL, A.PRCE_SELL) 
			WHEN COALESCE(B.TRX_TYPE, A.TRX_TYPE) IN ('withdraw_rectify') THEN COALESCE(B.PRCE_SELL, A.PRCE_SELL)  * (-1)
			ELSE COALESCE(B.AMOUNT, A.AMOUNT)
		END AS DEC(18,2))
	  ) AS RFLL_MAIN 
	-- FROM ${ODSVWDB}.HP_STG_HP_ER_TRX AS A
	FROM ${DB_ODS}.DWO_ER_TRANSACTION AS A	
	-- LEFT JOIN ${ODSVWDB}.HP_STG_HP_ER_RECTIFY AS B
	LEFT JOIN ${DB_ODS}.DWO_ER_RECTIFY AS B	  
		 ON  A.TRANSID = B.TRANSID
		 -- AND A.START_DATE = B.START_DATE
		 AND A.FILE_DATE = B.FILE_DATE
		 AND B.TRX_TYPE = 'withdraw_rectify'
		 AND B.ORIG_CCUNAME = 'Reverse_ProSerm'
	-- WHERE A.START_DATE = DATE '${BUSINESSDATE}'
	WHERE A.FILE_DATE = DATE '${BUSINESSDATE}'	
	AND (
			(UPPER(COALESCE(B.TRX_TYPE, A.TRX_TYPE))= 'WITHDRAW' AND UPPER(COALESCE(B.FROM_TYPE, A.FROM_TYPE)) = 'RTR' AND UPPER(COALESCE(B.TO_TYPE, A.TO_TYPE)) = 'MASTER' AND COALESCE(B.ORIG_CCUNAME , A.ORIG_CCUNAME ) NOT IN ('ePIN','Reverse_ePIN','Rectify_ePIN','JaewWallet','Reverse_JaewWallet','Rectify_JaewWallet'))
		OR (UPPER(COALESCE(B.TRX_TYPE, A.TRX_TYPE)) = 'WITHDRAW_RECTIFY' AND UPPER(COALESCE(B.FROM_TYPE, A.FROM_TYPE)) = 'MASTER' AND UPPER(COALESCE(B.TO_TYPE, A.TO_TYPE)) = 'RTR' AND COALESCE(B.ORIG_CCUNAME , A.ORIG_CCUNAME ) NOT IN ('ePIN','Reverse_ePIN','Rectify_ePIN','JaewWallet','Reverse_JaewWallet','Rectify_JaewWallet'))
	)
	GROUP BY 1,2,3,4,5,6,7

) AS A
GROUP BY 1,2,3,4,5,6,7
;
"`

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return   8
fi
