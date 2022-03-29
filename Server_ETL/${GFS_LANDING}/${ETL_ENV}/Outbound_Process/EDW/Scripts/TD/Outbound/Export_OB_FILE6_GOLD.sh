#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_FILE6_GOLD_M
# AUTHOR       : Weerapat N.
# CREATED DATE : 2013-12-19
# USAGE        : Export_OB_FILE6_GOLD.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
# CHANGE REVISION
# 2015-07-16   : Paradee L.       - Remove step copy file to nassaf03 (TGT_PATH)
# 2017-06-05   : Sunisa N.        - Q101377: Modify segment name from High Value to Gold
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
  FileTempDel="${OutboundLogPath}/Outbound_Check_PurgeFile2Mnth.tmp"
  LogFileTempDel="${OutboundLogPath}/Outbound_Check_PurgeFile2Mnth.log"

  ### 6 months
  . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT TO_CHAR(ADD_MONTHS(GREG_DT_DT,-6),'YYYYMM')AS '' FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_DT_DT = DATE'${BUSINESSDATE}'+1;" -ef "${FileTempDel}" -lf "${LogFileTempDel}"

  NORMAL_MNTH=`cat ${FileTempDel} | awk '{print $1}'`

  DEL_NORMAL_PATH=`echo "${E_PATH}"| sed -e "s/${G_MNTH}/${NORMAL_MNTH}/g"`

 # rm -f ${FileTempDel}

 # rm -rf ${DEL_NORMAL_PATH}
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

### show variable
echo ">>>OutboundLogPath:  ${OutboundLogPath}"
echo ">>>MasterBteq:  ${MasterBteq}"
echo ">>>FileTempA:  ${FileTempA}"
echo ">>>E_PATH: $(dirname "${EXPORT_FILE_NAME}")"
echo ">>>EXPORT_PATH: ${E_PATH}"

FileTempA="${OutboundLogPath}/Outbound_Check_GetMnth.tmp"
LogFileTempA="${OutboundLogPath}/Outbound_Check_GetMnth.log"

. ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT (GREG_MTH_ID)AS '' FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_DT_DT = DATE'${BUSINESSDATE}'+1;" -ef "${FileTempA}" -lf "${LogFileTempA}"

CURR_MNTH=`cat ${FileTempA} | awk '{print $1}'`

#rm -f ${FileTempA}

#EXPORT_PATH=$(dirname "${EXPORT_FILE_NAME}") | sed s/${G_MNTH}/${CURR_MNTH}/g
EXPORT_PATH="$(dirname ${EXPORT_FILE_NAME})"
#EXPORT_PATH=`echo "${E_PATH}"| sed -e "s/${G_MNTH}/${CURR_MNTH}/g"`
#TGT_PATH=`echo "${TrgtPath}" | sed -e "s/YYYYMM/${CURR_MNTH}/g"`

FileName=`echo $(basename "${EXPORT_FILE_NAME}")|sed -e "s/${G_MNTH}/${CURR_MNTH}/g"`

CheckValidPath "${EXPORT_PATH}"
#CheckValidPath "${TGT_PATH}"

if [ ! -e "${EXPORT_PATH}" ]; then
  mkdir "${EXPORT_PATH}"
fi

#if [ ! -e "${TGT_PATH}" ]; then
#  mkdir "${TGT_PATH}"
#fi

FullFileName="${EXPORT_PATH}/${FileName}"

## Purge file
Purge_Mnthly

ExpQry="
SELECT
COALESCE(CAST( CUST_NUMB AS VARCHAR(20)),'')
,COALESCE(CAST(TRIM(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB)) AS VARCHAR(20)),'')
,COALESCE(CAST(TRIM(ACCT_TYPE) AS VARCHAR(20)),'')
,COALESCE(
    CAST(TRIM(CASE WHEN CUST_TYPE = 'CORP-SME'  THEN 'Corporate/SME'
                    WHEN CUST_TYPE = 'INDI' THEN 'Individual'
               ELSE CUST_TYPE END
          )AS VARCHAR(50)),'')
FROM  ${TGTVDB}.MNTH_DTAC_RWRD

/*WHERE TRIM(SEGMENT)='High Value'*/
WHERE TRIM(SEGMENT)='Gold'
AND MNTH_ID =${G_MNTH} ;"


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

#cp ${FullFileName} ${TGT_PATH}
#if [ $? -ne 0 ]
#then
#  iecho "ERR: Replicate file to ${TGT_PATH} Fail" | tee -a ${LOGFILE}
#  return 9
#else
#  iecho "INF: Replicate file to ${TGT_PATH} Successful" | tee -a ${LOGFILE}
#fi

