#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_FILE3_INDY_PO_M
# AUTHOR       : Weerapat L.
# CREATED DATE : 2013-12-19
# USAGE        : Export_OB_FILE3_INDY_PO.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
# CHANGE REVISION
# 2015-07-16   : Paradee L.       - Remove step copy file to nassaf03 (TGT_PATH)
# 2016-03-11   : Paradee L.       - Q97281: Remove condition checking previous segment
# 2017-06-05   : Sunisa N.        - Q101377: Modify segment name from Premium to Blue Member
# 2019-10-22   : Watcharin Ko.    - Q109301 : Modify segment name from  Blue Member to Platinum Blue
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

  #rm -f ${FileTempDel}

  #rm -rf ${DEL_NORMAL_PATH}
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
#E_PATH="$(dirname ${EXPORT_FILE_NAME})"
#EXPORT_PATH=`echo "${E_PATH}"| sed -e "s/${G_MNTH}/${CURR_MNTH}/g"`
EXPORT_PATH="$(dirname ${EXPORT_FILE_NAME})"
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
COALESCE(CAST( CURR_RWRD.CUST_NUMB AS VARCHAR(20)),'')
,COALESCE(CAST(TRIM(DTPVTB.SECUREACCESS('AlphaNumeric',CURR_RWRD.SUBR_NUMB)) AS VARCHAR(20)),'')
,COALESCE(CAST(TRIM(CURR_RWRD.ACCT_TYPE) AS VARCHAR(20)),'')
,COALESCE(CAST(TRIM(CURR_RWRD.SBSCRPN_TITLE_NM) AS VARCHAR(100)),'')
,COALESCE(CAST(TRIM(DTPVTB.SECUREACCESS('Unicode',CURR_RWRD.SBSCRPN_FIRST_NM)) AS VARCHAR(200)),'')
,COALESCE(CAST(TRIM(DTPVTB.SECUREACCESS('Unicode',CURR_RWRD.SBSCRPN_LAST_NM)) AS VARCHAR(200)),'')
--G-ABLE Change 20210111 : VARCHAR(255) VARCHAR(300)
,COALESCE(CAST(TRIM(DTPVTB.SECUREACCESS('Unicode',CURR_RWRD.ADDR)) AS VARCHAR(300)),'')
,COALESCE(CAST(TRIM(CURR_RWRD.PROVNC_NM) AS VARCHAR(100)),'')
,COALESCE(CAST(TRIM(CURR_RWRD.PSTL_CD) AS VARCHAR(20)),'')
,COALESCE(CAST(CURR_RWRD.AOU_DAY  AS VARCHAR(20)),'')
,COALESCE(CAST(CURR_RWRD.ARPU AS VARCHAR(20)),'')
FROM  ${TGTVDB}.MNTH_DTAC_RWRD AS CURR_RWRD
/*
INNER JOIN ${TGTVDB}.MNTH_DTAC_RWRD AS PREV_RWRD
ON CURR_RWRD.SUBR_ID = PREV_RWRD.SUBR_ID
AND PREV_RWRD.MNTH_ID =CAST(TO_CHAR((ADD_MONTHS(TO_DATE('${G_MNTH}'::CHAR(6),'YYYYMM'),-1)),'YYYYMM') AS INTEGER)

WHERE TRIM(CURR_RWRD.SEGMENT) = 'Premium'
*/
--WHERE TRIM(CURR_RWRD.SEGMENT) = 'Blue Member'
WHERE TRIM(CURR_RWRD.SEGMENT)    IN ('Blue Member','Platinum Blue')
AND CURR_RWRD.CUST_TYPE  = 'INDI' 
AND CURR_RWRD.ACCT_TYPE = 'Postpaid'
AND CURR_RWRD.MNTH_ID=${G_MNTH}
/*
AND (CASE WHEN CURR_RWRD.SEGMENT = 'Normal' THEN 1
                WHEN CURR_RWRD.SEGMENT = 'High Value' THEN 2
                WHEN CURR_RWRD.SEGMENT = 'Premium' THEN 3
     END) >
    (CASE WHEN PREV_RWRD.SEGMENT = 'Normal' THEN 1
                WHEN PREV_RWRD.SEGMENT = 'High Value' THEN 2
                WHEN PREV_RWRD.SEGMENT = 'Premium' THEN 3
     END)
*/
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

#cp ${FullFileName} ${TGT_PATH}
#if [ $? -ne 0 ]
#then
#  iecho "ERR: Replicate file to ${TGT_PATH} Fail" | tee -a ${LOGFILE}
#  return 9
#else
#  iecho "INF: Replicate file to ${TGT_PATH} Successful" | tee -a ${LOGFILE}
#fi
