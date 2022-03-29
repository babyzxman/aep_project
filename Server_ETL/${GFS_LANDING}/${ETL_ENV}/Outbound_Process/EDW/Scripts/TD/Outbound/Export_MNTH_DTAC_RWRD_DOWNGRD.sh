#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_MNTH_DTAC_RWRD_DOWNGRD_M
# AUTHOR       : Sunisa N.
# CREATED DATE : 2016-08-23
# USAGE        : Export_MNTH_DTAC_RWRD_DOWNGRD.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
# 2017-06-20   : Sunisa N. - Change source table and column REMARK 
# 2017-07-24   : Sunisa N. - Add field PKG_CD
#=================================================================================================

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

CheckValidPath()
{
  path=$@

  if [[ ${path} != "" ]]
  then
    if [ ${path} == "/" ] || [ $(echo "${path}" | grep -c '//' | awk '{print $1}') -eq 1 ]
    then
      iecho "ERR: Cannot use this ... Please check file: ${path}." | tee -a ${LOGFILE}
      return 1
    fi
  else
    iecho "ERR: Please check, no value for file parameter." | tee -a ${LOGFILE}
    return 1
  fi
}

Purge_Mnthly()
{
  FileTempDel="${OutboundLogPath}/Outbound_Check_PurgeMnth.tmp"
  LogFileTempDel="${OutboundLogPath}/Outbound_Check_PurgeMnth.log"

  ### keep current , 6 months
  . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT TO_CHAR(ADD_MONTHS(GREG_DT_DT,-1),'YYYYMM') AS '',TO_CHAR(ADD_MONTHS(GREG_DT_DT,-6),'YYYYMM')AS '' FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_DT_DT = DATE'${BUSINESSDATE}'+1;" -ef "${FileTempDel}" -lf "${LogFileTempDel}"

  NORMAL_MNTH=`cat ${FileTempDel} | awk '{print $2}'`

  DEL_NORMAL_PATH=`echo "${E_PATH}"| sed -e "s/${G_MNTH}/${NORMAL_MNTH}/g"`

  rm -f ${FileTempDel}

  rm -rf ${DEL_NORMAL_PATH}
  if [ $? -ne 0 ]
  then
    iecho "WRN: Purge file on ${DEL_NORMAL_PATH} failed" | tee -a ${LOGFILE}
  fi

}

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

FileTempA="${OutboundLogPath}/Outbound_Check_GetMnth.tmp"
LogFileTempA="${OutboundLogPath}/Outbound_Check_GetMnth.log"

. ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT (GREG_MTH_ID)AS '' FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_DT_DT = DATE'${BUSINESSDATE}'+1;" -ef "${FileTempA}" -lf "${LogFileTempA}"

CURR_MNTH=`cat ${FileTempA} | awk '{print $1}'`

rm -f ${FileTempA}

#EXPORT_PATH=$(dirname "${EXPORT_FILE_NAME}") | sed s/${G_MNTH}/${CURR_MNTH}/g
E_PATH="$(dirname ${EXPORT_FILE_NAME})"
EXPORT_PATH=`echo "${E_PATH}"| sed -e "s/${G_MNTH}/${CURR_MNTH}/g"`

FileName=`echo $(basename "${EXPORT_FILE_NAME}")|sed -e "s/${G_MNTH}/${CURR_MNTH}/g"`


CheckValidPath "${EXPORT_PATH}"

if [ ! -e "${EXPORT_PATH}" ]; then
  mkdir "${EXPORT_PATH}"
fi

FullFileName="${EXPORT_PATH}/${FileName}"


## Purge file on Normal Path
Purge_Mnthly

ExpQry="
SELECT
  COALESCE(CAST(CUST_NUMB AS VARCHAR(255)),'') AS CUST_NUMB
, COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB) AS VARCHAR(255)),'') AS SUBR_NUMB
, COALESCE(CAST(ACCT_TYPE_NM  AS VARCHAR(255)),'') AS ACCT_TYPE_NM
, COALESCE(CAST(CUST_TYPE AS VARCHAR(255)),'') AS CUST_TYPE
, COALESCE(CAST(SEGMENT AS VARCHAR(255)),'') AS SEGMENT
, COALESCE(CAST(AOU_DAY AS VARCHAR(255)),'') AS AOU_DAY
, COALESCE(CAST(TO_CHAR(ARPU,'FM9999999999.999990') AS VARCHAR(255)),'') AS ARPU
, COALESCE(CAST(ARPU_STRT_DT AS VARCHAR(255)),'') AS ARPU_STRT_DT
, COALESCE(CAST(ARPU_END_DT AS VARCHAR(255)),'') AS ARPU_END_DT
, COALESCE(CAST(SEG_START_DT AS VARCHAR(255)),'') AS SEG_START_DT
, COALESCE(CAST(SEG_END_DT AS VARCHAR(255)),'') AS SEG_END_DT
, COALESCE(CAST(VIP_FLAG AS VARCHAR(255)),'') AS VIP_FLAG
, COALESCE(CAST(MNUL_ADD_FLAG AS VARCHAR(255)),'') AS MNUL_ADD_FLAG
--, COALESCE(CAST((CASE WHEN CHNG_LEAD_FLAG = 'Y' THEN 'Change Lead/Package' ELSE REMARK END) AS VARCHAR(255)),'') AS REMARK
, COALESCE(CAST(REMARK AS VARCHAR(255)),'') AS REMARK
, COALESCE(CAST(COMP_SHRT_NM AS VARCHAR(255)),'') AS COMP_SHRT_NM
--, COALESCE(CAST(SMS_LANG AS VARCHAR(255)),'') AS SMS_LANG
, COALESCE(CAST(PKG_CD  AS VARCHAR(255)),'') AS PKG_CD
FROM ${TGTVWDB}.MNTH_DTAC_RWRD_DOWNGRD
WHERE MNTH_ID = ${G_MNTH} 
;"


# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

OutFilePath=${EXPORT_PATH}/
OutFileName=${FileName}
