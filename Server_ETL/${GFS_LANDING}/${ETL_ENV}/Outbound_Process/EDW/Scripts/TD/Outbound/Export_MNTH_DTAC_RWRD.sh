	#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_MNTH_DTAC_RWRD_M
# AUTHOR       : Weerapat L.
# CREATED DATE : 2015-02-13
# USAGE        : Export_MNTH_DTAC_RWRD.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
# Change Log   :
# 2016-08-22   : Sunisa N.  - Add field ARPU_3MNTH ,SMS_LANG 
# 2017-06-30   : Sunisa N.  - Change source of field REMARK
# 2016-07-24   : Sunisa N.  - Add field PACK_CD
# 2018-04-25   : Paradee L. - Remove step of DNA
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

  DNA_MNTH=`cat ${FileTempDel} | awk '{print $1}'`
  NORMAL_MNTH=`cat ${FileTempDel} | awk '{print $2}'`

  DEL_NORMAL_PATH=`echo "${E_PATH}"| sed -e "s/${G_MNTH}/${NORMAL_MNTH}/g"`
#  DEL_DNA_PATH=`echo "${TrgtPath}" | sed -e "s/YYYYMM/${DNA_MNTH}/g"`

  rm -f ${FileTempDel}

  rm -rf ${DEL_NORMAL_PATH}
  if [ $? -ne 0 ]
  then
    iecho "WRN: Purge file on ${DEL_NORMAL_PATH} failed" | tee -a ${LOGFILE}
  fi

#  rm -rf ${DEL_DNA_PATH}
#  if [ $? -ne 0 ]
#  then
#    iecho "WRN: Purge file on ${DEL_DNA_PATH} failed" | tee -a ${LOGFILE}
#  fi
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
#CheckValidPath "${DNA_PATH}"

if [ ! -e "${EXPORT_PATH}" ]; then
  mkdir "${EXPORT_PATH}"
fi

#if [ ! -e "${DNA_PATH}/LOG" ]; then
#  mkdir -p "${DNA_PATH}/LOG"
#fi

FullFileName="${EXPORT_PATH}/${FileName}"

## Purge file on DNA Path and Normal Path
Purge_Mnthly

ExpQry="
SELECT 
     COALESCE(CAST(CUST_NUMB AS VARCHAR(20)),'')
    ,COALESCE(CAST(TRIM(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB)) AS VARCHAR(20)),'')
    ,COALESCE(CAST(TRIM(ACCT_TYPE) AS VARCHAR(20)),'')
    ,COALESCE(
    CAST(TRIM(CASE WHEN CUST_TYPE = 'CORP-SME'  THEN 'Corporate/SME'
                   WHEN CUST_TYPE = 'INDI' THEN 'Individual' 
               ELSE CUST_TYPE END
          )AS VARCHAR(50)),'')
    ,COALESCE(CAST(TRIM(SEGMENT)AS VARCHAR(20)),'')
    ,COALESCE(CAST(AOU_DAY AS VARCHAR(20)),'')
    ,COALESCE(CAST(TO_CHAR(ARPU,'FM9999999999.999990') AS VARCHAR(20)),'')
    ,COALESCE(CAST(ARPU_STRT_DT AS VARCHAR(30)),'')
    ,COALESCE(CAST(ARPU_END_DT AS VARCHAR(30)),'')
    ,COALESCE(CAST(SEG_START_DT AS VARCHAR(30)),'')
    ,COALESCE(CAST(SEG_END_DT AS VARCHAR(30)),'')
    ,COALESCE(CAST(TO_CHAR(ARPU_3MNTH,'FM999999999.999990') AS VARCHAR(20)),'')
    ,CAST ('' AS VARCHAR(1)) 
    ,CAST ('' AS VARCHAR(1)) 
    ,COALESCE(CAST(REMARK AS VARCHAR(50)),'')
    ,COALESCE(CAST(CASE WHEN COMP_CD=10 THEN 'dtac' ELSE 'DTN' END AS VARCHAR(10)),'')
    ,COALESCE(CAST(SMS_LANG AS VARCHAR(4)),'') 
    ,COALESCE(CAST(PACK_CD AS VARCHAR(8)),'') 
FROM  ${TGTVDB}.MNTH_DTAC_RWRD
WHERE MNTH_ID=${G_MNTH} ;"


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

#cp ${FullFileName} ${DNA_PATH}
#if [ $? -ne 0 ]
#then
#  iecho "ERR: Replicate file to ${DNA_PATH} Fail" | tee -a ${LOGFILE}
#  return 9
#else
#  iecho "INF: Replicate file to ${DNA_PATH} Successful" | tee -a ${LOGFILE}
#
#  CURRDTTM=`date +%Y%m%d%H%M%S`
#  iROW=`wc -l ${DNA_PATH}/${FileName} |awk '{print$1}'`
#  iBYTE=`ls -l ${DNA_PATH}/${FileName} |awk '{f=f+$5} END {printf"%30.0f",f}' | awk '{print $1}'`
#
#  echo "${CURRDTTM} ${PROCESS_NAME} ==> ${iBYTE} bytes Unloaded ${iROW} Records" > ${DNA_PATH}/LOG/${DNALogFileName}
#
#  iecho "INF: See Export Log File for DNA (${DNA_PATH}/LOG/${DNALogFileName})" | tee -a ${LOGFILE}
#fi
