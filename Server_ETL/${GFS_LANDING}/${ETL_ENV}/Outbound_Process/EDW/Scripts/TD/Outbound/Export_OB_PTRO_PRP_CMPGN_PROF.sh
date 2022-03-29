#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Export_OB_CMP_POST_CMPGN_PROF.sh
# DESCRIPTION      : Run Outbound for Campaign
# AUTHOR           : Maytavee J.
# CREATED DATE     : 2018-05-28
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
CHCKQRY=$(echo "SELECT SUBR_ID
FROM ${DB_AGG}.OB_PTRO_CMP_PRP_SUBR_PROF
WHERE BUSINESS_DATE = '${BUSINESSDATE}'
LIMIT 1
;
");

vsql -qtc "${CHCKQRY}" -o "${outtmpcheck}"

OUTPUTCHK=$(cat ${outtmpcheck} | awk '{print $1}')
rm -f ${outtmpcheck}

if [ "${OUTPUTCHK}" == "" ]
then
    echo "Not found data on ${DB_AGG}.OB_PTRO_CMP_PRP_SUBR_PROF, Business date: ${BUSINESSDATE}" | tee -a ${LOGFILE}
    echo "Please re-run Semantic process for this Outbound first." | tee -a ${LOGFILE}
    exit 4
fi

#iecho "############################################################"
#iecho "Remove Existing Outbound file on Business Date: ${YYYYMMDD}."
# Remove existing Outbound file by BD
#ls -1 ${PathName}CMP_PRP_CMPGN_PROF_${YYYYMMDD}*.txt ${PathName}LOG/CMP_PRP_CMPGN_PROF_${YYYYMMDD}*.log |
#while read ob_file
#do
#    if [ "${ob_file}" != "" ]
#    then
#        echo "        ${ob_file}"
#        rm -f ${ob_file}
#    fi
#done

for SEQ in 1 2 3 4 5 6 7 8 9 10
do
    HHMMSS=$(date +'%H%M%S')
    FILE_NO="$(printf "%02d" ${SEQ})"
    EXPORT_FILE_NAME=$(dirname "${EXPORT_FILE_NAME}")/CMP_PRP_CMPGN_PROF_${YYYYMMDD}${HHMMSS}_${FILE_NO}.csv
    FullFileName="${FullFileName} ${EXPORT_FILE_NAME}"
    EXPORT_CTRL_FILE_NAME=$(dirname "${EXPORT_FILE_NAME}")/CMP_PRP_CMPGN_PROF_${YYYYMMDD}${HHMMSS}_${FILE_NO}.sync

#    FILE_NO="$(printf "%02d" ${SEQ})"
#    EXPORT_FILE_NAME=${PathName}CMP_PRP_CMPGN_PROF_${YYYYMMDD}_${FILE_NO}.txt
#    FullFileName="${FullFileName} ${EXPORT_FILE_NAME}"
#    EXPORT_CTRL_FILE_NAME=${PathName}CMP_PRP_CMPGN_PROF_${YYYYMMDD}_${FILE_NO}.sync

    #OutFileName=SMS_DAT_SAVING_${YYYYMMDD}_1000.log

    ExpQry="
    SELECT
    A.SUBR_ID,
    A.MSISDN,
    A.ACCT_ID,
    A.ACCT_CLASS_CD,
    A.SBSCRPN_CLASS_CD,
    A.DOB,
    A.STAT_CD,
    A.FRST_SWTCH_ON_DT,
    A.SIM_SPCL_TYPE_CD,
    A.MAIN_PKG_CD,
    A.MAIN_PKG_GRP,
    A.PREF_SMS_CNTC_LANG,
    A.BAR_SMS_FLG,
    A.BAR_PRMSG_FLG,
    A.PP_FRUAD_ID_FLG,
    A.AS_OF_DT,
    A.CMP_SWTCH_ON_DT,
    A.ARPU_AVG_3M,
    A.SIM_SPCL_TYPE,
    A.SIM_SPCL_TYPE_SEG_NM,
    A.SIM_SPCL_TYPE_SUB_SEG_NM,
    A.DATA_REV_L30D,
    A.VC_REV_L30D,
    A.ACQUISITION_ELIG_END_DT,
    A.SOS_CREDIT,
    A.CREDIT_VALIDITY_END_DT,
    A.USE_JAIDEE_SERVICE_FLG,
    A.SILENT_SCORE,
    A.AUTO_BORROW_FLAG,
    A.FREE_JAKWAN_DT,
    A.CONSENT_NONTELCO_SERVICE,
    A.ACTV_OUTG_DAY_L30D,
    A.MAX_REFILL_AMT_L60D,
    A.SLNT_2WAY_LATEST_ACTY_DT,
    A.SWEET_HEART_FLAG,
    A.BAR_NET_FLAG,
    A.IMEI,
    A.MULTI_SIM_FLAG,
    A.OUTG_ACTIVITY_DT,
    A.BAR_ISMS_FLAG,
    A.BAR_ALL_CHNL,
    A.BAR_IVR_FLAG,
    A.BAR_CALL_OUTBOUND,
    A.BAR_MMS,
    A.BAR_CORP_SMS,
    A.DTAC_APP_LAST_LOGON_DT,
    A.FIRST_USAGE_DATE,
    A.DNA_GAMER_INDEX,
    A.DNA_FREEFIRE_INDEX,
    A.COIN_AMT,
    A.RING4U_SUBSCRIPTION_DATE,
    A.DATA_USAGE_MB_45D,
    A.USAGE_REVENUE,
    A.ACQUISITION_LATEST_PKG_CD,
    A.READY_SIM_PKG_CD
    FROM ${DB_AGG}.OB_PTRO_CMP_PRP_SUBR_PROF AS A
    WHERE MOD(A.SUBR_ID::INT,10) = (${SEQ} - 1)
    AND BUSINESS_DATE = '${BUSINESSDATE}'::DATE
    ;"

    #==========================================================#
    # Call FastExport Mode for Export data from Teradata table #
    #==========================================================#
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}.tmp" -lf "${LOG_FILE_EXPORT}"    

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
     cp  ${EXPORT_FILE_NAME}.tmp ${CP_PATH_NAME}${CP_FILE_NAME}
     rm -f ${EXPORT_FILE_NAME}*.tmp
    if [ $? -ne 0 ]
    then
       iecho "ERR: Copy file ${EXPORT_FILE_NAME}.tmp to ${CP_PATH_NAME}${CP_FILE_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
     return 9
    fi

    FileTempA=${CP_PATH_NAME}List_File_Name.temp
    echo ${CP_PATH_NAME}${CP_FILE_NAME} >> $FileTempA
    chmod 775 ${CP_PATH_NAME}${CP_FILE_NAME}

    #===========================================================#
    #              Generate Log File                            #
    #   Export Path Name: /${TDENV}/EDW/OUTPUT/CMP/LOG/         #
    #===========================================================#
    #  CP_LOG_PATH=${TDENV}/EDW/OUTPUT/CMP/LOG
     CP_LOG_PATH=${PathName}
    #echo "CP_LOG_PATH := ${CP_LOG_PATH}"
    # CP_LOG_PATH=${PathName%/}
     CP_LOG_NAME=CMP_PRP_CMPGN_PROF_${YYYYMMDD}${HHMMSS}_${FILE_NO}.log
     FILE_SIZE=`ls -l ${CP_PATH_NAME}/${CP_FILE_NAME}|awk '{print $5}'`

     echo "$(date +'%Y%m%d%H%M%S') P_OB_PTRO_POST_CMPGN_PROF_${FILE_NO}_D ==> ${FILE_SIZE:-0} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${CP_LOG_PATH}/${CP_LOG_NAME}

     if [ $? -ne 0 ]
     then
       iecho "ERR: Generate log file ${CP_LOG_PATH}/${CP_LOG_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export log file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
     fi

    chmod 775  ${CP_LOG_PATH}${CP_LOG_NAME}
    FileTempB=$CP_LOG_PATH/List_Log_File_Name.temp
    echo ${CP_LOG_PATH}${CP_LOG_NAME} >> $FileTempB

done

#Drop temp table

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
#iFullLogName=`cat ${FileTempB} | awk '{print $1}'|sort -u`
echo "file OB for Register"
#echo "${FullFileName}"

rm -f ${FileTempA} ${FileTempB}

