#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Export_LINEUSSD.sh
# AUTHOR           : Khachornpop W.
# CREATED DATE     : 2018-06-19
##################################################################################################
# CHANGED REVISION
# 2018-07-24 Khachornpop W. : Add CAST(CHARGED_DTTM AS DATE) = DATE'${BUSINESSDATE}'
##################################################################################################
#PDUVREDW --- ${TGTVDB}
#PDUVRCMN --- ${TODSDB}
#PDUVROLP --- ${OLPDB}
#PDUUVRMN --- ${TMPDB}
##################################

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

# ================================================================================== #
# Export Path Name: /DEV/EDW/OUTPUT/ESRVC                                            #
# Export File Name: YYYYMMDD_LINEUSSD_Detail.txt                                     #
# ================================================================================== #

ExpQry="
    SELECT COALESCE(TRIM(DTPVTB.SECUREACCESS('AlphaNumeric',MSISDNNUMBER)),'')
        ,COALESCE(TRIM(CPID),'')
        ,COALESCE(TRIM(SERVICEID),'')
        ,COALESCE(to_char(CHARGED_DTTM::TIMESTAMP(0),'YYYYMMDDHHMISS' ),'')
        ,COALESCE(TRIM(TRANSACTIONID),'')
        ,COALESCE(TRIM(CAST(ACTUALCHARGE AS DECIMAL(18,2))::VARCHAR(30)),'')
    FROM ${TGTVDB}.OB_LINEUSSD_DETAIL
    WHERE (CAST(REC_START_DT AS DATE) = DATE'${BUSINESSDATE}'
            AND CAST(CHARGED_DTTM AS DATE) <= DATE'${BUSINESSDATE}' )
            OR CAST(CHARGED_DTTM AS DATE) = DATE'${BUSINESSDATE}'
    ;
"
#==========================================================#
# Call FastExport Mode for Export data from Teradata table #
#==========================================================#
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
DATAROWS=${ACTIVITY_COUNT}
if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 8
fi


# ================================================================================== #
# Export Path Name: /DEV/EDW/OUTPUT/ESRVC                                            #
# Export File Name: YYYYMMDD_LINEUSSD_Detail.sync                                     #
# ================================================================================== #
YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
YYYYMM="${YYYY}${MM}"
YYYYMMDD="${YYYY}${MM}${DD}"

FILE_NAME=$(basename ${EXPORT_FILE_NAME})
ExpQry="
    SELECT '${FILE_NAME}'
        ,TRIM(COUNT(*)::VARCHAR(30))
    FROM ${TGTVDB}.OB_LINEUSSD_DETAIL
    WHERE ( CAST(REC_START_DT AS DATE) = DATE'${BUSINESSDATE}'
    AND CAST(CHARGED_DTTM AS DATE) <= DATE'${BUSINESSDATE}' )
    OR CAST(CHARGED_DTTM AS DATE) = DATE'${BUSINESSDATE}'
    ;
"
syncfile=$(echo "${EXPORT_FILE_NAME}" | awk -F'.' '{print $1}')

#==========================================================#
# Call FastExport Mode for Export data from Teradata table #
#==========================================================#
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${syncfile}.sync" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=$( expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )
if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 8
fi

ACTIVITY_COUNT=${DATAROWS}