#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_POP_QLTY_SBSCRPN_D
# AUTHOR       : PAWITRA N.
# CREATED DATE : 2014-02-11
# USAGE        : Export_OB_POP_QLTY_SBSCRPN.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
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
 COALESCE(CAST( DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB) AS VARCHAR(255)),'')  
,COALESCE(CAST( CUST_NUMB AS VARCHAR(255)),'')  
,COALESCE(CAST( CARD_NUMB AS VARCHAR(255)),'')  
,COALESCE(CAST(COMP_CD AS VARCHAR(255)),'')  
,COALESCE(TO_CHAR(FRST_SWON_DT,'YYYY-MM-DD'),'') 
,COALESCE(TO_CHAR(SWON_DT,'YYYY-MM-DD'),'') 
, COALESCE(CAST(SWON_RSN_CD AS VARCHAR(255)),'')  
,COALESCE(CAST(SWON_RSN_DESC AS VARCHAR(255)),'')  
,COALESCE(CAST(SUBR_STAT_NM AS VARCHAR(255)),'')  
,COALESCE(CAST( LAST_SSPND_CD  AS VARCHAR(255)),'')  
,COALESCE(CAST( LAST_SSPND_DESC AS VARCHAR(255)),'')  
,COALESCE(TO_CHAR(LAST_SSPND_DT,'YYYY-MM-DD'),'') 
,COALESCE(CAST(SWOF_RSN_CD  AS VARCHAR(255)),'')  
,COALESCE(CAST(SWOF_RSN_DESC AS VARCHAR(255)),'')  
,COALESCE(TO_CHAR(SWOF_DT,'YYYY-MM-DD'),'') 
,COALESCE(TO_CHAR(FRST_INV_AMNT::DECIMAL(18,2)),'')
,COALESCE(CAST(FRST_INV_PERD AS VARCHAR(255)),'')  
,COALESCE(TO_CHAR(SCND_INV_AMNT::DECIMAL(18,2)),'')
,COALESCE(CAST(SCND_INV_PERD AS VARCHAR(255)),'')  
,COALESCE(TO_CHAR(THIRD_INV_AMNT::DECIMAL(18,2)),'')
,COALESCE(CAST(THIRD_INV_PERD AS VARCHAR(255)),'')  
,COALESCE(TO_CHAR(FRST_PMT_AMNT::DECIMAL(18,2)),'')
,COALESCE(TO_CHAR(SCND_PMT_AMNT::DECIMAL(18,2)),'')
,COALESCE(TO_CHAR(THIRD_PMT_AMNT::DECIMAL(18,2)),'')
,COALESCE(TO_CHAR(ALL_PMT_AMNT::DECIMAL(20,2)),'')
,COALESCE(TO_CHAR(TRAN_DATE,'YYYY-MM-DD'),'') 
,COALESCE(CAST(CUST_TYPE AS VARCHAR(255)),'')  
,COALESCE(TO_CHAR(FRST_INV_DATE,'YYYY-MM-DD'),'') 
,COALESCE(TO_CHAR(SCND_INV_DATE,'YYYY-MM-DD'),'') 
,COALESCE(TO_CHAR(THIRD_INV_DATE,'YYYY-MM-DD'),'') 
,COALESCE(CAST(DTN_CUST_NUMB AS VARCHAR(255)),'')  

FROM ${TGTVDB}.OB_POP_QLTY_SBSCRPN
WHERE CAST(TRAN_DATE AS DATE) = DATE'${BUSINESSDATE}'
OR  CAST(UPDT_DATE AS DATE)  = DATE'${BUSINESSDATE}'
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
