#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_CUST_COLOR_PO_M
# AUTHOR       : Maytavee J.
# CREATED DATE : 2021-07-14
# USAGE        : Export_CUST_COLOR_PO.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
#
#----------------------------------------------------------------------------------------------------
#-- CHANGED REVISION  : 
#--  
#----------------------------------------------------------------------------------------------------
#=================================================================================================

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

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

# ================================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/TEMP                                            #
# Export File Name: YYYYMM_CUST_COLOR_PO.txt                                     #
# ================================================================================== #
CUR_MONTH=`date -d "${BUSINESSDATE} +1 day" +%Y%m`
YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
YYYYMM="${YYYY}${MM}"
YYYYMMDD="${YYYY}${MM}${DD}"

T_TIME=$(date +"%Y%m%d %H:%M:%S")

filenpath=$(dirname "${EXPORT_FILE_NAME}")
filename=${CUR_MONTH}_CUST_COLOR_PO.TXT

#ctlname=${YYYYMM}_CUST_COLOR_PO.ctl
#EXPORT_CTL_NAME=${filenpath}/${ctlname}
#FullCtlName=${EXPORT_CTL_NAME}

EXPORT_FILE_NAME=${filenpath}/${filename}
FullFileName=${EXPORT_FILE_NAME}
OutFileName=`basename ${FullFileName}`

FileTempA=${OutboundLogPath}/Outbound_CUST_COLOR_PO.tmp

SCRIPT=`echo "
-- .SET ERRORLEVEL 3807 SEVERITY 0;
DROP TABLE IF EXISTS  ${DB_STAGE}.TMP_CUST_COLOR_PO_fat_df ;
-- .SET ERRORLEVEL 3807 SEVERITY 8;

-- Forced churn subscriber subscribed advance package
CREATE TABLE ${DB_STAGE}.TMP_CUST_COLOR_PO_fat_df  AS (
SELECT 
       A.KEY_MNTH AS PRERIOD_ID
       ,A.CUST_NUMB AS CUST_NUMB
       ,C.MSISDN AS SUBR_NUMB
       ,A.PRED_COLOR AS PREDITED_COLORR
       ,A.CRTD_DTTM AS CREATE_DATE
FROM ${DB_MN}.MN_NDOP_SCOR AS A
INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC AS B
       ON A.SUBR_ID = B.SUBR_ID
       AND A.CUST_NUMB = B.ACCT_ID 
	   AND DATE '${BUSINESSDATE}' BETWEEN CAST(B.SBSCRPN_START_DT AS DATE) AND CAST(B.SBSCRPN_END_DT AS DATE)
INNER JOIN ${DB_ODS}.DWL_PRIMARY_MSISDN_LKP AS C
       ON B.CURR_SBSCRPN_ID = C.SKEY_SUB_ID
WHERE A.KEY_MNTH  = ${G_MNTH}
LIMIT 1 OVER(PARTITION BY A.SUBR_ID, A.CUST_NUMB ORDER BY B.SBSCRPN_START_DT DESC, B.SBSCRPN_END_DT DESC) 
) SEGMENTED BY HASH (CUST_NUMB) ALL NODES; 

-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

SELECT 'CURRPERD' AS '', TO_CHAR('${BUSINESSDATE}'::DATE+1,'YYYYMM')||'' AS '' ;
"`

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTempA}" -lf "${LOG_FILE_EXPORT}"
if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Prepare data FAIL" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

##CurrPerd=`grep CURRPERD ${FileTempA} | awk '{print $2}'`
##FullFileName=`echo ${FullFileName} | sed "s/CURRPERD/${CurrPerd}/g"`


#-- Export data --#
ExpQry=`echo "
SELECT 'PRERIOD_ID|CUST_NUMB|SUBR_NUMB|PREDITED_COLORR|CREATE_DATE' ;

SELECT	COALESCE(CAST((AA.PRERIOD_ID) AS VARCHAR (255)), '')|| '|' ||
	COALESCE(CAST((AA.CUST_NUMB) AS VARCHAR (255)), '')|| '|' ||
	COALESCE(CAST(TRIM(AA.SUBR_NUMB) AS VARCHAR (255)), '')|| '|' ||
	COALESCE(CAST(TRIM(AA.PREDITED_COLORR) AS VARCHAR (255)), '') || '|' ||
	COALESCE(TO_CHAR(AA.CREATE_DATE,'YYYY-MM-DD HH:MI:SS'),'')AS TXT

FROM (
SELECT PRERIOD_ID
,CUST_NUMB
,SUBR_NUMB
,PREDITED_COLORR
,CREATE_DATE
FROM ${DB_STAGE}.TMP_CUST_COLOR_PO_fat_df
WHERE PRERIOD_ID IS NOT NULL
AND CUST_NUMB IS NOT NULL
AND SUBR_NUMB IS NOT NULL
AND PREDITED_COLORR IS NOT NULL
AND CREATE_DATE IS NOT NULL
) AA 
;"`

#. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"
#
#RETURN_CODE=$?
#TOTAL_ROWS=${ACTIVITY_COUNT}
#
#
#
##G-Able Debug
#Func_Debug_Step "RETURN_CODE" "${RETURN_CODE}"    
##End G-Able Debug
#
#if [ ${RETURN_CODE} -ne 0 ]
#then
#  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
#  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
#  return 9
#fi

#-- Count data --#
CheckList=`vsql -qtc "
SELECT COUNT(*)
FROM ${DB_STAGE}.TMP_CUST_COLOR_PO_fat_df
;"`

## CHECK Validate Data 
if [ ${CheckList} -eq 0 ]
then
  iecho "Export Data 0 Row Export file Fail" | tee -a ${LOGFILE}
  return 9
fi

# ======================================================== #
# Call FastExport Mode for Export data from vertica table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
else
  FullFileNameSync=`echo ${FullFileName}| sed s/TXT/ctl/g`
  FileSize=`ls -l ${FullFileName}|awk '{print $5}'`
  echo "$(date +'%Y%m%d%H%M%S') ${FullFileName} ==> ${FileSize} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${FullFileNameSync}
  echo ${FullFileNameSync}
fi

FullFileName="${FullFileName} ${FullFileNameSync}"
echo ${FullFileName}

#-- Export Ctl --#
#ExpQryC=`echo "
#
#SELECT '${filename}'
#,'${ctlname}'
#, CASE WHEN COUNT(*) > 0 then 'success' else 'fail' end
#, COUNT(*)
#,'${T_TIME}'
#,TO_CHAR(CURRENT_TIME,'YYYYMMDD HH24:MI:SS')
#FROM (
#SELECT 
#ADJ_DATE,
#CUST_NUMB, 
#SUB_NUMB , 
#GRUP_CODE,
#CUST_TYPE,
#COALESCE(TITL,'') || '' || ' ' || COALESCE(FRST_NAME,'')  || '' || ' ' || COALESCE(LAST_NAME,'') AS CUST_NAME,
#ADJ_BY, 
#LOCN,
#REASON_CATEGORY,
#REASON,
#COMPANY,
#REMARK,
#AMT_INC_VAT,
#AMT_VAT,
#AMT_EXC_VAT,
#RANG_INC_VAT,
#PRODUCT,
#DEDUCTION_TYPE,
#BILL_PERIOD,
#REPORT,
#REF_NO
#from ${DB_STAGE}.TMP_AR_ADJ_CBS_OB ) AA 
#;"`
#
#. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQryC}" -ef "${FullCtlName}" -lf "${LOG_FILE_EXPORT}"
#
#RETURN_CODE=$?
#TOTAL_ROWS=${ACTIVITY_COUNT}
#FullFileName="${FullFileName} ${FullCtlName}"
#
#
###G-Able Debug
###Func_Debug_Step "RETURN_CODE" "${RETURN_CODE}"    
###End G-Able Debug
#
#if [ ${RETURN_CODE} -ne 0 ]
#then
#  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
#  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
#  return 9
#fi
#
