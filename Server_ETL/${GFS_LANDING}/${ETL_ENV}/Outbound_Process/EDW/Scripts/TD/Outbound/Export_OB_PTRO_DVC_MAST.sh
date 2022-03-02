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
CurrTime=$(date +%H%M%S)
FullFileName=`echo "${EXPORT_FILE_NAME}" | sed 's/CURRDATE/'${CurrDate}'/g' | sed "s/HHMMSS/${CurrTime}/g"`

oFullLogFileName=`echo "${EXPORT_FILE_NAME%csv}log" | sed 's/CURRDATE/'${CurrDate}'/g' | sed "s/HHMMSS/${CurrTime}/g"`

ExpQry=`echo "
SELECT 'IMEI_RNG,DVC_NM,DVC_BRAND,DVC_MODEL,DVC_TYPE,DVC_GRP,DVC_CLASS,DVC_OS,DVC_GRPS_CAPABLE,DVC_3G_850_CAPABLE,DVC_3G_2100_CAPABLE,DVC_4G_2100_CAPABLE,DVC_4G_1800_CAPABLE,DVC_4G_900_CAPABLE,DVC_4G_2300_CAPABLE,DVC_4G_700_CAPABLE,DVC_5G_700_CAPABLE,DVC_WIFI_CAPABLE,DVC_MMS_CAPABLE,DVC_DISPLAY_SIZE,DVC_TOUCH_SCREEN,DVC_DUAL_SIM_CAPABLE,DVC_MEDIA_FEATURES,DVC_SIM_FORMAT';

SELECT  COALESCE(CAST(REPLACE(IMEI_RNG,'\"','') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(REGEXP_REPLACE(DVC_NM,'[\xa0c2]',' '),',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(REGEXP_REPLACE(DVC_BRAND,'[\xa0c2]',' '),',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(REGEXP_REPLACE(DVC_MODEL,'[\xa0c2]',' '),',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_TYPE,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_GRP,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_CLASS,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_OS,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_GRPS_CAPABLE,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_3G_850_CAPABLE,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_3G_2100_CAPABLE,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_4G_2100_CAPABLE,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_4G_1800_CAPABLE,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_4G_900_CAPABLE,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_4G_2300_CAPABLE,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_4G_700_CAPABLE,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_5G_700_CAPABLE,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_WIFI_CAPABLE,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_MMS_CAPABLE,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_DISPLAY_SIZE,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_TOUCH_SCREEN,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_DUAL_SIM_CAPABLE,',','|') AS VARCHAR(128)),'')||','||
 COALESCE(CAST(REPLACE(DVC_MEDIA_FEATURES,',','|') AS VARCHAR(128)),'')||','||
 --COALESCE(CAST(REPLACE(DVC_SIM_FORMAT,'|',',') AS VARCHAR(128)),'')
 COALESCE(CAST(REPLACE(REGEXP_REPLACE(DVC_SIM_FORMAT,'(.*),', '\1'),',','|') AS VARCHAR(128)),'') AS TXT
FROM (
SELECT *
FROM ${CMPDB}.DIM_DVC
WHERE TRIM(DVC_NM) NOT IN ('LOCAL BRAND LOCAL MODEL []', 'UNDEFINE UNDEFINE' ,'DEVICE_MAKE DEVICE_MODEL','N/A','INVALID IMEI')
AND (UPPER(DVC_BRAND)) NOT IN ('UNKNOWN')
AND (UPPER(DVC_MODEL)) NOT IN ('UNKNOWN')
AND DVC_MODEL NOT ILIKE '%TEST IMEI%'
AND LENGTH(REPLACE(IMEI_RNG,'\"','')) = 8
LIMIT 1 OVER(PARTITION BY REPLACE(IMEI_RNG,'\"','') ORDER BY BUSINESS_DATE DESC)
) A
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

#===========================================================#
#              Generate Log File                            #
#===========================================================#
FILE_SIZE=`ls -l ${FullFileName} | awk '{print $5}'`

echo "$(date +'%Y%m%d%H%M%S') ${PROCESS_NAME} ==> ${FILE_SIZE:-0} bytes Unloaded ${TOTAL_ROWS:-0} Records" > ${oFullLogFileName}

if [ $? -ne 0 ]
then
   iecho "ERR: Generate log file ${oFullLogFileName} failed" | tee -a ${LOGFILE}
   iecho "ERR: Export log file Fail" | tee -a ${LOGFILE}
   iecho "ERR: See Log File (${LOGFILE})" | tee -a ${LOGFILE}
   return 9
fi

FileTempA=${PathName}List_File_Name.temp
echo ${FullFileName} > ${FileTempA}
echo ${oFullLogFileName} >>  ${FileTempA}
OutFileName=`basename "${FullFileName}"`
FullFileName=`cat ${FileTempA} | awk '{print $1}'|sort -u`
if [ "${FileTempA}" != "" ]
then
    rm -f ${FileTempA}
fi

return 0

