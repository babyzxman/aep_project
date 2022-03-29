#aep_purge_datafile.sh
#> aep_purge_datafile.sh; vi aep_purge_datafile.sh
##################################################################################################
#
# DESCRIPTION  : Scripts transfer data from EDW to AEP
# AUTHOR       : Khachonrpop Wongphakam
# CREATED DATE : 2020-09-16
# USAGE        : ksh aep_purge_datafile.sh -purgelist [PURGELIST FILE] -option [OPTION_TEXT:test]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2019-09-30   Khachornpop W. : First creation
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
#LOG_ALL_PROCESS=/gfs_landing1/dtac/aeppurgedatafile/purgecomplete
#PURGE_COMPLETE=/gfs_landing1/dtac/aeppurgedatafile/purgecomplete
#LOG_PROCESS=/var/log/aeppurgedatafile/log_process
#LOG_DETAIL=/var/log/aeppurgedatafile/log_detail

##################################################################################################
# DESCRIPTION  : COMMON FUNCTION USE IN SCRIPTS
##################################################################################################

iecho()
{
    echo "$(date +[%Y-%m-%d][%H:%M:%S]): $@"
}
Usage()
{
    iecho "Usage: ksh $0 -purgelist [PURGELIST FILE] -option [OPTION_TEXT:test]" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
}

process_log_start()
{
    LOGFILESTART="${PURGELIST_FILENAME}|${BUDATE}|${STARTDATETIME}||STARTED||"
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
    LOGFILEEND="${PURGELIST_FILENAME}|${BUDATE}|${STARTDATETIME}|${ENDDATETIME}|${STATUS:-FAILED}"
    sed -i "s/${LOGFILESTART}/${LOGFILEEND}/g" ${log_allprocess}
}

process_write_screen_complete()
{
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"       | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "             PURGE DATA FILE COMPLETE"                                    | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"       | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    cd ${LOGDETAILPATH}
    #gzip ${PURGELIST_FILENAME}_${BUDATE}_${CURRTIMESTAMP}.log?*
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
        "-purgelist" ) eval "PURGELIST_INPUT=\${$index}" ; let index=index+1 ;;
        "-option" ) eval "OPTION_KEY_INPUT=\${$index}" ; let index=index+1 ;;
    esac
done

##################################################################################################
# SETUP PROGRAM VARIABLE
##################################################################################################

#FEEDNAME=${FEEDNAME_INPUT}
PURGELIST=""
if [ -z "${PURGELIST_INPUT}" ] ;then
    PURGELIST=./purgelist/${scripname%.*}.purgelist
else
    PURGELIST=./purgelist/${PURGELIST_INPUT}
fi
PURGELIST_FILENAME=$(basename ${PURGELIST})
OPTION_KEY=${OPTION_KEY_INPUT}
BUDATE=$(date -d "today" +"%Y%m%d")
BUDATE_ADD_1DAY=$(date "-d ${BUDATE} +1 day" +"%Y%m%d")
BUDATE_MINUS_1DAY=$(date "-d ${BUDATE} -1 day" +"%Y%m%d")
BUDATE_YYYYMM=$(date "-d ${BUDATE}" +"%Y%m")
CURRDATE_DD=$(date +'%d')
CURRDATEADD1DAY_DD=$(date "-d today +1 day" +"%Y%m%d")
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

#log_feed_sftp_success=${PURGE_COMPLETE}/${FEEDNAME}.listfile
log_allprocess=${LOG_ALL_PROCESS}/${PROGRAM_NAME}.log
log_process=${LOGPROCESSPATH}/${PURGELIST_FILENAME}_${BUDATE}.log
log_detail=${LOGDETAILPATH}/${PURGELIST_FILENAME}_${BUDATE}_${CURRTIMESTAMP}.log
purgelist_file=${HOME_SCRIPT}/${PURGELIST}

process_log_start
##################################################################################################
# MAIN PROGRAM
##################################################################################################
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"         | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "             START PURGE DATA FILE PROCESS (${PROGRAM_NAME})"             | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"          | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "INPUT PARAMETER"                             | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    PURGE LIST       : ${PURGELIST_INPUT:-NO}"           | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    OPTION           : ${OPTION_KEY:-NO}"            | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "LOG ALL PROCESS  : ${log_allprocess}"                        | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "LOG PROCESS      : ${log_process}"                               | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "LOG DETAIL       : ${log_detail}"                                | tee -a ${log_process} | tee -a ${log_detail} 2>&1
#iecho "FEED COMPLETE    : ${log_feed_sftp_success}"                                | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"          | tee -a ${log_process} | tee -a ${log_detail} 2>&1


cp ${HOME_SCRIPT}/${PURGELIST} ${log_detail}.purgelist >> ${log_detail} 2>&1
if [ $? -ne 0 ];then
    iecho "ERROR: Cannot cp ${HOME_SCRIPT}/${PURGELIST} ${log_detail}.purgelist" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    process_log_update "FAILED: Cannot copy $(basename ${PURGELIST})"
    exit 8
fi
########################################################################################################
# INITIAL ENVIRONMENT, VALIDATE AND INITIAL VARIABLE
########################################################################################################

iecho "Initial environment" | tee -a ${log_process} | tee -a ${log_detail} 2>&1

grep -v -e "^$" -e "^#" ${log_detail}.purgelist | \
while read rline
do
    VALIDATE_CONFIG="PASS"
    PATH_NAME=$(echo "${rline}" | awk -F'|' '{print $1}')
    FILE_NAME=$(echo "${rline}" | awk -F'|' '{print $2}')
    PERIODS_DAY=$(echo "${rline}" | awk -F'|' '{print $3}')
    EXECUTION_DAY=$(echo "${rline}" | awk -F'|' '{print $4}')

    if [ -z "${PATH_NAME}" ];then
        iecho "WARINIG: Found PATH_NAME is null, please check ${PURGELIST}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        VALIDATE_CONFIG="FAILED"
    fi
    if [ -z "${FILE_NAME}" ];then
        iecho "WARINIG: Found FILE_NAME is null, please check ${PURGELIST}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        VALIDATE_CONFIG="FAILED"
    fi
    if [ -z "${PERIODS_DAY}" ] || ! [[ "0${PERIODS_DAY}" =~ ^[0-9]+$ ]] ;then
        iecho "WARINIG: Found PERIODS_DAY is null or is not numeric, please check ${PURGELIST}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        VALIDATE_CONFIG="FAILED"
    fi
    if [ -z "${EXECUTION_DAY}" ];then
        iecho "WARINIG: Found EXECUTION_DAY is null, please check ${PURGELIST}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        VALIDATE_CONFIG="FAILED"
    fi
    if [ "${VALIDATE_CONFIG}" == "PASS" ];then

        DELETE_YYYYMMDD=$(date "-d -${PERIODS_DAY} days"  +"%Y%m%d")
        DELETE_YYYYMM=$(date "-d -${PERIODS_DAY} days"  +"%Y%m")
        xPATH_NAME="${PATH_NAME}"
        xPATH_NAME=$(echo "${xPATH_NAME}" | sed "s/<YYYYMMDD>/${DELETE_YYYYMMDD}/g")
        xPATH_NAME=$(echo "${xPATH_NAME}" | sed "s/<YYYYMM>/${DELETE_YYYYMM}/g")

        xFILE_NAME="${FILE_NAME}"
        xFILE_NAME=$(echo "${xFILE_NAME}" | sed "s/<YYYYMMDD>/${DELETE_YYYYMMDD}/g")
        xFILE_NAME=$(echo "${xFILE_NAME}" | sed "s/<YYYYMM>/${DELETE_YYYYMM}/g")

        iecho "Build command for ${xPATH_NAME} "                                       | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        if [ "${FILE_NAME}" == "REMOVE_ENTIRE_FOLDER" ];then
            echo "rm -rf ${xPATH_NAME}/"  >> ${log_detail}.cmddelete
        else
            echo "rm ${xPATH_NAME}/${xFILE_NAME}" >> ${log_detail}.cmddelete
        fi
        if [ "${EXECUTION_DAY}" == "DAILY" ];then            
            tail -1 ${log_detail}.cmddelete >> ${log_detail}.cmddelete.execute
        elif [ "${EXECUTION_DAY}" == "END_OF_MONTH" ] && [ "${CURRDATEADD1DAY_DD}" == "01" ];then 
            tail -1 ${log_detail}.cmddelete >> ${log_detail}.cmddelete.execute
        elif [ "${EXECUTION_DAY}" -eq "${CURRDATE_DD}" ];then
            tail -1 ${log_detail}.cmddelete >> ${log_detail}.cmddelete.execute
        fi
    fi
done

iecho "Build command delete success: ${log_detail}.cmddelete.execute" | tee -a ${log_process} | tee -a ${log_detail} 2>&1

if [[ "${OPTION_KEY}" == *"test"* ]];then
    iecho "Input OPTION = ${OPTION_KEY}, then not execute command"  | tee -a ${log_process} | tee -a ${log_detail} 2>&1
else
    iecho "Do delete command"
    while read rline 
    do
        iecho "${rline}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        $(${rline} >> ${log_detail} 2>&1 ) 
    done < ${log_detail}.cmddelete.execute
fi

process_log_update "COMPLETE"
process_write_screen_complete
exit 0


