#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : Run Outbound for Campaign
# AUTHOR           : Khachornpop W.
# CREATED DATE     : 2015-11-18
##################################################################################################
# CHANGED REVISION
#   2018-03-21       Maytavee J.    :     Modify condition Split file 1 million line per file for convert character set to UTF-8
##################################################################################################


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
# Export Path Name: /PROD/EDW/OUTPUT/OUTBOUND/CALLCENTER/                            #
# Export File Name: OMR_CampaignHistory_Master_YYYYMMDDhhmmss.dat                     #
# ================================================================================== #
YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
YYYYMMDDHHMMSS="${YYYY}${MM}${DD}235959"
EXPORT_FILE_NAME=${PathName}OMR_CampaignHistory_Master_${YYYYMMDDHHMMSS}.dat
FullFileName=${EXPORT_FILE_NAME}
EXPORT_SYNCFILE_NAME=${PathName}OMR_CampaignHistory_Master_${YYYYMMDDHHMMSS}.sync

#OutFileName=SMS_DAT_SAVING_${YYYYMMDD}_1000.log

ExpQry="
    SELECT CAST(CMPGN_CD AS VARCHAR(255))
    ,CAST(REPLACE(REPLACE(REPLACE(REPLACE(CMPGN_NM,'\',' '),'{',' '),'}',' ' ),'\"','') AS VARCHAR(255)) CMPGN_NM
    ,CAST(REPLACE(REPLACE(REPLACE(REPLACE(CMPGN_SUB_TYPE,'\',' '),'{',' '),'}',' ' ),'\"','') AS VARCHAR(255)) CMPGN_SUB_TYPE
    ,CAST(REPLACE(REPLACE(REPLACE(REPLACE(CMPGN_OBJT,'\',' '),'{',' '),'}',' ' ),'\"','') AS VARCHAR(255)) CMPGN_OBJT
    ,TO_CHAR(CMPGN_START_DT, 'YYYYMMDDHHMISS')  CMPGN_START_DT
    ,TO_CHAR(CMPGN_END_DT, 'YYYYMMDDHHMISS')  CMPGN_END_DT
FROM ${TGTVDB}.CMPGN_INFO ;
;
"

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}.tmp" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi


# ======================================================== #
#####  Split file 1 million line per file #####
# ======================================================== #
FILE_SUFFIX=1
NUMBER_OF_LINES=1000000

OutFilePath=`dirname ${EXPORT_FILE_NAME}.tmp`"/"

cd ${OutFilePath}
FileName=`basename ${EXPORT_FILE_NAME}.tmp`
  
SOURCE_FILE=$(echo ${FileName}|cut -d . -f1)

mv ${FileName} ${EXPORT_FILE_NAME}
# rm -f ${SOURCE_FILE}_*
 
# split -l ${NUMBER_OF_LINES} ${OutFilePath}${FileName} ${SOURCE_FILE}_
 
# ls ${OutFilePath}${SOURCE_FILE}*|while read filename
# do
# #echo "${filename}"
# 	# ============ =========================================== #
# 	# Convert character set to UTF-8 #                         #
# 	# ======================================================== #
# 	if [ ${FILE_SUFFIX} -eq 1 ]
# 	then
# 		iconv -f TIS-620 -t UTF-8 ${filename} > ${EXPORT_FILE_NAME}
#         else
# 		iconv -f TIS-620 -t UTF-8 ${filename} >> ${EXPORT_FILE_NAME}
# 	fi

#        let FILE_SUFFIX=${FILE_SUFFIX}+1
# done
 
# rm -f ${SOURCE_FILE}_*

# ======================================================== #
# Convert character set to UTF-8 #                         #
# ======================================================== #
#iconv -f TIS-620 -t UTF-8 ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}

if [ $? -ne 0 ]
then
   iecho "ERR: Convert file ${EXPORT_FILE_NAME}.tmp to ${EXPORT_FILE_NAME} failed" | tee -a ${LOGFILE}
   rm -f ${EXPORT_FILE_NAME}.tmp
else
   rm -f ${EXPORT_FILE_NAME}.tmp
   echo "OMR_CampaignHistory_Master_${YYYYMMDDHHMMSS}.dat|${TOTAL_ROWS}" > ${EXPORT_SYNCFILE_NAME}
fi

FullFileName="${FullFileName} ${EXPORT_SYNCFILE_NAME}"
#iFullLogName=${EXPORT_SYNCFILE_NAME}

