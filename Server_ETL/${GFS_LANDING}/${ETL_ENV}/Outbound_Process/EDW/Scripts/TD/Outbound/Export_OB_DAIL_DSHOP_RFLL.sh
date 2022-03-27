#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_DAIL_DSHOP_RFLL_D
# AUTHOR       : PAWITRA N.
# CREATED DATE : 2013-11-26
# USAGE        : Export_OB_DAIL_DSHOP_RFLL.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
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

FullFileName=`echo "${EXPORT_FILE_NAME}"`

ExpQry=`echo "
SELECT 
COALESCE(CAST( DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMBER) AS VARCHAR(255)),'')
,COALESCE(TO_CHAR(RFLL_DT,'DD/MM/YYYY')||' 00:00:00','')
,COALESCE(CAST(LOCN_CD AS VARCHAR(255)),'')
,COALESCE(CAST(LOCN_NM AS VARCHAR(255)),'')
,COALESCE(CAST(COMP_CD AS VARCHAR(255)),'')
,COALESCE(CAST(RFLL_TYPE_CD AS VARCHAR(255)),'')
,COALESCE(CAST(RFLL_TYPE_NM AS VARCHAR(255)),'')
,COALESCE(TO_CHAR(TOTL_RFLL_AMT::DECIMAL(18,4),'FM999999999999999990.90'),'')

FROM 
${TGTVDB}.OB_DAIL_DSHOP_RFLL
WHERE CAST(RFLL_DT AS DATE) = DATE'${BUSINESSDATE}'

GROUP BY 
1,2,3,4,5,6,7,8 ;"`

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
else
  # G-Able comment because found duplicate same filename
  # unix2dos -ascii ${FullFileName} ${FullFileName}
  
  unix2dos -ascii ${FullFileName}
fi
