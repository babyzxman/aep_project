#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Master_Control.ksh                                          #
# Description    : Job master control script                                             #
# Parameter      : Process configuration file name                                       #
# Version        : Version 1.0                                                           #
# Create Date    : 12-FEB-2020                                                           #
# Author         : Gun Thep-injai                                                        #
# Usage          : Ebiz_OLAP_Master_Control.ksh <CONFIG_FILE_NAME>                       #
#----------------------------------------------------------------------------------------#
# CHANGED REVISION                                                                       #
# 2022-02-21     : Sunisa N. Add step to clear log status If process succeed             #
##########################################################################################

. ${HOME}/setpath.sh 

#*****************************************************************************************
#  Project veriable
#*****************************************************************************************
export PROJECT_CODE='OLAP'
export PROJECT_PATH="${PATH_OLAP_PROJECT}"

export ERROR_MESSAGE=''
export RETURN_CODE=0
export EXECUTION_ID=0

#*****************************************************************************************
#  Include configuration file and helper function
#*****************************************************************************************
. ${PROJECT_PATH}/config/Ebiz_${PROJECT_CODE}_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_${PROJECT_CODE}_Helper_Function.ksh
. ${PATH_ENGINE}/Ebiz_${PROJECT_CODE}_Control_Status.ksh

#*****************************************************************************************
#  Initial variable
#*****************************************************************************************
ETL_CONFIG_FILE=`echo "${1}" | sed s/' '/''/g`
SUM_PERIOD_ID=`echo "${2}" | sed s/' '/''/g`
ETL_CONFIG_NAME=`echo "${ETL_CONFIG_FILE}" | awk -F\. '{print $1}'`
SCRIPT_PREFIX="Ebiz_${PROJECT_CODE}"
SYSTEM_TIMESTAMP="$(date +'%Y%m%d_%H%M%S')"

#*****************************************************************************************
#  Log variable
#*****************************************************************************************
ETL_SCREEN_LOG="${PATH_LOG}/Screen_${PROJECT_CODE}_${ETL_CONFIG_NAME}_${SYSTEM_TIMESTAMP}.log"
ETL_MASTER_LOG="${PATH_LOG}/master/Master_Control_${PROJECT_CODE}_${ETL_CONFIG_NAME}_${SYSTEM_TIMESTAMP}.log"
ETL_STATUS_LOG="${PATH_STATUS}/Ebiz_${PROJECT_CODE}_${ETL_CONFIG_NAME}.status"
ETL_SUMMARY_LOG="${PATH_STATUS}/Ebiz_${PROJECT_CODE}_${ETL_CONFIG_NAME}.summary"

#*****************************************************************************************
#  Program start
#*****************************************************************************************
PATH_TEMP_DIR="${PATH_TEMP}/Master_Control"
LOG_FILE="${ETL_MASTER_LOG}"

Func_Create_Directory "${PATH_LOG}/master"
Func_Create_Directory "${PATH_STATUS}/summary"
Func_Create_Directory "${PATH_STATUS}/complete"
Func_Create_Directory "${PATH_TEMP_DIR}"

if [[ "${SUM_PERIOD_ID}" != '' ]]
then
    RETURN_CODE=0
    Func_Validate_DateID ${SUM_PERIOD_ID}

    if [[ ${RETURN_CODE} -ne 0 ]]
    then
        RETURN_CODE=0
        Func_Validate_MonthID ${SUM_PERIOD_ID}
    fi

    if [[ ${RETURN_CODE} -eq 0 ]]
    then
        ETL_SCREEN_LOG="${PATH_LOG}/Screen_${PROJECT_CODE}_${ETL_CONFIG_NAME}_${SUM_PERIOD_ID}_${SYSTEM_TIMESTAMP}.log"
        ETL_MASTER_LOG="${PATH_LOG}/master/Master_Control_${PROJECT_CODE}_${ETL_CONFIG_NAME}_${SUM_PERIOD_ID}_${SYSTEM_TIMESTAMP}.log"
        ETL_STATUS_LOG="${PATH_STATUS}/Ebiz_${PROJECT_CODE}_${ETL_CONFIG_NAME}_${SUM_PERIOD_ID}.status"
        ETL_SUMMARY_LOG="${PATH_STATUS}/Ebiz_${PROJECT_CODE}_${ETL_CONFIG_NAME}_${SUM_PERIOD_ID}.summary"
    fi

    ERROR_MESSAGE=''
    RETURN_CODE=0
fi

if [[ -f ${MAIL_LOG_PATH}/${MAIL_LOG_FILE} ]]
then
    echo "${ETL_CONFIG_FILE}|${ETL_MASTER_LOG}|${ETL_SCREEN_LOG}|${SUM_PERIOD_ID}" >> ${MAIL_LOG_PATH}/${MAIL_LOG_FILE}
fi

SYSTEM_TIMESTAMP="$(date +'%Y-%m-%d %H:%M:%S')"
echo "##########################################################################################" | tee -a ${ETL_MASTER_LOG}
echo "##[${SYSTEM_TIMESTAMP}] : Ebiz_OLAP_Master_Control.ksh ${ETL_CONFIG_FILE}"                  | tee -a ${ETL_MASTER_LOG}
echo "##[${SYSTEM_TIMESTAMP}] : Master log- ${ETL_MASTER_LOG}"                                    | tee -a ${ETL_MASTER_LOG}

if ! [[ -f ${PATH_CONFIG}/${ETL_CONFIG_FILE} ]]
then
    Func_PrintLog_Message "Cofiguration file does not exist." "${PATH_CONFIG}/${ETL_CONFIG_FILE}" | tee -a ${ETL_MASTER_LOG}
    exit 9
else
    TMP_CONFIG_FILE="${PATH_TEMP_DIR}/$$_${ETL_CONFIG_NAME}.cfg"
    cat ${PATH_CONFIG}/${ETL_CONFIG_FILE} | grep "${SCRIPT_PREFIX}" | grep -v '#' > ${TMP_CONFIG_FILE}
    ETL_CONFIG_FILE="${TMP_CONFIG_FILE}"
fi


cd ${PATH_SCRIPT_CONTROL}
LAST_FAILURE_JOB=''
RUNNING_JOB_NAME=''

if [[ -f ${ETL_STATUS_LOG} ]]
then
    Func_Get_Last_Failure_Job

    if [[ ${RETURN_CODE} -eq 0 ]]
    then
        LAST_FAILURE_JOB="${RESULT_VALUE}"
    fi

    if [[ "${LAST_FAILURE_JOB}" == "" ]]
    then
        Func_Get_Running_Job

        if [[ ${RETURN_CODE} -eq 0 ]]
        then
            RUNNING_JOB_NAME="${RESULT_VALUE}"
        fi
    fi
else
    > ${ETL_STATUS_LOG}
    > ${ETL_SUMMARY_LOG}
fi

if [[ "${RUNNING_JOB_NAME}" != "" ]]
then
    SYSTEM_TIMESTAMP="$(date +'%Y-%m-%d %H:%M:%S')"
    echo "##[${SYSTEM_TIMESTAMP}] : Job ${RUNNING_JOB_NAME} is running..."           | tee -a ${ETL_MASTER_LOG}
    echo "##[${SYSTEM_TIMESTAMP}] : Please wait until ${RUNNING_JOB_NAME} finish."   | tee -a ${ETL_MASTER_LOG}

    Func_Delete_File "${ETL_CONFIG_FILE}"
    exit 9
fi


echo "##[${SYSTEM_TIMESTAMP}] : Screen log- ${ETL_SCREEN_LOG}"  | tee -a ${ETL_MASTER_LOG}

if [[ ( "${LAST_FAILURE_JOB}" != "" ) ]]
then
    echo "##[${SYSTEM_TIMESTAMP}] -----------------------------------------------------"      | tee -a ${ETL_MASTER_LOG}
    echo "##[${SYSTEM_TIMESTAMP}] : NOTICE    - Last failure job detected, "                  | tee -a ${ETL_MASTER_LOG}
    echo "##[${SYSTEM_TIMESTAMP}] : Job ${LAST_FAILURE_JOB} is restarting"                    | tee -a ${ETL_MASTER_LOG}

    FAILURE_JOB_FOUND='N'
    while read -r LINE_PROCESS_JOB
    do
        JOB_CMD=`echo ${LINE_PROCESS_JOB} | sed s/'.ksh'// | sed s/${SCRIPT_PREFIX}_//`
        JOB_CTRL_NAME=`echo ${JOB_CMD} |awk '{print $1"_"$2"_"$3}'`
        #echo "JOB_CTRL_NAME=${JOB_CTRL_NAME}"

        if [[ ( "${JOB_CTRL_NAME}" == "${LAST_FAILURE_JOB}" ) && ( "${FAILURE_JOB_FOUND}" == 'N' ) ]]
        then
            FAILURE_JOB_FOUND='Y'

            SYSTEM_TIMESTAMP="$(date +'%Y-%m-%d %H:%M:%S')"
            echo "##[${SYSTEM_TIMESTAMP}] -----------------------------------------------------"  | tee -a ${ETL_MASTER_LOG}
            echo "##[${SYSTEM_TIMESTAMP}] : RESTART   - ${LAST_FAILURE_JOB}"                      | tee -a ${ETL_MASTER_LOG}
            echo "##[${SYSTEM_TIMESTAMP}] : Running ..."                                          | tee -a ${ETL_MASTER_LOG}

            DB_FLG=`echo ${LINE_PROCESS_JOB} |awk '{print $4}'`
            if [[ ( "${DB_FLG}" == "I" ) || ( "${DB_FLG}" == "V" ) ]]
            then
               EXECUTE_COMMAND=`echo ${LINE_PROCESS_JOB} | awk '{print $1,$2,$3,PERIODID,$4}' PERIODID=${SUM_PERIOD_ID} |xargs`
            else
               EXECUTE_COMMAND=`echo ${LINE_PROCESS_JOB} |xargs`
            fi

            ##! EXECUTE_COMMAND=`echo ${LINE_PROCESS_JOB} |xargs` ## trim
            ##! echo ". ${PATH_ENGINE}/${EXECUTE_COMMAND} ${SUM_PERIOD_ID} >> ${ETL_SCREEN_LOG} 2>&1"
            . ${PATH_ENGINE}/${EXECUTE_COMMAND} ${SUM_PERIOD_ID} >> ${ETL_SCREEN_LOG} 2>&1
        else
            if [[ "${FAILURE_JOB_FOUND}" == 'Y' ]]
            then
                SYSTEM_TIMESTAMP="$(date +'%Y-%m-%d %H:%M:%S')"
                echo "##[${SYSTEM_TIMESTAMP}] -----------------------------------------------------"  | tee -a ${ETL_MASTER_LOG}
                echo "##[${SYSTEM_TIMESTAMP}] : EXECUTE   	- ${LINE_PROCESS_JOB}"                      | tee -a ${ETL_MASTER_LOG}
                echo "##[${SYSTEM_TIMESTAMP}] : Running ..."                                          | tee -a ${ETL_MASTER_LOG}

                DB_FLG=`echo ${LINE_PROCESS_JOB} |awk '{print $4}'`
                if [[ ( "${DB_FLG}" == "I" ) || ( "${DB_FLG}" == "V" ) ]]
                then
                   EXECUTE_COMMAND=`echo ${LINE_PROCESS_JOB} | awk '{print $1,$2,$3,PERIODID,$4}' PERIODID=${SUM_PERIOD_ID} |xargs`
                else
                   EXECUTE_COMMAND=`echo ${LINE_PROCESS_JOB} |xargs`
                fi

                ##! EXECUTE_COMMAND=`echo ${LINE_PROCESS_JOB} |xargs` ## trim
                ##! echo ". ${PATH_ENGINE}/${EXECUTE_COMMAND} ${SUM_PERIOD_ID} >> ${ETL_SCREEN_LOG} 2>&1"
                . ${PATH_ENGINE}/${EXECUTE_COMMAND} ${SUM_PERIOD_ID} >> ${ETL_SCREEN_LOG} 2>&1
            fi
        fi
	
	QVD_PROCESS=`echo ${LINE_PROCESS_JOB} |awk -F '_' '{print $3}'`

        if [[ "${FAILURE_JOB_FOUND}" == 'Y' ]]
        then
            SYSTEM_TIMESTAMP="$(date +'%Y-%m-%d %H:%M:%S')"
            if [[ ${RETURN_CODE} -eq 9 ]]
            then
                echo "##[${SYSTEM_TIMESTAMP}] : Failed(${RETURN_CODE}) - ${ERROR_MESSAGE}"  | tee -a ${ETL_MASTER_LOG}

                Func_Delete_File "${ETL_CONFIG_FILE}"
            	echo "EXECUTION_ID|${EXECUTION_ID}|${QVD_PROCESS}|${RETURN_CODE}|${ERROR_MESSAGE}|"  | tee -a ${ETL_MASTER_LOG}
                exit ${RETURN_CODE}
            else
                echo "##[${SYSTEM_TIMESTAMP}] : Finished  - Return_Code(${RETURN_CODE})"    | tee -a ${ETL_MASTER_LOG}
            fi
        fi
	
	if [ ${QVD_PROCESS} == 'Loading' ]
	then
	   TOTAL_RECORDS=${TOTAL_INSERT}
	elif [ ${QVD_PROCESS} == 'Transform' ]
	then
	   TOTAL_RECORDS=${TOTAL_OUTPUT}
	else
	   TOTAL_RECORDS=0
	fi
        
	echo "EXECUTION_ID|${EXECUTION_ID}|${QVD_PROCESS}|${RETURN_CODE}|${ERROR_MESSAGE}|${TOTAL_RECORDS}"  | tee -a ${ETL_MASTER_LOG}

    done < ${ETL_CONFIG_FILE}

    if [[ "${FAILURE_JOB_FOUND}" == 'N' ]]
    then
        SYSTEM_TIMESTAMP="$(date +'%Y-%m-%d %H:%M:%S')"
        echo "##[${SYSTEM_TIMESTAMP}] -----------------------------------------------------"         | tee -a ${ETL_MASTER_LOG}
        echo "##[${SYSTEM_TIMESTAMP}] : ERROR(-9) - Command not found in the configuration file."    | tee -a ${ETL_MASTER_LOG}
        echo "##[${SYSTEM_TIMESTAMP}] : Restart job ${LAST_FAILURE_JOB} failed."                     | tee -a ${ETL_MASTER_LOG}

        Func_Delete_File "${ETL_CONFIG_FILE}"
        exit -9 
    fi
else

    while read -r LINE_PROCESS_JOB
    do
        SYSTEM_TIMESTAMP="$(date +'%Y-%m-%d %H:%M:%S')"
        echo "##[${SYSTEM_TIMESTAMP}] -----------------------------------------------------"         | tee -a ${ETL_MASTER_LOG}
        echo "##[${SYSTEM_TIMESTAMP}] : EXECUTE   	- ${LINE_PROCESS_JOB}"                             | tee -a ${ETL_MASTER_LOG}
        echo "##[${SYSTEM_TIMESTAMP}] : Running ..."                                                 | tee -a ${ETL_MASTER_LOG}

        DB_FLG=`echo ${LINE_PROCESS_JOB} |awk '{print $4}'`
        if [[ ( "${DB_FLG}" == "I" ) || ( "${DB_FLG}" == "V" ) ]]
        then
           EXECUTE_COMMAND=`echo ${LINE_PROCESS_JOB} | awk '{print $1,$2,$3,PERIODID,$4}' PERIODID=${SUM_PERIOD_ID} |xargs`
        else
           EXECUTE_COMMAND=`echo ${LINE_PROCESS_JOB} |xargs`
        fi

        ##! EXECUTE_COMMAND=`echo ${LINE_PROCESS_JOB} |xargs`
        ##! echo ". ${PATH_ENGINE}/${EXECUTE_COMMAND} ${SUM_PERIOD_ID} >> ${ETL_SCREEN_LOG} 2>&1"
        . ${PATH_ENGINE}/${EXECUTE_COMMAND} ${SUM_PERIOD_ID} >> ${ETL_SCREEN_LOG} 2>&1

        SYSTEM_TIMESTAMP="$(date +'%Y-%m-%d %H:%M:%S')"
	QVD_PROCESS=`echo ${LINE_PROCESS_JOB} |awk -F '_' '{print $3}'`
        if [[ ${RETURN_CODE} -eq 9 ]]
        then
            echo "##[${SYSTEM_TIMESTAMP}] : Failed(${RETURN_CODE}) - ${ERROR_MESSAGE}" | tee -a ${ETL_MASTER_LOG}

            Func_Delete_File "${ETL_CONFIG_FILE}"
            echo "EXECUTION_ID|${EXECUTION_ID}|${QVD_PROCESS}|${RETURN_CODE}|${ERROR_MESSAGE}|"  | tee -a ${ETL_MASTER_LOG}
            exit ${RETURN_CODE}
        else
            echo "##[${SYSTEM_TIMESTAMP}] : Finished  - RETURN_CODE(${RETURN_CODE})"   | tee -a ${ETL_MASTER_LOG}
        fi
	if [ ${QVD_PROCESS} == 'Loading' ]
	then
	   TOTAL_RECORDS=${TOTAL_INSERT}
	elif [ ${QVD_PROCESS} == 'Transform' ]
	then
	   TOTAL_RECORDS=${TOTAL_OUTPUT}
	else
	   TOTAL_RECORDS=0
	fi
        
	echo "EXECUTION_ID|${EXECUTION_ID}|${QVD_PROCESS}|${RETURN_CODE}|${ERROR_MESSAGE}|${TOTAL_RECORDS}"  | tee -a ${ETL_MASTER_LOG}
    done < ${ETL_CONFIG_FILE}

fi

PATH_TEMP_DIR="${PATH_TEMP}/Master_Control"
LOG_FILE="${ETL_MASTER_LOG}"


#*****************************************************************************************
#  Update process status to table load control
#*****************************************************************************************
SYSTEM_TIMESTAMP="$(date +'%Y-%m-%d %H:%M:%S')"
echo "##[${SYSTEM_TIMESTAMP}] -----------------------------------------------------"  | tee -a ${ETL_MASTER_LOG}
echo "##[${SYSTEM_TIMESTAMP}] : Update status to ${TBL_LOAD_CONTROL}"                 | tee -a ${ETL_MASTER_LOG}
echo "##[${SYSTEM_TIMESTAMP}] : Running ..."                                          | tee -a ${ETL_MASTER_LOG}

STATUS_RECORD=`head ${ETL_STATUS_LOG} | wc -l`
if [[ ${STATUS_RECORD} -gt 0 ]]
then
    Func_Rename_File "${ETL_STATUS_LOG}" "${PATH_STATUS}/complete/${ETL_CONFIG_NAME}_$$_${SUM_PERIOD_ID}.dat"
    Func_Create_File "${PATH_STATUS}/complete/${ETL_CONFIG_NAME}_$$_${SUM_PERIOD_ID}.sync"
    ##! Func_Insert_LoadControl "${ETL_CONFIG_NAME}"
    
    SYSTEM_TIMESTAMP="$(date +'%Y-%m-%d %H:%M:%S')"
    if [[ ${RETURN_CODE} -eq 9 ]]
    then
        echo "##[${SYSTEM_TIMESTAMP}] : Warning(${RETURN_CODE}) - ${ERROR_MESSAGE}"       | tee -a ${ETL_MASTER_LOG}
    else
        echo "##[${SYSTEM_TIMESTAMP}] : Finished  - RETURN_CODE(${RETURN_CODE})"          | tee -a ${ETL_MASTER_LOG}
    fi
else
    echo "##[${SYSTEM_TIMESTAMP}] : Warning   - No status record." | tee -a ${ETL_MASTER_LOG}
    Func_Delete_File ${ETL_STATUS_LOG}
fi


#*****************************************************************************************
#  Update process summary to table load summary
#*****************************************************************************************
SYSTEM_TIMESTAMP="$(date +'%Y-%m-%d %H:%M:%S')"
echo "##[${SYSTEM_TIMESTAMP}] -----------------------------------------------------"  | tee -a ${ETL_MASTER_LOG}
echo "##[${SYSTEM_TIMESTAMP}] : Update load summary to ${TBL_LOAD_SUMMARY}"           | tee -a ${ETL_MASTER_LOG}
echo "##[${SYSTEM_TIMESTAMP}] : Running ..."                                          | tee -a ${ETL_MASTER_LOG}

SUMMARY_RECORD=`head ${ETL_SUMMARY_LOG} | wc -l`
if [[ ${SUMMARY_RECORD} -gt 0 ]]
then
    Func_Rename_File "${ETL_SUMMARY_LOG}" "${PATH_STATUS}/summary/${ETL_CONFIG_NAME}_$$_${SUM_PERIOD_ID}.dat"
    Func_Create_File "${PATH_STATUS}/summary/${ETL_CONFIG_NAME}_$$_${SUM_PERIOD_ID}.sync"
    ##! Func_Insert_LoadSummary "${ETL_CONFIG_NAME}"
    
    SYSTEM_TIMESTAMP="$(date +'%Y-%m-%d %H:%M:%S')"
    if [[ ${RETURN_CODE} -eq 9 ]]
    then
        echo "##[${SYSTEM_TIMESTAMP}] : Warning(${RETURN_CODE}) - ${ERROR_MESSAGE}"       | tee -a ${ETL_MASTER_LOG}
    else
        echo "##[${SYSTEM_TIMESTAMP}] : Finished  - RETURN_CODE(${RETURN_CODE})"          | tee -a ${ETL_MASTER_LOG}
    fi
else
    echo "##[${SYSTEM_TIMESTAMP}] : Warning   - No summary record."  | tee -a ${ETL_MASTER_LOG}
    Func_Delete_File ${ETL_SUMMARY_LOG}
fi

#*****************************************************************************************
#  If current process is success, process will clear log status
#*****************************************************************************************
#set -x
ETL_STATUS_FAIL=`ls ${PATH_STATUS}/Ebiz_${PROJECT_CODE}_${ETL_CONFIG_NAME}_[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9].* 2>/dev/null`
for xfile in ${ETL_STATUS_FAIL}
do
   #echo "clear status log"
   Func_Delete_File ${xfile}
done
#set +x

SYSTEM_TIMESTAMP="$(date +'%Y-%m-%d %H:%M:%S')"
echo "##[${SYSTEM_TIMESTAMP}] -----------------------------------------------------"               | tee -a ${ETL_MASTER_LOG}
echo "##[${SYSTEM_TIMESTAMP}] : Process completed."                                                | tee -a ${ETL_MASTER_LOG}
echo "##########################################################################################"  | tee -a ${ETL_MASTER_LOG}

Func_Delete_File "${ETL_CONFIG_FILE}"
## echo "$(date +'%Y-%m-%d %H:%M:%S')|${PROCESS_STDATETIME}|${PROJECT_CODE}|${ETL_JOB_AREA}|${ETL_SERVER_NAME}|${ETL_JOB_NAME}|${$}|Complete|" >> "${ETL_PROCESS_LOG}";

