#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_DAIL_SIM_REPLACE_D
# AUTHOR       : PAWITRA N.
# CREATED DATE : 2013-12-19
# USAGE        : Export_OB_DAIL_SIM_REPLACE.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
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
     COALESCE(CAST( CUST_NUMB AS VARCHAR(255)),'')
     ,COALESCE(CAST( DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB) AS VARCHAR(255)),'')
     ,COALESCE(CAST( CAST(TO_CHAR(CAST(SWON_DT AS DATE ), 'yyyy-MM-dd')  AS CHAR(10)) AS VARCHAR(255)),'')
     ,COALESCE(CAST( COMP_CD AS VARCHAR(255)),'')
     ,COALESCE(CAST( TEL_TYPE AS VARCHAR(255)),'')
     ,COALESCE(CAST( LOCN_CD AS VARCHAR(255)),'')
     ,COALESCE(CAST(TO_CHAR(CAST(CAST(RPL_DT AS CHAR(20)) AS TIMESTAMP ), 'YYYY-MM-DD HH:MI:SS') AS VARCHAR(255)),'')
     ,COALESCE(CAST(RSN_CD AS VARCHAR(255)),'')
     ,COALESCE(CAST(RSN_DESC AS VARCHAR(255)),'')
     ,COALESCE(CAST(OLD_SRL_NUMB AS VARCHAR(255)),'')
     ,COALESCE(CAST(OLD_CARD_NUMB AS VARCHAR(255)),'')
     ,COALESCE(CAST(NEW_SRL_NUMB AS VARCHAR(255)),'')
     ,COALESCE(CAST(NEW_CARD_NUMB AS VARCHAR(255)),'')
FROM 
${TGTVDB}.OB_DAIL_SIM_REPLACE
WHERE CAST(RPL_DT AS DATE) = DATE'${BUSINESSDATE}'
AND SUBR_NUMB IS NOT NULL
 ;"`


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
  unix2dos -ascii ${FullFileName} ${FullFileName}
fi
