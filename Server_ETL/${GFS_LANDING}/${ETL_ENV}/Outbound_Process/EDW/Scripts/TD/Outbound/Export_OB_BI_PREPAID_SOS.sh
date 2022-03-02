#!/bin/ksh 
#----------------------------------------------------------------------------------------------------
#-- SCRIPT NAME : Export_OB_BI_PREPAID_SOS.sql
#-- PROCESS_name : P_OB_BI_PREPAID_SOS_D
#-- DESCRIPTION : 
#-- AUTHOR        :  Kosin Y.
#-- CREATED DATE: 2020-02-17
#-- TARGET FILE PATH : /PROD/EDW/OUTPUT/USERDATA/GFA
#-- USAGE    
#--           DEOVREDW = ${ODSVWDB}  
#--           DEIVRCCB = ${IMGVRDB}
#--           DEUVREDW = ${TODSDB}
#--
#--OUTPUT 
#--           YYYYMMDDHHMMSS_BI_PREPAID_SOS.txt
#----------------------------------------------------------------------------------------------------
#-- CHANGED REVISION  : 
#--  
#-- 2020-02-17  : Nattawut K.   First creation
#-- 2020-03-31  : Anon Y.       Change conditin CARDFACEVALUE = LOANAMOUNT >>> CARDVALUEADDED = LOANAMOUNT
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
# Query for get data from database							      		   #
# ======================================================================== #
CURR_DATE=$(date '+%Y%m%d%H%M%S')
CURR_TIME=$(date '+%H%M%S')

EXPORT_FILE_NAME=`echo  "${FullFileName}" |  sed s/235959/${CURR_TIME}/`
FullFileName=${EXPORT_FILE_NAME}

#--Header--
#--Date,CUST_NUMB,SUBR_NUMB,SOS_TYPE,SOS_RATE,Switch_off_reason_code,Switch_off_reason_desc,No_of_request,SOS_AMOUNT,SOS_FEE_AMOUNT

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #

# ExpQry=`echo "  
# SELECT COALESCE(TO_CHAR(DT),'')
# ,COALESCE(TO_CHAR(CUST_NUMB),'')
# ,COALESCE(TO_CHAR(SUBR_NUMB),'')
# ,COALESCE(TO_CHAR(SOS_TYPE),'')
# ,COALESCE(TO_CHAR(SOS_RATE),'')
# ,COALESCE(TO_CHAR(Switch_off_reason_code),'')
# ,COALESCE(TO_CHAR(Switch_off_reason_desc),'')
# ,COALESCE(TO_CHAR(No_of_request),'')
# ,COALESCE(TO_CHAR(SOS_AMOUNT::DECIMAL(18,2) ),'')
# ,COALESCE(TO_CHAR(SOS_FEE_AMOUNT::DECIMAL(18,2) ),'')


# FROM (

# /*SOS Borrow*/ 
# SELECT SUBSTR(A.TRADETIME, 1, 8)  AS DT
# ,A.ACCOUNTID AS CUST_NUMB
# ,'66' || TRIM(A.CHARGINGPARTYNUMBER) AS SUBR_NUMB
# ,CAST('Borrow' AS VARCHAR(255)) AS SOS_TYPE
# ,CAST(CASE WHEN A.FEETYPE1  IN ('1')  THEN (A.CHARGEAMOUNT1/10000.00) ELSE 0  END +
# 							 CASE WHEN A.FEETYPE2 IN ('1')  THEN  (A.CHARGEAMOUNT2/10000.00) ELSE 0  END+
# 							 CASE WHEN A.FEETYPE3 IN ('1')  THEN  (A.CHARGEAMOUNT3/10000.00) ELSE 0 END +
# 							 CASE WHEN A.FEETYPE4 IN ('1')  THEN  (A.CHARGEAMOUNT4/10000.00) ELSE 0 END+
# 							 CASE WHEN A.FEETYPE5 IN ('1')  THEN (A.CHARGEAMOUNT5/10000.00) ELSE 0 END+ 
# 							 CASE WHEN A.FEETYPE6 IN ('1')  THEN (A.CHARGEAMOUNT6/10000.00) ELSE 0 END+
# 							 CASE WHEN A.FEETYPE7 IN ('1')  THEN (A.CHARGEAMOUNT7/10000.00) ELSE 0 END+
# 							 CASE WHEN A.FEETYPE8 IN ('1')  THEN (A.CHARGEAMOUNT8/10000.00) ELSE 0 END+
# 							 CASE WHEN A.FEETYPE9 IN ('1')  THEN (A.CHARGEAMOUNT9/10000.00) ELSE 0 END+
# 							 CASE WHEN A.FEETYPE10 IN ('1')  THEN (A.CHARGEAMOUNT10/10000.00) ELSE 0 END
# 			 AS DEC(18,0)) AS SOS_RATE
# ,CAST(NULL AS VARCHAR(255)) AS Switch_off_reason_code
# ,CAST(NULL AS VARCHAR(255)) AS Switch_off_reason_desc
# ,COUNT(*) AS No_of_request
# ,SUM(CAST(CASE WHEN A.FEETYPE1  IN ('1')  THEN (A.CHARGEAMOUNT1/10000.00) ELSE 0  END +
# 				CASE WHEN A.FEETYPE2 IN ('1')  THEN  (A.CHARGEAMOUNT2/10000.00) ELSE 0  END+
# 				CASE WHEN A.FEETYPE3 IN ('1')  THEN  (A.CHARGEAMOUNT3/10000.00) ELSE 0 END +
# 				CASE WHEN A.FEETYPE4 IN ('1')  THEN  (A.CHARGEAMOUNT4/10000.00) ELSE 0 END+
# 				CASE WHEN A.FEETYPE5 IN ('1')  THEN (A.CHARGEAMOUNT5/10000.00) ELSE 0 END+ 
# 				CASE WHEN A.FEETYPE6 IN ('1')  THEN (A.CHARGEAMOUNT6/10000.00) ELSE 0 END+
# 				CASE WHEN A.FEETYPE7 IN ('1')  THEN (A.CHARGEAMOUNT7/10000.00) ELSE 0 END+
# 				CASE WHEN A.FEETYPE8 IN ('1')  THEN (A.CHARGEAMOUNT8/10000.00) ELSE 0 END+
# 				CASE WHEN A.FEETYPE9 IN ('1')  THEN (A.CHARGEAMOUNT9/10000.00) ELSE 0 END+
# 				CASE WHEN A.FEETYPE10 IN ('1')  THEN (A.CHARGEAMOUNT10/10000.00) ELSE 0 END
# 			 AS DEC(18,2))) AS SOS_AMOUNT
# ,SUM(TO_CHAR((COALESCE(B1.LOANPOUNDAGE, B2.LOANPOUNDAGE) /10000.00 )::DEC(18,2),'FM999999999999999999.99'))AS SOS_FEE_AMOUNT

# FROM  ${ODSVWDB}.CBS_STG_CDR_VOU_DTN AS A 
# -- LEFT JOIN ${ODSVWDB}.CBS_OCS_LOAN_DTN AS B1
# LEFT JOIN ${ODSVWDB}.DIM_CBS_OCS_LOAN AS B1
#           ON A.SUBCOSID = B1.MAINPRODUCTKEY
#           AND COALESCE(CAST(TRIM(A.OFFERID) AS INTEGER),0) = COALESCE(B1.OFFERKEY,0)
#           AND B1.APPLYTIME  <=  TO_CHAR(CAST(A.TRADETIME AS TIMESTAMP(0)  ),'YYMMDDHHMISS') 
#           AND B1.EXPIRETIME >=  TO_CHAR(CAST(A.TRADETIME AS TIMESTAMP(0)  ),'YYMMDDHHMISS')
#           AND B1.LOANTYPE = A.LOANTYPE
#           AND A.CARDVALUEADDED = B1.LOANAMOUNT 
#           AND B1.MAINPRODUCTKEY <> -1 
# -- LEFT JOIN ${ODSVWDB}.CBS_OCS_LOAN_DTN AS B2
# LEFT JOIN ${ODSVWDB}.DIM_CBS_OCS_LOAN AS B2
#           ON COALESCE(CAST(TRIM(A.OFFERID) AS INTEGER),0)=COALESCE(B2.OFFERKEY,0)
#           AND B2.APPLYTIME  <=  TO_CHAR(CAST(A.TRADETIME AS TIMESTAMP(0)  ),'YYMMDDHHMISS') 
#           AND B2.EXPIRETIME >=  TO_CHAR(CAST(A.TRADETIME AS TIMESTAMP(0)  ),'YYMMDDHHMISS')
#           AND B2.LOANTYPE = A.LOANTYPE
#           AND A.CARDVALUEADDED = B2.LOANAMOUNT 
#           AND B2.MAINPRODUCTKEY = -1 

# WHERE A.USAGESERVICETYPE = '1700' 
# AND A.RESULTCODE = '0'
# AND A.START_DATE = DATE '${BUSINESSDATE}'
# GROUP BY 1,2,3,4,5,6,7

# UNION ALL

# /*SOS Pay back*/
# SELECT CAST(SUBSTR(A.TIMESTAMPX, 1, 8)AS VARCHAR(8)) AS DT
# ,A.ACCOUNTID AS CUST_NUMB
# ,'66' || TRIM(A.CHARGINGPARTYNUMBER) AS SUBR_NUMB
# ,CAST('Payback' AS VARCHAR(255)) AS SOS_TYPE
# ,NULL AS SOS_RATE
# ,CAST( NULL AS VARCHAR(255)) AS Switch_off_reason_code
# ,CAST( NULL AS VARCHAR(255))  AS Switch_off_reason_desc
# ,COUNT(*) AS No_of_request
# ,SUM(TO_CHAR((CASE WHEN (A.RETURNAMOUNT > A.LOANPONDAGE) THEN (A.RETURNAMOUNT - A.LOANPONDAGE)/10000.0000 
# 			    WHEN (A.RETURNAMOUNT <= A.LOANPONDAGE) THEN 0.0000
# 		  ELSE 0.0000
# 		  END)::DEC(18,2),'FM999999999999999999.99')::INTEGER) AS SOS_AMOUNT
# ,SUM(TO_CHAR((CASE WHEN (A.RETURNAMOUNT > A.LOANPONDAGE) THEN (A.LOANPONDAGE/10000.0000) 
# 				WHEN (A.RETURNAMOUNT <= A.LOANPONDAGE) THEN (A.RETURNAMOUNT/10000.0000) 
# 		  ELSE 0.0000
# 		  END)::DEC(18,2),'FM999999999999999999.99')::INTEGER) AS SOS_AMOUNT
# FROM ${ODSVWDB}.CBS_STG_CDR_RETURN_DTN AS A
# WHERE A.LOANTYPE IN (1,2) 
# AND A.START_DATE = DATE '${BUSINESSDATE}'
# GROUP BY 1,2,3,4,5,6,7

# UNION ALL

# /*SOS Write off*/
# SELECT TO_CHAR(A.SWITCHOFFDATE::DATE,'YYYYMMDD') AS DT
# ,A.ACCOUNTCODE AS CUST_NUMB
# ,A.SUBSCRIBERNUMBER AS SUBR_NUMB
# ,CAST('Writeoff' AS VARCHAR(255)) AS SOS_TYPE
# ,NULL AS SOS_RATE
# ,CAST(A.SWOF_RESN_CODE AS VARCHAR(255)) AS Switch_off_reason_code
# ,CAST(C.SBSCRPN_STAT_RSN_NM AS VARCHAR(255))  AS Switch_off_reason_desc
# ,COUNT(*) AS No_of_request
# ,SUM(CAST(B.LOANAMOUNT/10000.00 AS DEC(18,2))) AS SOS_AMOUNT
# ,SUM(CAST(B.LOANPOUNDAGE/10000.00 AS DEC(18,2))) AS SOS_FEE_AMOUNT

# -- FROM ${IMGVRDB}.IM_CCB_CS_SUBR_PCN_SWOF AS A
# FROM DTPVTB.CCB_CS_SUBR_PCN AS A (Get only current SWOF)

# --INNER JOIN ${ODSVWDB}.CBS_STG_OCS_SUBLOANINFO_DTN  AS B
# INNER JOIN ${DB_BASE}.CBS_OCS_SUBLOANINFO_DTAC  AS B
#   ON A.SUBSCRIBERKEY = B.SUBSCRIBERKEY   
# AND B.APPLYTIME < CAST(A.SWITCHOFFDATE || ' 23:59:59' AS TIMESTAMP(0)) 
# AND B.EXPIRETIME >= CAST(A.SWITCHOFFDATE || ' 23:59:59' AS TIMESTAMP(0))  

# LEFT JOIN (
# 	SELECT DISTINCT SBSCRPN_STAT_RSN_SRC_CD , SBSCRPN_STAT_RSN_NM FROM ${DB_AGG}.MAST_SBSCRPN_STAT_RSN_SWOF  -- ${TODSDB}.MAST_SBSCRPN_STAT_RSN_SWOF 
# ) AS C
# 	ON A.SWOF_RESN_CODE = C.SBSCRPN_STAT_RSN_SRC_CD 

# WHERE (1=1)
# AND (A.TELP_TYPE = 'P')
# AND (COALESCE(A.SWOF_RESN_CODE,'-1') <> '5302' /*dtac migrate to TriNet*/ ) 
# AND (B.LOANAMOUNT <> 0 OR B.LOANPOUNDAGE <> 0)
# AND  CAST(A.SWITCHOFFDATE AS DATE) =  DATE '${BUSINESSDATE}'
# GROUP BY 1,2,3,4,5,6,7
# ) A
#  ;
# "`

ExpQry=`echo "  
SELECT COALESCE(TO_CHAR(DT),'')
,COALESCE(TO_CHAR(CUST_NUMB),'')
,COALESCE(TO_CHAR(SUBR_NUMB),'')
,COALESCE(TO_CHAR(SOS_TYPE),'')
,DECODE(TO_CHAR(SOS_RATE),'0','',TO_CHAR(SOS_RATE))
,COALESCE(TO_CHAR(Switch_off_reason_code),'')
,COALESCE(TO_CHAR(Switch_off_reason_desc),'')
,COALESCE(TO_CHAR(No_of_request),'')
,COALESCE(TO_CHAR(SOS_AMOUNT::DECIMAL(18,2) ),'')
,COALESCE(TO_CHAR(SOS_FEE_AMOUNT::DECIMAL(18,2) ),'')


FROM (
  SELECT
    TO_CHAR(RTRD.DAY_ID,'YYYYMMDD') AS DT,
    RTRD.ACCT_ID::INT AS CUST_NUMB,	
    DTPVTB.SECUREACCESS('AlphaNumeric',RTRD.MSISDN) AS SUBR_NUMB,
    'Borrow' AS SOS_TYPE,
    RTRD.LOAN_AMT AS SOS_RATE,	
    '' AS Switch_off_reason_code,
    '' AS Switch_off_reason_desc,
    COUNT(*) AS No_of_request,	
    SUM(COALESCE(RTRD.LOAN_AMT,0)) AS SOS_AMOUNT,
    SUM(COALESCE(RTRD.LOAN_FEE_AMT ,0))  AS SOS_FEE_AMOUNT
  FROM
    ${DB_COMMON}.REFILL_T_RECHARGE_DAILY AS RTRD
   WHERE
        BUSINESS_DATE = '${BUSINESSDATE}'
   AND  LOAN_TYPE_DESC = 'Loan-Money'
  GROUP BY 1,2,3,5
  UNION ALL
  SELECT
        TO_CHAR(DAY_ID,'YYYYMMDD') AS DT,	
        ACCT_ID AS CUST_NUMB,
        DTPVTB.SECUREACCESS('AlphaNumeric',MSISDN) AS SUBR_NUMB,
        'Payback' AS SOS_TYPE,
        0 AS SOS_RATE,
        '' AS Switch_off_reason_code,
        '' AS Switch_off_reason_desc,
        COUNT(*) AS No_of_request,
        SUM(RETURN_AMT) AS SOS_AMOUNT,
        SUM(RETURN_FEE_AMT) AS SOS_FEE_AMOUNT	
  FROM ${DB_COMMON}.FINANCE_A_RETURN_DAILY
  WHERE RETURN_TMSTMP::DATE = '${BUSINESSDATE}' AND RETURN_TYPE_DESC = 'Loan-Money' 
  GROUP BY 1,2,3
  UNION ALL
SELECT
     To_Char(ADJ_TMSTMP, 'YYYYMMDD') AS DT
    ,ACCT_ID AS CUST_NUMB
    ,DTPVTB.SECUREACCESS('AlphaNumeric',MSISDN) AS SUBR_NUMB
    ,Cast('Writeoff' AS VARCHAR(255)) AS SOS_TYPE
    ,0 AS SOS_RATE
    ,CAST(ADJ_RSN_CD AS VARCHAR(255)) AS Switch_off_reason_code
    ,ADJ_RSN_DESC AS Switch_off_reason_desc
    ,Count(*) AS No_of_request
    ,Sum(ADJ_AMT) AS SOS_AMOUNT
    ,Sum(ADJ_FEE_AMT) AS SOS_FEE_AMOUNT
FROM ${DB_COMMON}.FINANCE_A_ADJUSTMENT_DAILY 
WHERE ADJ_TMSTMP::DATE  = DATE '${BUSINESSDATE}'
AND ADJ_TYPE_DESC = 'Loan-Money Write off From Subr Expire' 
GROUP BY 1,2,3,4,5,6,7) A;
"`

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 8
fi

      #===========================================================#
      #   EXPORT_FILE_SYNC                                        #
      #===========================================================#
  YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
  MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
  DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
  YYYYMM="${YYYY}${MM}"
  YYYYMMDD="${YYYY}${MM}${DD}"

  FileSize=`ls -l ${EXPORT_FILE_NAME}|awk '{print $5}'`

  FullFileNameSync=$(echo "${FullFileName}" | sed -e 's/\.txt/.sync/g')

# echo "$(date +'%Y%m%d%H%M%S') ${EXPORT_FILE_NAME} ==> ${FileSize} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" >  ${TDENV}/EDW/OUTPUT/GFA/RA/${YYYYMMDD}${CURR_TIME}_BI_PREPAID_SOS.sync
  echo "$(date +'%Y%m%d%H%M%S') ${EXPORT_FILE_NAME} ==> ${FileSize} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" >  ${FullFileNameSync}

 if [ $? -ne 0 ]
  then
    iecho "ERR: Generate control file ${EXPORT_FILE_NAME} failed" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
  fi

 FullFileName="${FullFileName} ${FullFileNameSync}"


