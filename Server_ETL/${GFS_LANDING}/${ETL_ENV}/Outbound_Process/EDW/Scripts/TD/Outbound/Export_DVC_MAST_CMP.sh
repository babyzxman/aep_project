#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_DVC_MAST_CMP_D
# AUTHOR       : PARADEE L.
# CREATED DATE : 2015-02-23
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#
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

# ==================================================================== #
# Replace CURRDATE with current date                                   #
# Export File Name: EDWSiftDeviceRef_YYYYMMDD.csv                      #
# ==================================================================== #

CMPDB=`Func_Get_Database_Name "cmpse" "VIEWDB"`
CurrDate=`date +%Y%m%d`
FullFileName=`echo "${EXPORT_FILE_NAME}" | sed 's/CURRDATE/'${CurrDate}'/g'`

ExpQry=`echo "
SELECT COALESCE(CAST(IMEI_RNG AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DVC_NM AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DVC_BRAND AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DVC_MODEL AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DVC_TYPE AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DVC_GRP AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DVC_CLASS AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DVC_OS AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DVC_GRPS_CAPABLE AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DVC_3G_850_CAPABLE AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DVC_3G_2100_CAPABLE AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DVC_4G_2100_CAPABLE AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DVC_WIFI_CAPABLE AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DVC_MMS_CAPABLE AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DVC_PRICE_RNG AS VARCHAR(255)),'')
FROM ${CMPDB}.DIM_DVC
ORDER BY IMEI_RNG ;
"`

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

OutFileName=`basename "${FullFileName}"`

return 0

