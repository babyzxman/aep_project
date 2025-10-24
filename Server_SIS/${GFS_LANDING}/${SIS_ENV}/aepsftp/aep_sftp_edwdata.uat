#aep_sftp_edwdata.sh
#> aep_sftp_edwdata.test; vi aep_sftp_edwdata.test
##################################################################################################
#
# DESCRIPTION  : Scripts transfer data from EDW to AEP
# AUTHOR       : Khachonrpop Wongphakam
# CREATED DATE : 2020-09-16
# USAGE        : ksh aep_sftp_edwdata.sh -feed [FEEDNAME] -feedlist [FEEDLIST FILE] -bd [BUDATE] -config [OPTION:scripname.cfg] -option [OPTION_KEY:no_delete_source]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2020-09-16   Khachornpop W. : First creation
# 2020-09-28   Khachornpop W. : Add support post script, sftp option
# 2020-10-10   Khachornpop W. : Add support compare source filename on target path
# 2020-10-20   Khachornpop W. : Change ls to find to prevent error "/usr/bin/ls: Argument list too long"
#                             : Change method to keep sftp log feed complete
# 2020-11-12   Khachornpop W. : Fix issue not accept date command in DEFAULT BD configuration, ex. $(date +%Y-%m-01) -1 day
# 2020-11-24   Khachornpop W. : Add config <YYYYMM-1>
# 2020-11-24   Khachornpop W. : Add config USING_COMM_ON_TGT_ONLY support control file
# 2021-03-03   Khachornpop W. : Add config <YYYYMM+1>
# 2021-03-09   Khachornpop W. : Add config <YYYYMMDD+2>,<YYYYMMDD-2>,<YYYYMM+2>,<YYYYMM-2>
# 2021-06-14   Khachornpop W. : Fix issue sftp no delete file after size file not match
#                             : Add config USING_TEMP_FOLDER_SFTP,if set Y process will sftp data files(only) into temp folder then move to TGT_DATA_PATHNAME
##################################################################################################
umask 000 # same like chmod 777
HOME_SCRIPT=$(dirname $0)
cd ${HOME_SCRIPT}
scripname=$(basename $0)
if [ -f ${HOME_SCRIPT}/${scripname%.*}.cfg ];then
    . ${HOME_SCRIPT}/${scripname%.*}.cfg
else
    echo "ERROR : ${HOME_SCRIPT}/${scripname%.*}.cfg not found."
    exit 8
fi

##################################################################################################
# DESCRIPTION  : COMMON FUNCTION USE IN SCRIPTS
##################################################################################################

iecho()
{
    echo "$(date +[%Y-%m-%d][%H:%M:%S]): $@"
}

Usage()
{
    iecho "Usage: ksh $0 aep_scp_edwdata.sh-job [FEEDNAME] -feedlist [FEEDLIST FILE] -bd [BUDATE] -option [OPTION_KEY:no_delete_source]" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
}

process_log_start()
{
    LOGFILESTART="${FEEDNAME}|${BUDATE}|${STARTDATETIME}||STARTED||"
    echo "${LOGFILESTART}" >> ${log_allprocess}
    if [ $? -ne 0 ];then
        iecho "ERROR: Please check permission user or verify path is accessable" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        exit 8
    fi
}

process_log_update()
{
    STATUS="${1}"
    STATUS=$(echo "${STATUS}" | sed "s/\//\\\\\//g")
    ENDDATETIME=$(date +'%Y-%m-%d %H:%M:%S')
    LOGFILEEND="${FEEDNAME}|${BUDATE}|${STARTDATETIME}|${ENDDATETIME}|${STATUS:-FAILED}|${SRC_DATA_FILENAME}|${no_of_source}|${sizing_source_byte}"
    echo "${LOGFILEEND}" >> ${log_allprocess}
}

check_running_process()
{
    #This process cannot run parallel
    curr_pid=$(echo $$)
    aaa=$(ps -ef | grep ${scripname} | grep "feed" | grep -e " ${FEEDNAME_INPUT} " -e " ${FEEDNAME_INPUT}$" | grep -v " ${curr_pid} " | wc -l)
    if [ $aaa -ne 0 ];then
        ps -ef | grep ${scripname} | grep "feed" | grep -e " ${FEEDNAME_INPUT} " -e " ${FEEDNAME_INPUT}$" | grep -v " ${curr_pid} "
    else
        echo "no process running"
    fi
}

compress_list_feeds_complete()
{
    BUDATE_PREV1D=$(date "-d ${BUDATE} -1 day" +%Y%m%d)
    BUDATE_PREV2D=$(date "-d ${BUDATE} -2 day" +%Y%m%d)
    BUDATE_PREV3D=$(date "-d ${BUDATE} -3 day" +%Y%m%d)
    BUDATE_PREV4D=$(date "-d ${BUDATE} -4 day" +%Y%m%d)
    BUDATE_PREV5D=$(date "-d ${BUDATE} -5 day" +%Y%m%d)
    BUDATE_PREV6D=$(date "-d ${BUDATE} -6 day" +%Y%m%d)
    BUDATE_PREV7D=$(date "-d ${BUDATE} -7 day" +%Y%m%d)

    #get bd/file older 7 day to archive.00
    awk -F'|' -v xBUDATE_PREV7D=${BUDATE_PREV7D} '$1 < xBUDATE_PREV7D' ${log_feed_sftp_success} >> ${log_feed_sftp_success}.archive.00
    #keep only bd/file newer then bd -7
    awk -F'|' -v xBUDATE_PREV7D=${BUDATE_PREV7D} '$1 >= xBUDATE_PREV7D' ${log_feed_sftp_success} >> ${log_detail}.${POST_SCRIPT}.feedcomplete

    if [ $? -eq 0 ];then
        mv ${log_detail}.${POST_SCRIPT}.feedcomplete ${log_feed_sftp_success}
    fi
    if [ $(ls -la  ${log_feed_sftp_success}.archive.00 | awk '{print $5}') -gt 10000000 ];then
        #if size > 10 MB then gzip
        xCURRTIMESTAMP=$(date +'%Y%m%d%H%M%S')
        gzip -S "${xCURRTIMESTAMP}.gz" ${log_feed_sftp_success}.archive.00
    fi
}

process_write_screen_complete()
{
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"         | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "    SUMMARY"         | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "    TOTAL DATA FILE       : ${no_of_source}"         | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "    TOTAL DATA SIZE(byte) : ${sizing_source_byte}"         | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"         | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "             SFTP ${FEEDNAME} ${BUDATE} COMPLETE"             | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"          | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    cd ${LOGDETAILPATH}
    gzip ${FEEDNAME}_${BUDATE}_${CURRTIMESTAMP}.log?*
}

##################################################################################################
# VALIDATE FORMAT PARAMETER
##################################################################################################
index=1
while [ ${index} -le $# ]
do
    eval "CMD=\${$index}"
    let index=index+1
    case ${CMD} in
        "-feed" ) eval "FEEDNAME_INPUT=\${$index}" ; let index=index+1 ;;
        "-feedlist" ) eval "FEEDLIST_INPUT=\${$index}" ; let index=index+1 ;;
        "-bd" ) eval "BUDATE_INPUT=\${$index}" ; let index=index+1 ;;
        "-option" ) eval "OPTION_KEY_INPUT=\${$index}" ; let index=index+1 ;;
        "-config" ) eval "CONFIG_INPUT=\${$index}" ; let index=index+1 ;;
    esac
done

PARAMETER_CHECK="NA"
if [ -z "${FEEDNAME_INPUT}" ] ;then
   iecho "ERROR : Require parameter for -feed"
   PARAMETER_CHECK=FAILED
fi

if [ "${PARAMETER_CHECK}" == "FAILED" ] ;then
   Usage
   exit 8
fi


##################################################################################################
# SETUP PROGRAM VARIABLE
##################################################################################################
#set -x
FEEDNAME=${FEEDNAME_INPUT}
FEEDLIST="xxx"
if [ -z "${FEEDLIST_INPUT}" ] ;then
    FEEDLIST=./feedlist/${scripname%.*}.feedlist
else
    FEEDLIST=./feedlist/${FEEDLIST_INPUT}
fi
BUDATE=${BUDATE_INPUT}
OPTION_KEY=${OPTION_KEY_INPUT}

if [ -z "${BUDATE}" ] ;then
   DEFAULT_BD=$(grep ^${FEEDNAME}"|" ${HOME_SCRIPT}/${FEEDLIST} | awk -F'|' '{print $16}')
   DEFAULT_BD=${DEFAULT_BD:=-1 day}
   EVAL_DATE=$(eval $DEFAULT_BD 2>/dev/null) 2> /dev/null
   if [ ! -z ${EVAL_DATE} ]; then
       BUDATE=$(date -d "${EVAL_DATE}" +"%Y%m%d")
   else
       BUDATE=$(date -d "${DEFAULT_BD}" +"%Y%m%d")
   fi
fi
BUDATE_ADD_1DAY=$(date "-d ${BUDATE} +1 day" +"%Y%m%d")
BUDATE_MINUS_1DAY=$(date "-d ${BUDATE} -1 day" +"%Y%m%d")
BUDATE_YYYYMM=$(date "-d ${BUDATE}" +"%Y%m")
BUDATE_YYYYMM_MINUS_1MONTH=$(date "-d ${BUDATE} -1 month" +"%Y%m")
BUDATE_YYYYMM_ADD_1MONTH=$(date "-d ${BUDATE_YYYYMM}15 +1 month" +"%Y%m")

BUDATE_ADD_2DAY=$(date "-d ${BUDATE} +2 day" +"%Y%m%d")
BUDATE_MINUS_2DAY=$(date "-d ${BUDATE} -2 day" +"%Y%m%d")
BUDATE_YYYYMM_MINUS_2MONTH=$(date "-d ${BUDATE} -2 month" +"%Y%m")
BUDATE_YYYYMM_ADD_2MONTH=$(date "-d ${BUDATE_YYYYMM}15 +2 month" +"%Y%m")


#set +x
PROGRAM_NAME=$(basename $0)
STARTDATETIME=$(date +'%Y-%m-%d %H:%M:%S')
CURRDATE=$(date +'%Y%m%d')
CURRTIMESTAMP=$(date +'%Y%m%d%H%M%S')

mkdir -p ${LOG_PROCESS}/${CURRDATE}
mkdir -p ${LOG_DETAIL}/${CURRDATE}
if [ $? -ne 0 ];then
    iecho "ERROR: Cannot create directory, please check permission user or verify path is accessable"
    exit 8
fi

LOGPROCESSPATH=${LOG_PROCESS}/${CURRDATE}
LOGDETAILPATH=${LOG_DETAIL}/${CURRDATE}

log_feed_sftp_success=${FEED_COMPLETE}/${FEEDNAME}.listfile
log_allprocess=${LOG_ALL_PROCESS}/${PROGRAM_NAME}.log
log_process=${LOGPROCESSPATH}/${FEEDNAME}_${BUDATE}.log
log_detail=${LOGDETAILPATH}/${FEEDNAME}_${BUDATE}_${CURRTIMESTAMP}.log
feedlist_file=${HOME_SCRIPT}/${FEEDLIST}

process_log_start

##################################################################################################
# MAIN PROGRAM
##################################################################################################
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "             START SFTP PROCESS (${PROGRAM_NAME})"                               | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "INPUT PARAMETER"                                 | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    FEED NANE        : ${FEEDNAME_INPUT}"        | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    FEED LIST        : ${FEEDLIST_INPUT:-NO}"    | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    BUSINESS DATE    : ${BUDATE_INPUT:-NO}"      | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    OPTION           : ${OPTION_KEY:-NO}"        | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "LOG ALL PROCESS  : ${log_allprocess}"            | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "LOG PROCESS      : ${log_process}"               | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "LOG DETAIL       : ${log_detail}"                | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "FEED CONFIG      : ${HOME_SCRIPT}/${FEEDLIST}"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1

if [ $(grep ^${FEEDNAME}"|" ${HOME_SCRIPT}/${FEEDLIST} | wc -l ) -ne 1 ];then
    iecho "ERROR: job ${FEEDNAME} have multiple line or missing in feedlist ${HOME_SCRIPT}/${FEEDLIST}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    process_log_update "ERROR: job ${FEEDNAME} have multiple line or missing in feedlist ${FEEDLIST}"
    exit 8
fi

grep ^${FEEDNAME}"|" ${HOME_SCRIPT}/${FEEDLIST} > ${log_detail}.feedlist
sed -i "s/<YYYYMMDD>/${BUDATE}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMM>/${BUDATE_YYYYMM}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMMDD+1>/${BUDATE_ADD_1DAY}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMMDD-1>/${BUDATE_MINUS_1DAY}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMM-1>/${BUDATE_YYYYMM_MINUS_1MONTH}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMM+1>/${BUDATE_YYYYMM_ADD_1MONTH}/g" ${log_detail}.feedlist

sed -i "s/<YYYYMMDD+2>/${BUDATE_ADD_2DAY}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMMDD-2>/${BUDATE_MINUS_2DAY}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMM-2>/${BUDATE_YYYYMM_MINUS_2MONTH}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMM+2>/${BUDATE_YYYYMM_ADD_2MONTH}/g" ${log_detail}.feedlist

SRC_DATA_FILENAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $2}')
SRC_DATA_EXTNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $3}')
SRC_CONTROL_EXTNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $4}')
SRC_DATA_PATHNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $5}')
SRC_CONTROL_PATHNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $6}')
TGT_DATA_PATHNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $7}')
TGT_CONTROL_PATHNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $8}')
SRC_HOST_CONFIG=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $9}')
GROUPNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $10}')
CMD_ICONV=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $11}')
PREV_DAY_SFTP=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $12}')
PRE_SCRIPT=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $13}')
POST_SCRIPT=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $14}')
VALIDATE_SIZEFILE=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $15}')
DEFAULT_BD=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $16}')
SFTP_OPTION=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $17}')
SFTP_SUPPRESS_ERROR_FLAG=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $18}')
USING_COMM_ON_TGT_ONLY=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $19}')
USING_FILECREATEDATE=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $20}')
USING_TEMP_FOLDER_SFTP=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $21}')

iecho "FEED CONFIGURATION "                                            | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    FEED NANE            : ${FEEDNAME_INPUT}"                   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    GROUPNAME            : ${GROUPNAME:-NOT_SET}"               | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    SRC_DATA_FILENAME    : ${SRC_DATA_FILENAME:-NOT_SET}"       | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    SRC_DATA_EXTNAME     : ${SRC_DATA_EXTNAME:-NOT_SET}"        | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    SRC_CONTROL_EXTNAME  : ${SRC_CONTROL_EXTNAME:-NOT_SET}"     | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    SRC_DATA_PATHNAME    : ${SRC_DATA_PATHNAME:-NOT_SET}"       | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    SRC_CONTROL_PATHNAME : ${SRC_CONTROL_PATHNAME:-NOT_SET}"    | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    SRC_HOST_CONFIG      : ${SRC_HOST_CONFIG:-NOT_SET}"         | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    TGT_DATA_PATHNAME    : ${TGT_DATA_PATHNAME:-NOT_SET}"       | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    TGT_CONTROL_PATHNAME : ${TGT_CONTROL_PATHNAME:-NOT_SET}"    | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    --------------------"    | tee -a ${log_process} | tee -a ${log_detail} 2>&1

if [ ${CMD_ICONV:-NOT_SET} != "NOT_SET" ];then
iecho "    CMD_ICONV            : ${CMD_ICONV:-NOT_SET}"               | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${PREV_DAY_SFTP:-NOT_SET} != "NOT_SET" ];then
iecho "    PREV_DAY_SFTP        : ${PREV_DAY_SFTP:-NOT_SET}"            | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${PRE_SCRIPT:-NOT_SET} != "NOT_SET" ];then
iecho "    PRE_SCRIPT           : ${PRE_SCRIPT:-NOT_SET}"               | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${POST_SCRIPT:-NOT_SET} != "NOT_SET" ];then
iecho "    POST_SCRIPT          : ${POST_SCRIPT:-NOT_SET}"              | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${SFTP_OPTION:-NOT_SET} != "NOT_SET" ];then
iecho "    SFTP_OPTION          : ${SFTP_OPTION:-NOT_SET}"              | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${VALIDATE_SIZEFILE:-NOT_SET} != "NOT_SET" ];then
iecho "    VALIDATE_SIZEFILE    : ${VALIDATE_SIZEFILE:-NOT_SET}"        | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${SFTP_SUPPRESS_ERROR_FLAG:-NOT_SET} != "NOT_SET" ];then
iecho "    IGNORE_ERROR_SFTP    : ${SFTP_SUPPRESS_ERROR_FLAG:-NOT_SET}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${USING_COMM_ON_TGT_ONLY:-NOT_SET} != "NOT_SET" ];then
iecho "    COMPARE_TARGET_ONLY  : ${USING_COMM_ON_TGT_ONLY:-NOT_SET}"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${USING_FILECREATEDATE:-NOT_SET} != "NOT_SET" ];then
iecho "    USING_FILECREATEDATE : ${USING_FILECREATEDATE:-NOT_SET}"     | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${USING_TEMP_FOLDER_SFTP:-NOT_SET} != "NOT_SET" ];then
iecho "    USING_TEMP_FOLDER_SFTP : ${USING_TEMP_FOLDER_SFTP:-NOT_SET}"     | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi


iecho "    DEFAULT_BD           : ${DEFAULT_BD:-NOT_SET}"               | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1

########################################################################################################
# INITIAL ENVIRONMENT, VALIDATE AND INITIAL VARIABLE
########################################################################################################

iecho "Initial environment" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
check_process=$(check_running_process)
if [ "${check_process}" != "no process running" ];then
    iecho "ERROR: Previous process still running"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "           ${check_process}"             | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    process_log_update "ERROR: Previous process still running"
    exit 8
fi

if [ -z "${BUDATE_INPUT}" ];then
    iecho "    No input for -bd then use default ${DEFAULT_BD}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "    BUDATE=${BUDATE}"                                | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ "${POST_SCRIPT}" != "NOT_SET" ];then
    if [ ! -f "${EXTERNAL_SCRIPT}/${POST_SCRIPT}" ];then
        iecho "ERROR: ${POST_SCRIPT} not found or cannot executable." | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        process_log_update "ERROR: ${POST_SCRIPT} not found or cannot executable."
        exit 8
    fi
fi

if [[ "${OPTION_KEY}" == *"USING_COMM_ON_TGT_ONLY=Y"* ]];then
    iecho "    Found OPTION_KEY=${OPTION_KEY}, Then SET USING_COMM_ON_TGT_ONLY=Y" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    USING_COMM_ON_TGT_ONLY=Y
fi

TEMP_FOLDER_SFTP=""
if [ "${USING_TEMP_FOLDER_SFTP}" == "Y" ];then
    iecho "    Found USING_TEMP_FOLDER_SFTP=Y, then sftp data file temp folder then move to TGT_DATA_PATHNAME"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    TEMP_FOLDER_SFTP="/sftp_temp" #this variable will use with TGT_DATA_PATHNAME

fi

#Validate data file is config correctly
control_config="${SRC_DATA_FILENAME:-zx}${SRC_DATA_EXTNAME:-zx}${SRC_DATA_PATHNAME:-zx}${TGT_DATA_PATHNAME:-zx}"
if [[ "${control_config}" == *"zx"* ]];then
    iecho "ERROR: Please validate config SRC_DATA_FILENAME, SRC_DATA_EXTNAME, SRC_DATA_PATHNAME, TGT_DATA_PATHNAME some value are missing" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    process_log_update "ERROR: Please validate config SRC_DATA_FILENAME, SRC_DATA_EXTNAME, SRC_DATA_PATHNAME, TGT_DATA_PATHNAME some value are missing"
    exit 8
fi
#remove / from laststring
TGT_DATA_PATHNAME="$(dirname ${TGT_DATA_PATHNAME}/A)"

#Validate control file is config correctly
control_config="${SRC_CONTROL_EXTNAME}${SRC_CONTROL_PATHNAME}${TGT_CONTROL_PATHNAME}"
CONTROL_FLAG=NO
if [ "${control_config}" == "NOT_SETNOT_SETNOT_SET" ];then
    CONTROL_FLAG=NO
elif [[ "${control_config}" == *"NOT_SET"* ]];then
    iecho "ERROR: Please validate config SRC_CONTROL_EXTNAME, SRC_CONTROL_PATHNAME, TGT_CONTROL_PATHNAME some value are missing" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    process_log_update "ERROR: Please validate config SRC_CONTROL_EXTNAME, SRC_CONTROL_PATHNAME, TGT_CONTROL_PATHNAME some value are missing"
    exit 8
else
    CONTROL_FLAG=YES
    #Create and validate target path
    if [ ! -d ${TGT_CONTROL_PATHNAME} ];then
        mkdir -p ${TGT_CONTROL_PATHNAME}
        if [ $? -ne 0 ];then
            iecho "ERROR: Cannot create ${TGT_CONTROL_PATHNAME}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            process_log_update "ERROR: Cannot create TGT_CONTROL_PATHNAME"
            exit 8
        fi
    fi
fi

#Validate source host config
#eval SRC_HOST_CONFIG="\$$SRC_HOST_CONFIG"
eval "SRC_HOST_CONFIG_EVAL=\$${SRC_HOST_CONFIG}"
iecho SRC_HOST_CONFIG_EVAL=${SRC_HOST_CONFIG_EVAL}  >> ${log_detail} 2>&1
if [ "${SRC_HOST_CONFIG_EVAL}" == "" ];then
    iecho "ERROR: Not found SRC_HOST_CONFIG=${SRC_HOST_CONFIG} in program configuration file." | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    process_log_update "ERROR: Not found SRC_HOST_CONFIG=${SRC_HOST_CONFIG} in program configuration file."
    exit 8
fi

#Create and validate target path
if [ ! -d ${TGT_DATA_PATHNAME}${TEMP_FOLDER_SFTP} ];then
    mkdir -p ${TGT_DATA_PATHNAME}${TEMP_FOLDER_SFTP}
    if [ $? -ne 0 ];then
        iecho "ERROR: Cannot create ${TGT_DATA_PATHNAME}${TEMP_FOLDER_SFTP}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        process_log_update "ERROR: Cannot create TGT_DATA_PATHNAME${TEMP_FOLDER_SFTP}"
        exit 8
    fi
fi

sftp_option=""
if [  "${SFTP_OPTION:-NOT_SET}" != "NOT_SET" ];then
    sftp_option="${SFTP_OPTION}"
fi

sftp_suppress_error_flag="X"
if [  "${SFTP_SUPPRESS_ERROR_FLAG:-NOT_SET}" != "NOT_SET" ];then
    sftp_suppress_error_flag="${SFTP_SUPPRESS_ERROR_FLAG}"
fi

HAVE_NEW_FILE="YES"

########################################################################################################
# SFTP STEP 01, GET LIST FILE FROM SOURCE
########################################################################################################
# STEP 1. Get only list file from source server
#      2. Check file from source with archive file on target to find new source file
#      3. Creat list for sftp only new source file
########################################################################################################

if [ ${CONTROL_FLAG} == "YES" ];then
    iecho "Create list sftp control file" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    echo "cd ${SRC_CONTROL_PATHNAME}" > ${log_detail}.control.sftp01
    echo "ls -l ${SRC_DATA_FILENAME}${SRC_CONTROL_EXTNAME}" >> ${log_detail}.control.sftp01
    iecho "    Command sftp: ${log_detail}.control.sftp01"          | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "    Output sftp: ${log_detail}.control.sftp01.output"    | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    sftp ${sftp_option} -b ${log_detail}.control.sftp01 ${SRC_HOST_CONFIG_EVAL} > ${log_detail}.control.sftp01.output 2>>${log_detail}
    if [ $? -ne 0 ] && [ "${sftp_suppress_error_flag}" != "Y" ];then
        ERR_MSG=$(tail -1 ${log_detail} | sed 's/\r$//g')
        iecho "ERROR: sftp error ${ERR_MSG}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        process_log_update "FAILED: sftp error ${ERR_MSG}"
        exit 8
    fi

    iecho "Compare with list already sftp" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    if [ -f ${log_feed_sftp_success} ];then

        if [ ${USING_COMM_ON_TGT_ONLY:-NOT_SET} == "Y" ];then
            iecho "    Enable option USING_COMM_ON_TGT_ONLY, then not use archive file to compare new file" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            iecho "    List control filename on TGT_PATH: ${log_detail}.listcontrolfileontarget"            | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            iecho "    List file on source: ${log_detail}.control.sftp01.output02.onlyfilename"             | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            iecho "    List get file ${log_detail}.listgetcontrolfile"
            cd "${TGT_CONTROL_PATHNAME}"
            ls -1 ${SRC_DATA_FILENAME}${SRC_CONTROL_EXTNAME} | sort -u > ${log_detail}.listcontrolfileontarget
            grep '^-' ${log_detail}.control.sftp01.output | awk '{print $NF}'| sort -u > ${log_detail}.control.sftp01.output02.onlyfilename
            comm -23 ${log_detail}.control.sftp01.output02.onlyfilename ${log_detail}.listcontrolfileontarget | sort -u  > ${log_detail}.listgetcontrolfile

        else
            iecho "    List file already sftp: ${log_feed_sftp_success}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            iecho "    List file on source: ${log_detail}.control.sftp01.output02" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            grep '^-' ${log_detail}.control.sftp01.output | awk -v xcontrolpath="${SRC_CONTROL_PATHNAME}/" -v xBUDATE=${BUDATE} '{print xBUDATE"|"xcontrolpath$9}' | sort -u > ${log_detail}.control.sftp01.output02
            awk -F'|' '{print $1"|"$3}' ${log_feed_sftp_success} | sort -u > ${log_detail}.allprevioussftp

            comm -23 ${log_detail}.control.sftp01.output02 ${log_detail}.allprevioussftp | sort -u |grep ${BUDATE} | awk -F'|' '{print $2}' > ${log_detail}.listgetcontrolfile
        fi

        if [ $(wc -l ${log_detail}.listgetcontrolfile | awk '{print $1}') -eq 0 ];then
            iecho "All source/control files already SFTP by previous process" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            no_of_source=0
            sizing_source_byte=0
            HAVE_NEW_FILE="NO"
        else
            #Make list get data file from control file
            sed "s/${SRC_CONTROL_EXTNAME}$/${SRC_DATA_EXTNAME}/g" ${log_detail}.listgetcontrolfile > ${log_detail}.listgetdatafile
        fi
    else
        iecho "    This first time to execute, then sftp all files" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        grep '^-' ${log_detail}.control.sftp01.output | awk -v xcontrolpath="${SRC_CONTROL_PATHNAME}/" '{print xcontrolpath$9}' > ${log_detail}.listgetcontrolfile
        iecho "    List control file: ${log_detail}.listgetcontrolfile" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        #Make list get data file from control file
        sed "s/${SRC_CONTROL_EXTNAME}$/${SRC_DATA_EXTNAME}/g" ${log_detail}.listgetcontrolfile > ${log_detail}.listgetdatafile
    fi
fi

if [ "${HAVE_NEW_FILE}" == "YES" ];then
    iecho "Create list sftp data file" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    echo "cd ${SRC_DATA_PATHNAME}" > ${log_detail}.data.sftp01
    echo "ls -l ${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME}" >> ${log_detail}.data.sftp01
    iecho "    Command sftp: ${log_detail}.data.sftp01" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "    Output sftp: ${log_detail}.data.sftp01.output" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    sftp ${sftp_option} -b ${log_detail}.data.sftp01 ${SRC_HOST_CONFIG_EVAL} > ${log_detail}.data.sftp01.output 2>>${log_detail}
    if [ $? -ne 0 ] && [ "${sftp_suppress_error_flag}" != "Y" ];then
        ERR_MSG=$(tail -1 ${log_detail} | sed 's/\r$//g')
        iecho "ERROR: sftp error ${ERR_MSG}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        process_log_update "FAILED: sftp error ${ERR_MSG}"
        exit 8
    fi

    if [ ${USING_FILECREATEDATE:-NOT_SET} == "Y" ];then
        cp ${log_detail}.data.sftp01.output ${log_detail}.data.sftp01.output.copy
        date_create=$(date -d ${BUDATE} "+%b %d"| sed 's\ 0\  \g')
        grep " ${date_create} " ${log_detail}.data.sftp01.output.copy > ${log_detail}.data.sftp01.output
    fi

    if [ ${CONTROL_FLAG} == "NO" ];then
        #If have control file, This step will done in step check control by checking only control files.
        iecho "Compare with list already sftp" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        if [ ${USING_COMM_ON_TGT_ONLY:-NOT_SET} == "Y" ];then
            iecho "    Enable option USING_COMM_ON_TGT_ONLY, then not use archive file to compare new file" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            iecho "    List data filename on TGT_PATH: ${log_detail}.listdatafileontarget" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            iecho "    List file on source: ${log_detail}.data.sftp01.output02.onlyfilename" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            iecho "    List get file ${log_detail}.listgetdatafile" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            cd "${TGT_DATA_PATHNAME}${TEMP_FOLDER_SFTP}"
            ls -1 ${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME} | sort -u > ${log_detail}.listdatafileontarget
            grep '^-' ${log_detail}.data.sftp01.output | awk '{print $NF}'| sort -u > ${log_detail}.data.sftp01.output02.onlyfilename
            comm -23 ${log_detail}.data.sftp01.output02.onlyfilename ${log_detail}.listdatafileontarget | sort -u  > ${log_detail}.listgetdatafile

        elif [ -f ${log_feed_sftp_success} ];then
                iecho "    List file already sftp: ${log_feed_sftp_success}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
                iecho "    List file on source: ${log_detail}.data.sftp01.output02" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
                grep '^-' ${log_detail}.data.sftp01.output | awk -v xdatapath="${SRC_DATA_PATHNAME}/" -v xBUDATE=${BUDATE} '{print xBUDATE"|"xdatapath$9}' | sort -u > ${log_detail}.data.sftp01.output02
                awk -F'|' '{print $1"|"$2}' ${log_feed_sftp_success} | sort -u > ${log_detail}.allprevioussftp

                comm -23 ${log_detail}.data.sftp01.output02 ${log_detail}.allprevioussftp | sort -u |grep ${BUDATE} | awk -F'|' '{print $2}' > ${log_detail}.listgetdatafile
        else
            iecho "    This first time to execute, then sftp all files" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            grep '^-' ${log_detail}.data.sftp01.output | awk -v xdatapath="${SRC_DATA_PATHNAME}/" '{print xdatapath$9}' > ${log_detail}.listgetdatafile
            iecho "    List source file: ${log_detail}.listgetdatafile" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        fi

        if [ $(wc -l ${log_detail}.listgetdatafile | awk '{print $1}') -eq 0 ];then
            iecho "All data files already SFTP by previous process" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            no_of_source=0
            sizing_source_byte=0
            HAVE_NEW_FILE="NO"
        fi
    fi
fi

########################################################################################################
# SFTP STEP 02, TRANSFER FILE FROM SOURCE
########################################################################################################
# STEP 1. Sftp data file before control file, because if AEP found control file on path. It will be assume to process transfer file complete.
#      2. Validate data file and sizing by compare source vs target server.
########################################################################################################
if [ "${HAVE_NEW_FILE}" == "YES" ];then
    echo "lcd ${TGT_DATA_PATHNAME}${TEMP_FOLDER_SFTP}" > ${log_detail}.data.sftp02
    echo "cd ${SRC_DATA_PATHNAME}" >> ${log_detail}.data.sftp02
    #awk -F'/' '{print "\""$NF"\""}' ${log_detail}.listgetdatafile | sed 's/^/get /g' >> ${log_detail}.data.sftp02
    awk -F'/' '{print $NF}' ${log_detail}.listgetdatafile | sed 's/^/get /g' >> ${log_detail}.data.sftp02

    iecho "Transferring data file $(wc -l ${log_detail}.listgetdatafile | awk '{print $1}') files" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "    Command sftp: ${log_detail}.data.sftp02" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "    Output sftp: ${log_detail}.data.sftp02.output" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    sftp ${sftp_option} -b ${log_detail}.data.sftp02 ${SRC_HOST_CONFIG_EVAL} > ${log_detail}.data.sftp02.output 2>>${log_detail}
    if [ $? -ne 0 ] && [ "${sftp_suppress_error_flag}" != "Y" ];then
        ERR_MSG=$(tail -1 ${log_detail} | sed 's/\r$//g')
        iecho "ERROR: sftp error ${ERR_MSG}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        process_log_update "FAILED: sftp error ${ERR_MSG}"
        exit 8
    fi
    chmod 755 ${TGT_DATA_PATHNAME}${TEMP_FOLDER_SFTP}/* 2>>${log_detail}
    no_of_source=$(wc -l ${log_detail}.listgetdatafile | awk '{print $1}')
    while read rline
    do
        rline2=$(basename ${rline})
        grep " ${rline2}" ${log_detail}.data.sftp01.output >> ${log_detail}.data.sftp02.size
    done < ${log_detail}.listgetdatafile

    sizing_source_byte=$(grep '^-' ${log_detail}.data.sftp02.size | awk '{split($0,a); sum += a[5]} END {print sum}')

    iecho "    Total file = ${no_of_source} files"        | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "    Total size = ${sizing_source_byte} bytes"  | tee -a ${log_process} | tee -a ${log_detail} 2>&1

    if [ ${CONTROL_FLAG} == "YES" ];then
        #Have control file, then create sftp list for both data and control files.
        echo "lcd ${TGT_CONTROL_PATHNAME}" > ${log_detail}.control.sftp02
        echo "cd ${SRC_CONTROL_PATHNAME}" >> ${log_detail}.control.sftp02
        awk -F'/' '{print $NF}'  ${log_detail}.listgetcontrolfile | sed 's/^/get /g'>> ${log_detail}.control.sftp02

        iecho "Start sftp control file" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        iecho "    Command sftp: ${log_detail}.control.sftp02" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        iecho "    Output sftp: ${log_detail}.control.sftp02.output" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        sftp ${sftp_option} -b ${log_detail}.control.sftp02 ${SRC_HOST_CONFIG_EVAL} > ${log_detail}.control.sftp02.output 2>>${log_detail}
        if [ $? -ne 0 ] && [ "${sftp_suppress_error_flag}" != "Y" ];then
            ERR_MSG=$(tail -1 ${log_detail} | sed 's/\r$//g')
            iecho "ERROR: sftp error ${ERR_MSG}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            process_log_update "FAILED: sftp error ${ERR_MSG}"
            exit 8
        fi
        chmod 755 ${TGT_CONTROL_PATHNAME}/* 2>>${log_detail}
    fi

    VALIDATESIZE_STATUS="N/A"
    #Sample record for ${log_feed_sftp_success}
    #20201010|/NFS_POOL/nfsedw102/INPUT/CDR/MD/UsageIVR/0803013275.DAT|NOT_SET/
    if [ "${VALIDATE_SIZEFILE}" == "Y" ];then
        VALIDATESIZE_STATUS="PASS"
        iecho "Validate size data file" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        #Get size file on target path
        cd ${TGT_DATA_PATHNAME}${TEMP_FOLDER_SFTP}
        find . -name "${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME}" -printf "%f|%s\n" | sort > ${log_detail}.listsizetgtfile02

        #Get size file on source path
        grep "^get " ${log_detail}.data.sftp02 | awk '{print $2}' | sort > ${log_detail}.listgetfile
        grep -f ${log_detail}.listgetfile ${log_detail}.data.sftp01.output  | grep '^-' | awk '{print $9"|"$5}' | sort > ${log_detail}.listsizesrcfile02

        #Get only mismatch size source file
        comm -23 ${log_detail}.listsizesrcfile02 ${log_detail}.listsizetgtfile02 > ${log_detail}.listsizediff
        if [ $(wc -l ${log_detail}.listsizediff | awk '{print $1}') -gt 0 ];then
            VALIDATESIZE_STATUS="FAILED"
            iecho "ERROR: Target file sizing is mismatch with source or file not found." | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            iecho "       Sizing source ${log_detail}.listsizesrcfile02 " | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            iecho "       Sizing target ${log_detail}.listsizetgtfile02 " | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            iecho "       Sizing diff ${log_detail}.listsizediff " | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            iecho "       Removing file on target "
            cd ${TGT_DATA_PATHNAME}${TEMP_FOLDER_SFTP}
            while read rline
            do
                remove_filename=$(echo $rline | awk -F'|' '{print $1}')
                iecho "       remove ${remove_filename}"| tee -a ${log_process} | tee -a ${log_detail} 2>&1
                rm ${remove_filename} | tee -a ${log_detail} 2>&1

            done < ${log_detail}.listsizediff
            cd -
        fi

        #Get only same size
        comm -12 ${log_detail}.listsizesrcfile02 ${log_detail}.listsizetgtfile02 > ${log_detail}.listsizesame
        if [ $(wc -l ${log_detail}.listsizesame | awk '{print $1}') -gt 0 ];then
            while read rline
            do
                datafilename=$(echo "${rline}" | awk -F'|' '{print $1}')
                if [ ${CONTROL_FLAG} == "YES" ];then
                    controlfilename=$(echo "${rline}" | awk -F'|' '{print $1}' | sed "s/${SRC_DATA_EXTNAME}$/${SRC_CONTROL_EXTNAME}/g")
                    echo "${BUDATE}|${SRC_DATA_PATHNAME}/${datafilename}|${SRC_CONTROL_PATHNAME}/${controlfilename}" >> ${log_feed_sftp_success}
                else
                    echo "${BUDATE}|${SRC_DATA_PATHNAME}/${datafilename}|${SRC_CONTROL_PATHNAME}/" >> ${log_feed_sftp_success}
                fi

                #move data file to original folder
                if [ "${USING_TEMP_FOLDER_SFTP}" == "Y" ];then
                    mv ${TGT_DATA_PATHNAME}${TEMP_FOLDER_SFTP}/${datafilename} ${TGT_DATA_PATHNAME}
                fi
            done < ${log_detail}.listsizesame
        fi
    else
        #Sample record for ${log_feed_sftp_success}
        #20201010|/NFS_POOL/nfsedw102/INPUT/CDR/MD/UsageIVR/0803013275.DAT|NOT_SET/
        iecho "No validate size file" | tee -a ${log_process} | tee -a ${log_detail} 2>&1

        if [ ${CONTROL_FLAG} == "YES" ];then
            paste ${log_detail}.listgetdatafile ${log_detail}.listgetcontrolfile -d "|" > ${log_detail}.sftp.success
            awk -F'|' -v xbudate="${BUDATE}" '{print xbudate"|"$1"|"$2}' ${log_detail}.sftp.success >> ${log_feed_sftp_success}
        else
            awk -F'|' -v xbudate="${BUDATE}" -v xcontrolpath="${SRC_CONTROL_PATHNAME}/" '{print xbudate"|"$1"|"xcontrolpath$2}' ${log_detail}.listgetdatafile >> ${log_feed_sftp_success}
        fi

        #move data file to TGT_DATA_PATHNAME folder
        if [ "${USING_TEMP_FOLDER_SFTP}" == "Y" ];then
            awk -F'|' -v xbudate="${BUDATE}" -v xcontrolpath="${SRC_CONTROL_PATHNAME}/" '{print $1}' ${log_detail}.listgetdatafile |\
            while read rline 
            do
                datea_filename=$(basename ${rline})
                mv ${TGT_DATA_PATHNAME}${TEMP_FOLDER_SFTP}/${datea_filename} ${TGT_DATA_PATHNAME}
            done
        fi
    fi

    if [ ${VALIDATESIZE_STATUS} == "PASS" ];then
        iecho "    Validate complete" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    elif [ ${VALIDATESIZE_STATUS} == "FAILED" ];then
        process_log_update "ERROR: Target file(s) sizing are mismatch with source or file(s) not found."
        exit 8
    fi
fi
if [ "${USING_TEMP_FOLDER_SFTP}" == "Y" ];then
    rmdir ${TGT_DATA_PATHNAME}${TEMP_FOLDER_SFTP}
fi

########################################################################################################
# SFTP STEP 03, POST SCRIPTS
########################################################################################################
########################################################################################################
#if [ "${POST_SCRIPT}" != "NOT_SET" ] && [ "${HAVE_NEW_FILE}" == "YES" ] ;then
if [ "${POST_SCRIPT}" != "NOT_SET" ];then
    iecho "Execute post script ${POST_SCRIPT}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "    Command . ${EXTERNAL_SCRIPT}/${POST_SCRIPT}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "    Monitor log -> ${log_detail}.${POST_SCRIPT}"  | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    POST_SCRIPT_MESSAGE=""
    . ${EXTERNAL_SCRIPT}/${POST_SCRIPT} > ${log_detail}.${POST_SCRIPT} 2>&1
    if [ "${POST_SCRIPT_MESSAGE}" != "SUCCESS" ];then
        iecho "ERROR: ${POST_SCRIPT}: ${POST_SCRIPT_MESSAGE}"
        process_log_update "ERROR: $(basename ${POST_SCRIPT}): ${POST_SCRIPT_MESSAGE}."
        exit 8
    fi
fi

compress_list_feeds_complete
process_log_update "COMPLETE"
process_write_screen_complete
exit 0


