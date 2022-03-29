#aep_sftp_validate.test
#> aep_sftp_validate.test; vi aep_sftp_validate.test
##################################################################################################
#
# DESCRIPTION  : Scripts validate data EDW VS AEP
# AUTHOR       : Khachonrpop Wongphakam
# CREATED DATE : 2020-09-16
# USAGE        : ksh aep_sftp_validate.sh -validatelist [VALIDATELIST FILE] -feedlist [FEEDLIST FILE] -bd [BUDATE] -config [PROG CONFIG FILE]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2020-12-02   Khachornpop W. : First creation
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
    iecho "Usage: ksh $0 -validatelist [VALIDATELIST FILE] -feedlist [FEEDLIST FILE] -bd [BUDATE] -config [PROG CONFIG FILE]" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
}


process_log_validate()
{
    STATUS="${1}"
    ENDDATETIME=$(date +'%Y-%m-%d %H:%M:%S')
    LOGFILEEND="${FEEDNAME}|${BUDATE}|${FEED_STARTDATETIME}|${ENDDATETIME}|${STATUS:-FAILED}|${SRC_DATA_FILENAME}|${no_of_source_data}|${no_of_target_data}|${no_of_source_control}|${no_of_target_control}"
    echo "${LOGFILEEND}" >> ${log_allprocess}
}

check_running_process()
{
    #This process cannot run parallel
    curr_pid=$(echo $$)
    aaa=$(ps -ef | grep ${scripname} | grep "validatelist" | grep -e " ${VALIDATELIST_INPUT} " -e " ${VALIDATELIST_INPUT}$" | grep -v " ${curr_pid} " | wc -l)
    if [ $aaa -ne 0 ];then
        ps -ef | grep ${scripname} | grep "validatelist" | grep -e " ${VALIDATELIST_INPUT} " -e " ${VALIDATELIST_INPUT}$" | grep -v " ${curr_pid} "
    else
        echo "no process running"
    fi
}

process_write_screen_complete()
{
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"         | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "    SUMMARY"         | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "    TOTAL FEED VALIDATE       : ${no_of_feed}"         | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"         | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "             VALIDATE ${VALIDATELIST_INPUT} ${BUDATE} COMPLETE"             | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"          | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    cd ${LOGDETAILPATH}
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
        "-validatelist" ) eval "VALIDATELIST_INPUT=\${$index}" ; let index=index+1 ;;
        "-feedlist" ) eval "FEEDLIST_INPUT=\${$index}" ; let index=index+1 ;;
        "-feed" ) eval "FEED_INPUT=\${$index}" ; let index=index+1 ;;
        "-bd" ) eval "BUDATE_INPUT=\${$index}" ; let index=index+1 ;;
        "-config" ) eval "CONFIG_INPUT=\${$index}" ; let index=index+1 ;;
    esac
done

PARAMETER_CHECK="NA"
if [ -z "${VALIDATELIST_INPUT}" ] && [ -z ${FEED_INPUT} ] ;then
   iecho "ERROR : Require parameter for -validatelist"
   PARAMETER_CHECK=FAILED
fi

if [ "${PARAMETER_CHECK}" == "FAILED" ] ;then
   Usage
   exit 8
fi

##################################################################################################
# SETUP PROGRAM VARIABLE
##################################################################################################
VALIDATELIST=./feedlist/${VALIDATELIST_INPUT}
VALIDATELISTNAME=$(basename ${VALIDATELIST})
FEEDLIST="xxx"
if [ -z "${FEEDLIST_INPUT}" ] ;then
    FEEDLIST=./feedlist/aep_sftp_edwdata.feedlist
else
    FEEDLIST=./feedlist/${FEEDLIST_INPUT}
fi
BUDATE=${BUDATE_INPUT}
OPTION_KEY=${OPTION_KEY_INPUT}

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

log_allprocess=${LOG_ALL_PROCESS}/${PROGRAM_NAME}.log
log_process=${LOGPROCESSPATH}/${VALIDATELISTNAME}_${BUDATE}.log
log_detail=${LOGDETAILPATH}/${VALIDATELISTNAME}_${BUDATE}_${CURRTIMESTAMP}.log
feedlist_file=${HOME_SCRIPT}/${FEEDLIST}
validate_list=${HOME_SCRIPT}/${VALIDATELIST}

#process_log_start
##################################################################################################
# MAIN PROGRAM
##################################################################################################
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"         | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "             START VALIDATE PROCESS (${PROGRAM_NAME})"             | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"          | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "INPUT PARAMETER"                             | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    VALIDATE LIST    : ${VALIDATELIST_INPUT}"           | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    FEED LIST        : ${FEEDLIST_INPUT:-NO}"           | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    FEED NAME        : ${FEED_INPUT:-NO}"           | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    BUSINESS DATE    : ${BUDATE_INPUT:-NO}"            | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "LOG ALL PROCESS  : ${log_allprocess}.latest"                        | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "LOG PROCESS      : ${log_process}"                               | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "LOG DETAIL       : ${log_detail}"                                | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "FEED CONFIG      : ${HOME_SCRIPT}/${FEEDLIST}"                                | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "VALIDATE LIST    : ${HOME_SCRIPT}/${VALIDATELIST}"                                | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1


########################################################################################################
# INITIAL ENVIRONMENT, VALIDATE AND INITIAL VARIABLE
########################################################################################################
if [ ! -f ${validate_list} ] && [ -z ${FEED_INPUT} ];then
    iecho "ERROR: ${validate_list} not found." | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    exit 8
fi
if [ -z "${BUDATE_INPUT}" ];then
    iecho "No input for -bd then use default business date for each feed" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

########################################################################################################
# STEP GET FEED and compare
########################################################################################################

let no_of_feed=0

if [ -z ${FEED_INPUT} ];then
    cp ${validate_list} ${log_detail}.validate_list
else
    echo ${FEED_INPUT} > ${log_detail}.validate_list
fi
grep -v "^#" ${log_detail}.validate_list | grep -v "^ " | grep -v "^$" |\
while read rline
do
    cd ${HOME_SCRIPT}
    FEEDNAME=$(echo ${rline} | awk -F'|' '{print $1}')
    FEEDCONFIG=$(echo ${rline} | awk -F'|' '{print $2}')

    echo FEEDNAME=$FEEDNAME >> ${log_detail} 2>&1
    echo FEEDCONFIG=$FEEDCONFIG >> ${log_detail} 2>&1

    if [ ! -z ${FEEDCONFIG} ];then
        FEEDLIST=./feedlist/${FEEDCONFIG}
    fi
    let no_of_feed=no_of_feed+1

    no_of_source_control=-1
    no_of_target_control=-1
    no_of_source_data=-1
    no_of_target_data=-1

    FEED_CONTROL_STATUS=""
    FEED_DATA_STATUS=""

    #grep "^${FEEDNAME}|" ${HOME_SCRIPT}/${FEEDLIST} >> ${log_detail}.${FEEDNAME}.feedlist

    if [ ! -z ${FEEDLIST_INPUT} ] || [ ! -z ${FEEDCONFIG} ];then
        echo ${HOME_SCRIPT}/${FEEDLIST} >> ${log_detail} 2>&1
        echo AAAAAAAAAAAAAAAAAAAAAAA >> ${log_detail} 2>&1
        grep ^${FEEDNAME}"|" ${HOME_SCRIPT}/${FEEDLIST} >> ${log_detail}.${FEEDNAME}.feedlist
    else
        echo ${HOME_SCRIPT}/${FEEDLIST} >> ${log_detail} 2>&1
        echo ${HOME_SCRIPT}/${FEEDLIST}.validatepath2 >> ${log_detail} 2>&1
        echo BBBBBBBBBBBBBBBBBBBBBB >> ${log_detail} 2>&1
        grep ^${FEEDNAME}"|" ${HOME_SCRIPT}/${FEEDLIST} >> ${log_detail}.${FEEDNAME}.feedlist
        grep ^${FEEDNAME}"|" ${HOME_SCRIPT}/${FEEDLIST}.validatepath2 >> ${log_detail}.${FEEDNAME}.feedlist
    fi


    if [ -z "${BUDATE_INPUT}" ] ;then
       #DEFAULT_BD=$(grep ^${FEEDNAME}"|" ${HOME_SCRIPT}/${FEEDLIST} | awk -F'|' '{print $16}')
       DEFAULT_BD=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $16}')
       DEFAULT_BD=${DEFAULT_BD:=-1 day}
       #BUDATE=$(date -d "${DEFAULT_BD}" +"%Y%m%d")
       EVAL_DATE=$(eval $DEFAULT_BD 2>/dev/null) 2> /dev/null
       if [ ! -z ${EVAL_DATE} ]; then
           ${BUDATE}BUDATE=$(date -d "${EVAL_DATE}" +"%Y%m%d")
       else
           BUDATE=$(date -d "${DEFAULT_BD}" +"%Y%m%d")
       fi
    fi
    BUDATE_ADD_1DAY=$(date "-d ${BUDATE} +1 day" +"%Y%m%d")
    BUDATE_MINUS_1DAY=$(date "-d ${BUDATE} -1 day" +"%Y%m%d")
    BUDATE_YYYYMM=$(date "-d ${BUDATE}" +"%Y%m")
    BUDATE_YYYYMM_MINUS_1MONTH=$(date "-d ${BUDATE} -1 month" +"%Y%m")


    sed -i "s/<YYYYMMDD>/${BUDATE}/g" ${log_detail}.${FEEDNAME}.feedlist
    sed -i "s/<YYYYMM>/${BUDATE_YYYYMM}/g" ${log_detail}.${FEEDNAME}.feedlist
    sed -i "s/<YYYYMMDD+1>/${BUDATE_ADD_1DAY}/g" ${log_detail}.${FEEDNAME}.feedlist
    sed -i "s/<YYYYMMDD-1>/${BUDATE_MINUS_1DAY}/g" ${log_detail}.${FEEDNAME}.feedlist
    sed -i "s/<YYYYMM-1>/${BUDATE_YYYYMM_MINUS_1MONTH}/g" ${log_detail}.${FEEDNAME}.feedlist

    iecho "${FEEDNAME} BD: ${BUDATE}"
    #if [ $(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | wc -l ) -ne 1 ];then
    #    iecho "    ERROR: ${FEEDNAME} have multiple line or missing in feedlist ${HOME_SCRIPT}/${FEEDLIST}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    #    process_log_validate "ERROR: ${FEEDNAME} have multiple line or missing in feedlist"
    #    continue
    #fi

    SRC_DATA_FILENAME=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $2}' | head -1)
    SRC_DATA_EXTNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $3}' | head -1)
    SRC_CONTROL_EXTNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $4}' | head -1)
    SRC_DATA_PATHNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $5}' | head -1)
    SRC_CONTROL_PATHNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $6}' | head -1)
    TGT_DATA_PATHNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $7}' | head -1)
    TGT_CONTROL_PATHNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $8}' | head -1)
    SRC_HOST_CONFIG=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $9}' | head -1)
    GROUPNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $10}' | head -1)
    CMD_ICONV=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $11}' | head -1)
    PREV_DAY_SFTP=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $12}' | head -1)
    PRE_SCRIPT=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $13}' | head -1)
    POST_SCRIPT=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $14}' | head -1)
    VALIDATE_SIZEFILE=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $15}' | head -1)
    DEFAULT_BD=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $16}' | head -1)
    SFTP_OPTION=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $17}' | head -1)
    SFTP_SUPPRESS_ERROR_FLAG=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $18}' | head -1)
    USING_COMM_ON_TGT_ONLY=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $19}' | head -1)
    USING_FILECREATEDATE=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $20}' | head -1)

    if [ -z ${FEEDLIST_INPUT} ];then
        SRC_DATA_PATHNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $5}' )
        SRC_CONTROL_PATHNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.${FEEDNAME}.feedlist | awk -F'|' '{print $6}' )
    fi

    FEED_STARTDATETIME=$(date +'%Y-%m-%d %H:%M:%S')

    control_config="${TGT_CONTROL_PATHNAME}"
    CONTROL_FLAG=NO
    if [ "${control_config}" == "NOT_SET" ];then
        CONTROL_FLAG=NO
    else
        CONTROL_FLAG=YES
    fi

    eval "SRC_HOST_CONFIG_EVAL=\$${SRC_HOST_CONFIG}"

    if [ ${CONTROL_FLAG} == "YES" ];then
        #GET LIST CONTROL FILE FROM SOURCE, output: ${log_detail}.${FEEDNAME}.control.sftp01.output
        iecho "Create list sftp control file" >> ${log_detail} 2>&1
        for xSRC_CONTROL_PATHNAME in ${SRC_CONTROL_PATHNAME}
        do
            iecho "    SRC CONTROL PATH: ${xSRC_CONTROL_PATHNAME}" >> ${log_detail} 2>&1
            echo "cd ${xSRC_CONTROL_PATHNAME}" > ${log_detail}.${FEEDNAME}.control.sftp01
            echo "ls -l ${SRC_DATA_FILENAME}${SRC_CONTROL_EXTNAME}" >> ${log_detail}.${FEEDNAME}.control.sftp01
            iecho "    Command sftp: ${log_detail}.${FEEDNAME}.control.sftp01" >> ${log_detail} 2>&1
            iecho "    Output sftp: ${log_detail}.${FEEDNAME}.control.sftp01.output" >> ${log_detail} 2>&1
            sftp -b ${log_detail}.${FEEDNAME}.control.sftp01 ${SRC_HOST_CONFIG_EVAL} >> ${log_detail}.${FEEDNAME}.control.sftp01.output 2>>${log_detail}
        done


        #GET LIST CONTROL FILE FROM TARGET, output:${log_detail}.control.sftp01.output02.onlyfilename
        iecho "    List control filename on TGT_PATH: ${log_detail}.${FEEDNAME}.listcontrolfileontarget" >> ${log_detail} 2>&1
        cd "${TGT_CONTROL_PATHNAME}"
        find  -name "${SRC_DATA_FILENAME}${SRC_CONTROL_EXTNAME}" | awk -F'/' '{print $2}' | sort -u > ${log_detail}.${FEEDNAME}.listcontrolfileontarget
        #ls -1 ${SRC_DATA_FILENAME}${SRC_CONTROL_EXTNAME} | sort -u > ${log_detail}.${FEEDNAME}.listcontrolfileontarget
        cd - >> /dev/null
        iecho "    List control filename on SRC_PATH: ${log_detail}.${FEEDNAME}.control.sftp01.output02.onlyfilename" >> ${log_detail} 2>&1
        grep '^-' ${log_detail}.${FEEDNAME}.control.sftp01.output | awk '{print $NF}'| sort -u > ${log_detail}.${FEEDNAME}.control.sftp01.output02.onlyfilename

        comm -23 ${log_detail}.${FEEDNAME}.control.sftp01.output02.onlyfilename ${log_detail}.${FEEDNAME}.listcontrolfileontarget | sort -u  > ${log_detail}.${FEEDNAME}.listgetcontrolfile
        iecho "    List get file ${log_detail}.${FEEDNAME}.listgetcontrolfile" >> ${log_detail} 2>&1

        no_of_source_control=$(wc -l ${log_detail}.${FEEDNAME}.control.sftp01.output02.onlyfilename | awk '{print $1}')
        no_of_target_control=$(wc -l ${log_detail}.${FEEDNAME}.listcontrolfileontarget | awk '{print $1}')
    fi

    #GET LIST DATA FILE FROM SOURCE, output: ${log_detail}.${FEEDNAME}.data.sftp01.output
    iecho "Create list sftp data file" >>  ${log_detail} 2>&1

    for xSRC_DATA_PATHNAME in ${SRC_DATA_PATHNAME}
    do
        iecho "    SRC DATA PATH: ${xSRC_DATA_PATHNAME}" >> ${log_detail} 2>&1
        echo "cd ${xSRC_DATA_PATHNAME}" > ${log_detail}.${FEEDNAME}.data.sftp01
        echo "ls -l ${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME}" >> ${log_detail}.${FEEDNAME}.data.sftp01
        iecho "    Command sftp: ${log_detail}.${FEEDNAME}.data.sftp01" >> ${log_detail} 2>&1
        iecho "    Output sftp: ${log_detail}.${FEEDNAME}.data.sftp01.output" >> ${log_detail} 2>&1
        sftp -b ${log_detail}.${FEEDNAME}.data.sftp01 ${SRC_HOST_CONFIG_EVAL} >> ${log_detail}.${FEEDNAME}.data.sftp01.output 2>>${log_detail}
    done

    #GET LIST DATA FILE FROM TARGET, output:${log_detail}.data.sftp01.output02.onlyfilename
    iecho "    List data filename on TGT_PATH: ${log_detail}.${FEEDNAME}.listdatafileontarget" >>  ${log_detail} 2>&1
    cd "${TGT_DATA_PATHNAME}" 2>>${log_detail}
    find  -name "${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME}" | awk -F'/' '{print $2}' | sort -u > ${log_detail}.${FEEDNAME}.listdatafileontarget
    #ls -1 ${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME} | sort -u > ${log_detail}.${FEEDNAME}.listdatafileontarget
    cd - >> /dev/null
    iecho "    List data filename on SRC_PATH: ${log_detail}.${FEEDNAME}.data.sftp01.output02.onlyfilename" >>  ${log_detail} 2>&1
    grep '^-' ${log_detail}.${FEEDNAME}.data.sftp01.output | awk '{print $NF}'| sort -u > ${log_detail}.${FEEDNAME}.data.sftp01.output02.onlyfilename

    comm -23 ${log_detail}.${FEEDNAME}.data.sftp01.output02.onlyfilename ${log_detail}.${FEEDNAME}.listdatafileontarget | sort -u  > ${log_detail}.${FEEDNAME}.listgetdatafile
    iecho "    List get file ${log_detail}.${FEEDNAME}.listgetdatafile" >>  ${log_detail} 2>&1

    no_of_source_data=$(wc -l ${log_detail}.${FEEDNAME}.data.sftp01.output02.onlyfilename | awk '{print $1}')
    no_of_target_data=$(wc -l ${log_detail}.${FEEDNAME}.listdatafileontarget | awk '{print $1}')

    #UPDATE LOG

    if [ -f ${log_detail}.${FEEDNAME}.listgetcontrolfile ];then
        if [ $(wc -l ${log_detail}.${FEEDNAME}.listgetcontrolfile | awk '{print $1}') -eq 0 ];then
            iecho "    All control files already SFTP: ${no_of_source_control}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        else
            iecho "    FAILED: Some control file not sftp, missing file in ${log_detail}.${FEEDNAME}.listgetcontrolfile" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
            FEED_CONTROL_STATUS="CONTROL FILE MISSING"
        fi
    fi
    if [ $(wc -l ${log_detail}.${FEEDNAME}.listgetdatafile | awk '{print $1}') -eq 0 ];then
        iecho "    All data files already SFTP: ${no_of_source_data}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    else
        iecho "    FAILED: Some data file not sftp, missing file in ${log_detail}.${FEEDNAME}.listgetdatafile" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        FEED_DATA_STATUS="DATA FILE MISSING"
    fi

    if [ "${FEED_CONTROL_STATUS}${FEED_DATA_STATUS}" == "" ];then
        process_log_validate "COMPLETE"
    else
        iecho "    HINT: ksh /gfs_landing1/dtac/aepsftp/aep_sftp_edwdata.sh -feed ${FEEDNAME} -bd ${BUDATE} -option USING_COMM_ON_TGT_ONLY=Y" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
        process_log_validate "FAILED: ${FEED_DATA_STATUS}/${FEED_CONTROL_STATUS}"
    fi
done
process_write_screen_complete
awk -F"|" '{A[$1$2]=$0}END{for (i in A){print A[i]}}' ${log_allprocess} > ${log_allprocess}.latest

chmod 777  ${log_allprocess}.latest


