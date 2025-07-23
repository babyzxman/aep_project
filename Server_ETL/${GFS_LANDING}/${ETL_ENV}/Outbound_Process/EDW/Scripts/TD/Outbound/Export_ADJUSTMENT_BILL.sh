#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_ADJUSTMENT_BILL_M
# AUTHOR       : Paradee L.
# CREATED DATE : 2017-12-22
# USAGE       : Export_ADJUSTMENT_BILL.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
#
#----------------------------------------------------------------------------------------------------
#-- CHANGED REVISION  : 
#--  
#-- 2021-01-12  : Suebsakul A.   Migrateion to Vertica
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
# Export Path Name: /DEV/EDW/OUTPUT/ESRVC                                            #
# Export File Name: YYYYMMDD_LINEUSSD_Summary.txt                                    #
# ================================================================================== #
YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
YYYYMM="${YYYY}${MM}"
YYYYMMDD="${YYYY}${MM}${DD}"

T_TIME=$(date +"%Y%m%d %H:%M:%S")

filenpath=$(dirname "${EXPORT_FILE_NAME}")
filename=${YYYYMM}_adjustment_bill.csv

ctlname=${YYYYMM}_adjustment_bill.ctl
EXPORT_CTL_NAME=${filenpath}/${ctlname}
FullCtlName=${EXPORT_CTL_NAME}

EXPORT_FILE_NAME=${filenpath}/${filename}
FullFileName=${EXPORT_FILE_NAME}
OutFileName=`basename ${FullFileName}`

FileTempA=${OutboundLogPath}/Outbound_ADJUSTMENT_BILL.tmp

SCRIPT=`echo "
-- .SET ERRORLEVEL 3807 SEVERITY 0;
DROP TABLE IF EXISTS  ${DB_STAGE}.TMP_AR_ADJ_CBS_OB ;
-- .SET ERRORLEVEL 3807 SEVERITY 8;

-- Forced churn subscriber subscribed advance package
CREATE TABLE ${DB_STAGE}.TMP_AR_ADJ_CBS_OB  AS (
SELECT 
AR_ADJ_CBS.ADJ_DT as adj_date,
AR_ADJ_CBS.CUST_NUMB as cust_numb, 
AR_ADJ_CBS.SUBR_NUMB as sub_numb , 
CS_CUST.GRUP_CODE as grup_code,
CASE WHEN CS_CUST.GRUP_CODE = '0' THEN 'Individual'
        ELSE 'Corporate' END as cust_type,
COALESCE(CS_CUST.TITL,'') as TITL , 
${DB_BASE}.secureaccess('Unicode',CS_CUST.FRST_NAME) AS FRST_NAME,
${DB_BASE}.secureaccess('Unicode',CS_CUST.LAST_NAME) AS LAST_NAME,
AR_ADJ_CBS.CRTD_BY as adj_by, 
AR_ADJ_CBS.LOCN_CD || ' ' || AR_ADJ_CBS.LOCN_NM as locn,
AR_ADJ_CBS.ADJ_RSN_CAT as reason_category,
AR_ADJ_CBS.ADJ_RSN_TYPE_CD_VAL || ' ' || AR_ADJ_CBS.ADJ_RSN_TYPE_DESC as reason,
CASE WHEN AR_ADJ_CBS.COMP_CODE = '10' THEN 'DTAC'
        WHEN AR_ADJ_CBS.COMP_CODE = '20' THEN 'DTN'
ELSE 'OTHER' END as company,
CASE WHEN AR_ADJ_CBS.REMK IS NULL AND AR_ADJ_CBS.LOCN_CD='02155' THEN '?'
ELSE AR_ADJ_CBS.REMK END as remark,
AR_ADJ_CBS.ADJ_AMT as amt_inc_vat,
AR_ADJ_CBS.ADJ_VAT as amt_vat,
AR_ADJ_CBS.TMP_DIV as amt_exc_vat,
CASE WHEN AR_ADJ_CBS.ADJ_AMT BETWEEN 0 AND 50 THEN '>0-50'
         WHEN AR_ADJ_CBS.ADJ_AMT BETWEEN 50 AND 500 THEN '>50-500'
         WHEN AR_ADJ_CBS.ADJ_AMT BETWEEN 500 AND 1000 THEN '>500-1000'
         WHEN AR_ADJ_CBS.ADJ_AMT BETWEEN 1000 AND 2000 THEN '>1000-2000'
         WHEN AR_ADJ_CBS.ADJ_AMT BETWEEN 2000 AND 5000 THEN '>2000-5000'
ELSE '>5000' END as rang_inc_vat,
'Postpaid' as product,
AR_ADJ_CBS.ADJ_RSN_CAT as deduction_type,
AR_ADJ_CBS.BILL_PRD as bill_period,
'Bill' as report,
AR_ADJ_CBS.HOST_INV_NUM as ref_no
FROM  ${DB_OPR}.AR_ADJ_CBS AR_ADJ_CBS
INNER JOIN ${DB_AGG}.ODS_CCB_CS_CUST  CS_CUST
ON AR_ADJ_CBS.CUST_NUMB = CS_CUST.CUST_NUMB
WHERE AR_ADJ_CBS.ADJ_DT BETWEEN DATE'${START_OF_MONTH}' AND DATE'${END_OF_MONTH}'
AND(AR_ADJ_CBS.LOCN_CD='02004' 
OR AR_ADJ_CBS.LOCN_CD='02155' 
OR AR_ADJ_CBS.LOCN_CD='89001') 
AND AR_ADJ_CBS.ADJ_DRCT='CR' 
AND AR_ADJ_CBS.ADJ_AMT<>0 
AND AR_ADJ_CBS.COMP_CODE IN ('10','20')    ---  10 DTAC  20 DTN
ORDER BY 1
) SEGMENTED BY HASH (CUST_NUMB) ALL NODES; 

-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

SELECT 'CURRPERD' AS '', TO_CHAR('${BUSINESSDATE}'::DATE+1,'YYYYMM')||'' AS '' ;
"`

LOG_FILE_EXPORT_PRE=$(echo ${LOG_FILE_EXPORT} | sed 's/\.log/_pre\.log/g')
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTempA}" -lf "${LOG_FILE_EXPORT_PRE}"

RETURN_CODE=$?
if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Prepare data FAIL" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT_PRE})" | tee -a ${LOGFILE}
  return 6
else
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" > ${LOG_FILE_EXPORT}
    echo "Prepare data step $(date +'%Y-%m-%d %H:%M:%S')" >> ${LOG_FILE_EXPORT}
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> ${LOG_FILE_EXPORT}
    cat ${LOG_FILE_EXPORT_PRE} >> ${LOG_FILE_EXPORT}
fi

##CurrPerd=`grep CURRPERD ${FileTempA} | awk '{print $2}'`
##FullFileName=`echo ${FullFileName} | sed "s/CURRPERD/${CurrPerd}/g"`


#-- Export data --#
ExpQry=`echo "
SELECT 'ADJ_DATE,CUST_NUMB,SUB_NUMB,GRUP_CODE,CUST_TYPE,CUST_NAME,ADJ_BY,LOCN,REASON_CATEGORY,REASON,COMPANY,REMARK,AMT_INC_VAT,AMT_VAT,AMT_EXC_VAT,RANG_INC_VAT,PRODUCT,DEDUCTION_TYPE,BILL_PERIOD,REPORT,REF_NO' ;

SELECT COALESCE(TO_CHAR(AA.ADJ_DATE,'YYYY-MM-DD'),'')|| ',' ||
       COALESCE(CAST((AA.CUST_NUMB) AS VARCHAR (255)), '')|| ',' ||
       COALESCE(CAST(TRIM(AA.SUB_NUMB) AS VARCHAR (255)), '')|| ',' ||
       COALESCE(CAST((AA.GRUP_CODE) AS VARCHAR (255)), '') || ',' ||
       COALESCE(CAST(TRIM(AA.CUST_TYPE) AS VARCHAR (255)), '')|| ',' ||
       COALESCE(CAST(TRIM(AA.CUST_NAME) AS VARCHAR (255)), '') || ',' ||
       COALESCE(CAST(TRIM(AA.ADJ_BY) AS VARCHAR (255)), '')|| ',' ||
       COALESCE(CAST(TRIM(AA.LOCN) AS VARCHAR (255)), '')|| ',' ||
       COALESCE(CAST(TRIM(AA.REASON_CATEGORY) AS VARCHAR (255)), '')|| ',' ||
       COALESCE(CAST(TRIM(AA.REASON) AS VARCHAR (255)), '')|| ',' ||
       COALESCE(CAST(TRIM(AA.COMPANY) AS VARCHAR (255)), '')|| ',' ||
       COALESCE(CAST(TRIM(AA.REMARK) AS VARCHAR (255)), '')|| ',' ||
       COALESCE(CAST((AA.AMT_INC_VAT) AS VARCHAR (255)), '')|| ',' ||
       COALESCE(CAST((AA.AMT_VAT) AS VARCHAR (255)), '')    || ',' ||
       COALESCE(CAST((AA.AMT_EXC_VAT) AS VARCHAR (255)), '')    || ',' ||
       COALESCE(CAST((AA.RANG_INC_VAT) AS VARCHAR (255)), '')    || ',' ||
       COALESCE(CAST((AA.PRODUCT) AS VARCHAR (255)), '')|| ',' ||
       COALESCE(CAST(TRIM(AA.DEDUCTION_TYPE) AS VARCHAR (255)), '')|| ',' ||
       COALESCE(CAST(TRIM(AA.BILL_PERIOD) AS VARCHAR (255)), '')|| ',' ||
       COALESCE(CAST(TRIM(AA.REPORT) AS VARCHAR (255)), '')|| ',' ||
       COALESCE(CAST(TRIM(AA.REF_NO) AS VARCHAR (255)), '') AS TXT
FROM (
SELECT 
ADJ_DATE,
'\"'||CUST_NUMB||'\"' AS CUST_NUMB, 
SUB_NUMB , 
GRUP_CODE,
'\"'||CUST_TYPE||'\"' AS CUST_TYPE,
'\"'||COALESCE(TITL,'') || '' || ' ' || COALESCE(FRST_NAME,'')  || '' || ' ' || COALESCE(LAST_NAME,'')||'\"' AS CUST_NAME,
'\"'||ADJ_BY||'\"' AS ADJ_BY,
'\"'||LOCN||'\"' AS LOCN,
'\"'||REASON_CATEGORY||'\"' AS REASON_CATEGORY,
'\"'||REASON||'\"' AS REASON,
COMPANY,
'\"'||REMARK ||'\"' AS REMARK,
AMT_INC_VAT,
AMT_VAT,
AMT_EXC_VAT,
RANG_INC_VAT,
PRODUCT,
'\"'||DEDUCTION_TYPE ||'\"' AS DEDUCTION_TYPE,
BILL_PERIOD,
REPORT,
REF_NO
from ${DB_STAGE}.TMP_AR_ADJ_CBS_OB ) AA 
;"`

LOG_FILE_EXP=$(echo ${LOG_FILE_EXPORT} | sed 's/\.log/_exp\.log/g')
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXP}"

RETURN_CODE=$?
#TOTAL_ROWS=${ACTIVITY_COUNT}
TOTAL_ROWS=$(expr ${ACTIVITY_COUNT} - 1 )
if [ ${TOTAL_ROWS} -gt 0 ]
then
   EXPORT_STTS="success"
else
   EXPORT_STTS="fail"
fi

#G-Able Debug
Func_Debug_Step "RETURN_CODE" "${RETURN_CODE}"    
#End G-Able Debug

echo "${filename}|${ctlname}|${EXPORT_STTS}|${TOTAL_ROWS}|${T_TIME}|$(date +'%Y%m%d %H:%M:%S')" > ${FullCtlName}
iFullLogName=${FullCtlName}

#FullFileName="${FullFileName} ${FullCtlName}"

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXP})" | tee -a ${LOGFILE}
  return 7
else
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> ${LOG_FILE_EXPORT}
    echo "Export data step $(date +'%Y-%m-%d %H:%M:%S')" >> ${LOG_FILE_EXPORT}
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> ${LOG_FILE_EXPORT}
    cat ${LOG_FILE_EXP} >> ${LOG_FILE_EXPORT}
fi

#-- Export Ctl --#
# ExpQryC=`echo "

# SELECT '${filename}'
# ,'${ctlname}'
# , CASE WHEN COUNT(*) > 0 then 'success' else 'fail' end
# , COUNT(*)
# ,'${T_TIME}'
# ,TO_CHAR(CURRENT_TIME,'YYYYMMDD HH24:MI:SS')
# FROM (
# SELECT 
# ADJ_DATE,
# CUST_NUMB, 
# SUB_NUMB , 
# GRUP_CODE,
# CUST_TYPE,
# COALESCE(TITL,'') || '' || ' ' || COALESCE(FRST_NAME,'')  || '' || ' ' || COALESCE(LAST_NAME,'') AS CUST_NAME,
# ADJ_BY, 
# LOCN,
# REASON_CATEGORY,
# REASON,
# COMPANY,
# REMARK,
# AMT_INC_VAT,
# AMT_VAT,
# AMT_EXC_VAT,
# RANG_INC_VAT,
# PRODUCT,
# DEDUCTION_TYPE,
# BILL_PERIOD,
# REPORT,
# REF_NO
# from ${DB_STAGE}.TMP_AR_ADJ_CBS_OB ) AA 
# ;"`

#. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQryC}" -ef "${FullCtlName}" -lf "${LOG_FILE_EXPORT}"

#RETURN_CODE=$?
#TOTAL_ROWS=${ACTIVITY_COUNT}

##G-Able Debug
##Func_Debug_Step "RETURN_CODE" "${RETURN_CODE}"    
##End G-Able Debug

# if [ ${RETURN_CODE} -ne 0 ]
# then
#   iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
#   iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
#   return 9
# fi
DROP_SCRIPT=`echo "DROP TABLE IF EXISTS ${DB_STAGE}.TMP_AR_ADJ_CBS_OB ;"`
LOG_FILE_DRP=$(echo ${LOG_FILE_EXPORT} | sed 's/\.log/_drp\.log/g')

. ${MasterBteq} -db "${DB}" -md "command" -cm "${DROP_SCRIPT}" -ef "${FileTempA}" -lf "${LOG_FILE_DRP}"

RETURN_CODE=$?
if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: drop temp tale FAIL" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_DRP})" | tee -a ${LOGFILE}
  return 9
else
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> ${LOG_FILE_EXPORT}
    echo "Drop temp table step $(date +'%Y-%m-%d %H:%M:%S')" >> ${LOG_FILE_EXPORT}
    echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> ${LOG_FILE_EXPORT}
    cat ${LOG_FILE_DRP} >> ${LOG_FILE_EXPORT}
fi

rm -f ${LOG_FILE_EXPORT_PRE} ${LOG_FILE_EXP} ${LOG_FILE_DRP}

return 0
