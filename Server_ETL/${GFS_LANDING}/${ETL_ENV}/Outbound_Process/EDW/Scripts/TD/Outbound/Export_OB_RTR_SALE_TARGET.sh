#!/bin/ksh
#=================================================================================================
# Script Name        : Export_RTR_SALE_TARGET.sh
# Description        : 
# Script Author      : Krailas S.
# Created Date       : 2022-07-25
#-------------------------------------------------------------------------------------------------
# Change Log History : 
# Changed By       Date <YYYY-MM-DD>  Descriptions
# Krailas S.       2022-07-25         Initial Version
#=================================================================================================

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

Usage()
{
  echo "usage: ${PROGNAME} [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]"
}



LogTemp="${OutboundLogPath}/LOG_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/File_${PROCESS_NAME}.temp"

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

PathName=$(dirname "${EXPORT_FILE_NAME}")
CP_PATH_NAME=${PathName}
FileTempB=${CP_PATH_NAME}/List_Log_File_Name.temp
FileTempA=${CP_PATH_NAME}/List_File_Name.temp


BD_Year=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_Month=`echo ${BUSINESS_DATE} | cut -c6-7`
BD_Day=`echo ${BUSINESS_DATE} | cut -c9-10`
FullFileName=""
iFullLogName=${LOG_FILE_EXPORT}
Output_path=$(dirname "${EXPORT_FILE_NAME}")
Output_target_period=${EXPORT_FILE_NAME}.temp

if [ ${BD_Day} -eq 25 ]
then
    period_BD=$(date -d "${BUSINESS_DATE} + 1 month" +'%Y%m%d')
    period_BD=$(date -d "${period_BD} - 24 days" +'%Y%m%d')
	
else
    period_BD=$(date -d "${BUSINESS_DATE} + 6 days" +'%Y%m%d')
fi

period_Year=`echo ${period_BD} | cut -c1-4`
period_Month=`echo ${period_BD} | cut -c5-6`
period_Day=`echo ${period_BD} | cut -c7-8`

ExpQry=`echo "
SELECT target_period FROM DTPVTA_MN.MN_MODEL_RTR_TARGET where period_id = ${period_Year}${period_Month}${period_Day} GROUP BY 1 ORDER BY 1;
"`
# ======================================================== #
# Call FastExport Mode for Export data from vertica table  #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${Output_target_period}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?

if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

rm -f ${Output_ctl}

DAY_SEQ=0
#export output file by day
while read xLine 
do
    target_period=$(echo "${xLine}" | awk -F"|" '{print $1}')
    DAY_SEQ=`expr ${DAY_SEQ} + 1`
    File_name="rtr_sale_target_${BD_Year}${BD_Month}${BD_Day}"
    Output_file=${Output_path}/${File_name}_${DAY_SEQ}.csv
    Output_ctl=${Output_path}/${File_name}.ctl
    header_file="period_id|rtr_cd|rtr_nm|KPI|target_period|target_daily|growth|effective_date|expire_date|created_date"

    ExpQry=`echo "

    SELECT
          period_id||'|'||rtr_cd||'|'||rtr_nm||'|'||KPI||'|'||target_period||'|'||target_daily||'|'||growth||'|'||effective_date||'|'||expire_date||'|'||created_date AS TxT
    FROM DTPVTA_MN.MN_MODEL_RTR_TARGET
    WHERE target_period = ${target_period};
    "`

#-- Export File --#
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${Output_file}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

#===========================================================#
    #                   Copy File                               #
    #   Export Path Name: /${TDENV}/EDW/OUTPUT/CMP/             #
    #===========================================================#
    #  CP_PATH_NAME=${TDENV}/EDW/OUTPUT/CMP
     
     CP_FILE_NAME=${Output_file}
     #cp  ${FullFileName}.tmp ${CP_PATH_NAME}${CP_FILE_NAME}
     #rm -f ${FullFileName}*.tmp

    if [ $? -ne 0 ]
    then
       iecho "ERR: Copy file ${FullFileName}.tmp to ${CP_PATH_NAME}${CP_FILE_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
    fi
	
	

    echo ${Output_file} >> ${FileTempA}
    chmod 775 ${Output_file}

#===========================================================#
#   Convert File                                            #
#===========================================================#
     iconv -f iso-8859-11 -sc -t utf-8 ${Output_file} > ${Output_file}.conv
     if [ $? -ne 0 ]
     then
       iecho "ERR: Convert file ${Output_file} to UTF8 failed" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
     else
       mv ${Output_file}.conv ${Output_file} 
     fi

    FullFileName="${FullFileName} ${Output_file}"
	Count_file_total=`wc -l ${Output_path}/${File_name}_${DAY_SEQ}.csv |awk -F' ' '{print $1}'`
	echo "${File_name}_${DAY_SEQ}.csv|${Count_file_total}">> ${Output_ctl}
    
	
	
	
done < ${Output_target_period}

chmod 775 ${Output_ctl}
    
    echo ${Output_ctl} >> ${FileTempB}

rm -f ${Output_target_period}

#FullFileName="${FullFileName} ${Output_ctl}"
#iLogPathName="${Output_ctl}"

ACTIVITY_COUNT=${TOTAL_ROWS}
FullFileName=`cat ${FileTempA} ${FileTempB} | awk '{print $1}'|sort -u`
iFullLogName=`cat ${FileTempB} | awk '{print $1}'|sort -u`

rm -f ${FileTempA} ${FileTempB}

