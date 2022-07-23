#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Export_OB_CMP_POST_CMPGN_PROF.sh
# DESCRIPTION      : Run Outbound for Campaign
# AUTHOR           : Maytavee J.
# CREATED DATE     : 2022-02-01
##################################################################################################
# CHANGED REVISION
##################################################################################################
#PDUVREDW --- ${TGTVDB}
#PDUVRCMN --- ${TODSDB}
#PDUVROLP --- ${OLPDB}
#PDUVRMN --- ${TMPDB}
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
  LOG_FILE_EXPORT1=`echo "${LOG_FILE_EXPORT}.tmp"`
else
  Usage
  return 9
fi

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

# ================================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/CMP/                                            #
# Export File Name: CMP_PRP_CMPGN_PROF_YYYYMMDD_[00-09].txt                         #
# ================================================================================== #
YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
YYYYMM="${YYYY}${MM}"
YYYYMMDD="${YYYY}${MM}${DD}"

FullFileName=""
outtmpcheck=${LOG_FILE_EXPORT}_tmp_check.$RANDOM.tmp

# Check Source Table ready
CHCKQRY=$(echo "SELECT SUBR_NUMB
FROM ${ODSVRDB}.DWR_CCB_CS_SUBR_BLOC
WHERE BUSINESS_DATE = '${BUSINESSDATE}'
LIMIT 1
;
");

#vsql -qtc "${CHCKQRY}" -o "${outtmpcheck}"

#OUTPUTCHK=$(cat ${outtmpcheck} | awk '{print $1}')
#rm -f ${outtmpcheck}

#if [ "${OUTPUTCHK}" == "" ]
#then
#    echo "Not found data on ${DB_AGG}.OB_PTRO_CMP_PRP_SUBR_PROF, Business date: ${BUSINESSDATE}" | tee -a ${LOGFILE}
#    echo "Please re-run Semantic process for this Outbound first." | tee -a ${LOGFILE}
#    exit 4
#fi

    HHMMSS=$(date +'%H%M%S')
    EXPORT_FILE_NAME=$(echo "${EXPORT_FILE_NAME}" | sed s/HHMMSS/${HHMMSS}/g)
    FullFileName="${FullFileName} ${EXPORT_FILE_NAME}"
    #EXPORT_CTRL_FILE_NAME=$(echo "${EXPORT_CTRL_FILE_NAME}" | sed s/HHMMSS/${HHMMSS}/g)
    LOG_FILE_EXPORT=$(echo "${LOG_FILE_EXPORT}" | sed s/HHMMSS/${HHMMSS}/g)
    PathName=$(dirname "${EXPORT_FILE_NAME}")/

    ExpQry="
    SELECT *
    FROM (
      -- select 
      SELECT
          ROW_NUMBER() OVER (PARTITION BY SUBR_NUMB ORDER BY CRTD_DTTM ASC, CHNL_CODE ASC)  AS SEQUENCE_ID
          ,${ODSVRDB}.SECUREACCESS('Alphanumeric',SUBR_NUMB) AS SUBR_NUMB
          ,CASE WHEN CHNL_CODE = '06' THEN '02' ELSE CHNL_CODE END AS CHNL_CODE
          ,CASE WHEN CHNL_CODE = '06' THEN '06' ELSE '' END AS SRVC_CATG
          ,CASE WHEN END_DTTM IS NULL THEN 'Y' ELSE 'N' END STOP_FLG
          ,CRTD_DTTM
      FROM (
              SELECT SUBR_NUMB, CHNL_CODE, CRTD_DTTM, END_DTTM
              FROM ${ODSVRDB}.DWR_CCB_CS_SUBR_BLOC
              WHERE LAST_CHNG_DTTM::DATE BETWEEN date'${BUSINESS_DATE}'-3 AND date'${BUSINESS_DATE}'
              UNION 
              SELECT SUBR_NUMB, '111' AS CHNL_CODE, CRTD_DTTM, END_DTTM
              FROM ${ODSVRDB}.DWR_CCB_CS_SUBR_BLOC
              WHERE LAST_CHNG_DTTM::DATE BETWEEN date'${BUSINESS_DATE}'-3 AND date'${BUSINESS_DATE}'
              AND CHNL_CODE = '11'
          ) B
    LIMIT 1 OVER(PARTITION BY SUBR_NUMB , CHNL_CODE  ORDER BY CRTD_DTTM DESC)
    ) A
    ORDER BY 2,1,3; 
   "

    #==========================================================#
    # Call FastExport Mode for Export data from Teradata table #
    #==========================================================#
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"    

    RETURN_CODE=$?
    TOTAL_ROWS=$( expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )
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
     CP_PATH_NAME=${PathName}
     CP_FILE_NAME=CMP_PRP_CMPGN_PROF_${YYYYMMDD}${HHMMSS}_${FILE_NO}.csv
     #cp  ${EXPORT_FILE_NAME}.tmp ${CP_PATH_NAME}${CP_FILE_NAME}
     #rm -f ${EXPORT_FILE_NAME}*.tmp

    if [ $? -ne 0 ]
    then
       iecho "ERR: Copy file ${EXPORT_FILE_NAME}.tmp to ${CP_PATH_NAME}${CP_FILE_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
    fi

    FileTempA=${CP_PATH_NAME}List_File_Name.temp
    echo ${EXPORT_FILE_NAME} >> $FileTempA
    chmod 775 ${EXPORT_FILE_NAME}

    #===========================================================#
    #              Generate Log File                            #
    #   Export Path Name: /${TDENV}/EDW/OUTPUT/CMP/LOG/         #
    #===========================================================#
    #  CP_LOG_PATH=${TDENV}/EDW/OUTPUT/CMP/LOG
     CP_LOG_PATH=${PathName}
    #echo "CP_LOG_PATH := ${CP_LOG_PATH}"
     CP_LOG_NAME=${EXPORT_FILE_NAME%.csv}.log
     #CP_LOG_NAME=CMP_PRP_CMPGN_PROF_${YYYYMMDD}${HHMMSS}_${FILE_NO}.log
     FILE_SIZE=$(ls -l ${EXPORT_FILE_NAME} | awk '{print $5}')

     echo "$(date +'%Y%m%d%H%M%S') ${PROCESS_NAME} ==> ${FILE_SIZE:-0} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${CP_LOG_NAME}

     if [ $? -ne 0 ]
     then
       iecho "ERR: Generate log file ${CP_LOG_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export log file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
     fi

    chmod 775 ${CP_LOG_NAME}
    FileTempB=$CP_LOG_PATH/List_Log_File_Name.temp
    echo ${CP_LOG_NAME} >> $FileTempB

#SCRIPT="DROP TABLE IF EXISTS ${DB_STAGE}.VOL_CMP_POST_CMPGN_PRO CASCADE;"
#. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

#cat  ${FileTempB} >>  ${FileTempA}

ACTIVITY_COUNT=${TOTAL_ROWS}
FullFileName=`cat ${FileTempA} ${FileTempB} | awk '{print $1}'|sort -u`
iFullLogName=`cat ${FileTempB} | awk '{print $1}'|sort -u`
#echo "${FullFileName}"

rm -f ${FileTempA} ${FileTempB}

