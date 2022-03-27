#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Transfer_Jc.ksh
# Description    : Transfer file script control
# Parameter      : 1. AREA_CODE
#                  2. SUMMARY_NAME <PROCESS_NAME>
#                  3. PERIOD_ID
# Create Date    : 10 Dec 2015
# Author         : Gun T.
# Usage          : Ebiz_OLAP_Transfer_Jc.ksh <AREA_CODE> <FILE_PATTERN> <PERIOD_ID>
##########################################################################################

#***************************************************************************************
#  Input argument
#***************************************************************************************
#<PROCESS_NAME>|<DAILY,MONTHLY,FULLTABLE>|Tranfer To:<IMPALA,VERTICA>|<SRC_SCHEMA>.<SRC_TABLE>|<TRG_SCHEMA>.<TRG_TABLE>|<PRT_KEY>
#

AREA_CODE="${1}"
FILE_PATTERN="${2}"
PERIOD_ID="${3}"

AREA_COFIG_FILE="${PATH_CONFIG}/Ebiz_${PROJECT_CODE}_${AREA_CODE}_Configuration.ksh"

if ! [[ -f ${AREA_COFIG_FILE} ]]
then
    ERROR_MESSAGE="Configuration file not found, ${AREA_COFIG_FILE}"
    RETURN_CODE=9
    return ${RETURN_CODE}
fi

. ${AREA_COFIG_FILE}

#***************************************************************************************
#  Initialize variable
#***************************************************************************************
JOB_NAME="Transfer_Jc_${AREA_CODE}_${FILE_PATTERN}"

unset MODULE_CTRL
MODULE_CTRL[0]="Transfer_Mc_${AREA_CODE}_${FILE_PATTERN}"

unset MONTH_ID
unset MONTH_YEAR
unset MONTH_MONTH
unset MONTH_LDAY
unset MONTH_LDATE
unset MONTH_FDATE

unset PREV_MONTH_ID
unset PREV_MONTH_YEAR
unset PREV_MONTH_MONTH
unset PREV_MONTH_LDAY
unset PREV_MONTH_LDATE
unset PREV_MONTH_FDATE

unset NEXT_MONTH_ID
unset NEXT_MONTH_YEAR
unset NEXT_MONTH_MONTH
unset NEXT_MONTH_LDAY
unset NEXT_MONTH_LDATE
unset NEXT_MONTH_FDATE

unset DATE_ID
unset DATE_YEAR
unset DATE_MONTH
unset DATE_DAY
unset DATE_DATE

unset PREV_DATE_ID
unset PREV_DATE_YEAR
unset PREV_DATE_MONTH
unset PREV_DATE_DAY
unset PREV_DATE_DATE

unset NEXT_DATE_ID
unset NEXT_DATE_YEAR
unset NEXT_DATE_MONTH
unset NEXT_DATE_DAY
unset NEXT_DATE_DATE

NUM_OF_MODULE="${#MODULE_CTRL[*]}"
START_MODULE_INDEX=0
EXECUTION_ID="$$"

PATH_TEMP_DIR="${PATH_TEMP}/Transfer_Jc"
FILE_TRANSFER_CONFIG="${PATH_CONFIG}/Ebiz_${PROJECT_CODE}_${AREA_CODE}_Transfer.cfg"
LOG_FILE="${PATH_LOG}/${AREA_CODE}/${EXECUTION_ID}_${JOB_NAME}.log"

LAST_JOB_STATUS=''
FAIL_MODULE_NAME=''
JC_ERROR_MESSAGE=''
JC_RETURN_CODE=0
ERROR_MESSAGE=''
RETURN_CODE=0

#***************************************************************************************
#  Outbound configuration variable
#***************************************************************************************
TARGET_PATH=''
TXF_TYPE=''
TXF_FILE_NAME=''
SOURCE_SCHEMA=''
SOURCE_TABLE=''
TARGET_SCHEMA=''
TARGET_TABLE=''
COLUMN_KEY=''

Func_Create_Directory "${PATH_TEMP_DIR}/${AREA_CODE}"
Func_Create_Directory "${PATH_LOG}/${AREA_CODE}"

#****************************************************************************************
# Function Name        : Func_Set_Transfer_Property
# Function Description : Setup outbound step
#****************************************************************************************
Func_Set_Transfer_Property()
{
    v_error_message=''
    v_return_code=0
    v_config_record=''

#<PROCESS_NAME>|<DAILY,MONTHLY,FULLTABLE>|Tranfer To:<IMPALA,VERTICA>|<SRC_SCHEMA>.<SRC_TABLE>|<TRG_SCHEMA>.<TRG_TABLE>|<PRT_KEY>

    if [[ -f ${FILE_TRANSFER_CONFIG} ]]
    then
        v_config_record=$(cat ${FILE_TRANSFER_CONFIG} | cut -f1 -d'#' | sed s/' '//g | while read -r v_file_record
        do
            v_file_pattern=`echo ${v_file_record} | awk -F'|' '{print $1}'`
            if [[ "${v_file_pattern}" == "${FILE_PATTERN}" ]]
            then
                echo "${v_file_record}"
                break;
            fi
        done);

        if [[ "${v_config_record}" == "" ]]
        then
            v_error_message="Cannot find configuration for ${FILE_PATTERN}, Please check ${FILE_TRANSFER_CONFIG}"
            v_return_code=9
        fi
    else
        v_error_message="Outbound configuration file not exist, ${FILE_TRANSFER_CONFIG}"
        v_return_code=9
    fi

    if [[ ${v_return_code} -eq 0 ]]
    then
        TXF_TYPE=`echo "${v_config_record}" | cut -f2 -d'|'`
    fi

    if [[ ${v_return_code} -eq 0 ]]
    then
        if [[ ( ${TXF_TYPE} != 'DAILY' ) && ( ${TXF_TYPE} != 'MONTHLY' ) && ( ${TXF_TYPE} != 'FULLTABLE' ) ]]
        then
            v_error_message="Unknow transfer type '${TXF_TYPE}', Please check ${FILE_TRANSFER_CONFIG}"
            v_return_code=9
        else
            case ${TXF_TYPE} in
                'DAILY') Func_Validate_DateID ${PERIOD_ID} ;;
                'MONTHLY') Func_Validate_MonthID ${PERIOD_ID} ;;
            esac

            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"

            if [[ ${v_return_code} -eq 0 ]]
            then
                if [[ ${TXF_TYPE} == 'DAILY' ]]
                then
                    DATE_ID="${PERIOD_ID}"
                    MONTH_ID=`echo "${PERIOD_ID}" | cut -c1-6`
                elif [[ ${TXF_TYPE} == 'MONTHLY' ]]
                then
                    DATE_ID="${PERIOD_ID}01"
                    ## MONTH_ID="${PERIOD_ID}"
                    MONTH_ID=`echo "${PERIOD_ID}" | cut -c1-6`
                else
                    DATE_ID=$(date +'%Y%m%d')
                    MONTH_ID=$(date +'%Y%m')
                fi

                Func_Update_PMonth_List ${MONTH_ID}
                Func_Update_NMonth_List ${MONTH_ID}
                Func_Update_PDate_List ${DATE_ID}
                Func_Update_NDate_List ${DATE_ID}

                MONTH_YEAR="${PREV_MONTH_YEAR[0]}"
                MONTH_MONTH="${PREV_MONTH_MONTH[0]}"
                MONTH_LDAY="${PREV_MONTH_LDAY[0]}"
                MONTH_LDATE="${PREV_MONTH_LDATE[0]}"
                MONTH_FDATE="${PREV_MONTH_FDATE[0]}"

                DATE_YEAR="${PREV_DATE_YEAR[0]}"
                DATE_MONTH="${PREV_DATE_MONTH[0]}"
                DATE_DAY="${PREV_DATE_DAY[0]}"
                DATE_DATE="${PREV_DATE_DATE[0]}"
            fi
        fi
    fi

    #<PROCESS_NAME>|<DAILY,MONTHLY,FULLTABLE>|Tranfer To:<IMPALA,VERTICA>|<SRC_SCHEMA>.<SRC_TABLE>|<TRG_SCHEMA>.<TRG_TABLE>|<PRT_KEY>
    if [[ ${v_return_code} -eq 0 ]]
    then
        TRANSFER_TO=`echo "${v_config_record}"   | cut -f3 -d'|'`
        SOURCE_SCHEMA=`echo "${v_config_record}" | cut -f4 -d'|' |cut -f1 -d'.'`
        SOURCE_TABLE=`echo "${v_config_record}"  | cut -f4 -d'|' |cut -f2 -d'.'`
        TARGET_SCHEMA=`echo "${v_config_record}" | cut -f5 -d'|' |cut -f1 -d'.'`
        TARGET_TABLE=`echo "${v_config_record}"  | cut -f5 -d'|' |cut -f2 -d'.'`
        PRT_KEY=`echo "${v_config_record}"       | cut -f6 -d'|'`
    fi

    if [[ ( "${TRANSFER_TO}" == "" ) && ( ${v_return_code} -eq 0 ) ]]
    then
        v_error_message="The TRANSFER_TO(IMPALA,VERTICA) doesn't exist, Please check ${FILE_TRANSFER_CONFIG}"
        v_return_code=9
    fi

    if [[ ( "${SOURCE_SCHEMA}" == "" ) && ( ${v_return_code} -eq 0 ) ]]
    then
        v_error_message="The SOURCE_SCHEMA doesn't exist, Please check ${FILE_TRANSFER_CONFIG}"
        v_return_code=9
    fi

    if [[ ( "${SOURCE_TABLE}" == "" ) && ( ${v_return_code} -eq 0 ) ]]
    then
        v_error_message="The SOURCE_TABLE doesn't exist, Please check ${FILE_TRANSFER_CONFIG}"
        v_return_code=9
    fi

    if [[ ( "${TARGET_SCHEMA}" == "" ) && ( ${v_return_code} -eq 0 ) ]]
    then
        v_error_message="The TARGET_SCHEMA doesn't exist, Please check ${FILE_TRANSFER_CONFIG}"
        v_return_code=9
    fi
    
    if [[ ( "${TARGET_TABLE}" == "" ) && ( ${v_return_code} -eq 0 ) ]]
    then
        v_error_message="The TARGET_TABLE doesn't exist, Please check ${FILE_TRANSFER_CONFIG}"
        v_return_code=9
    fi

    if [[ ( "${PRT_KEY}" == "" ) && ( ${v_return_code} -eq 0 ) && ( ${TXF_TYPE} != 'FULLTABLE' ) ]]
    then
        v_error_message="The PRT_KEY doesn't exist, Please check ${FILE_TRANSFER_CONFIG}"
        v_return_code=9
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}


#*****************************************************************************************
# Function Name        : Func_Transfer_Module
# Function Description : Transfer module
# Parameter            : N/A
#*****************************************************************************************
Func_Transfer_Module()
{
    v_error_message=''
    v_return_code=0

    v_common="${AREA_CODE}:${FILE_PATTERN}:${TXF_TYPE}:${PERIOD_ID}:${PRT_KEY}"
    v_source="${SOURCE_SCHEMA}.${SOURCE_TABLE}"
    v_target="${TARGET_SCHEMA}.${TARGET_TABLE}"
	
    . ${PATH_ENGINE}/Ebiz_OLAP_Transfer_Mc.ksh "${v_common}" "${v_source}" "${v_target}" "${TRANSFER_TO}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Transfer_Job_Control
# Function Description : Transfer Control.
# Parameter            : N/A
#*****************************************************************************************
Func_Transfer_Job_Control()
{
    v_module_error=''
    v_module_return=0
    v_exec_module=${START_MODULE_INDEX}

    while [[ ${v_exec_module} -lt ${NUM_OF_MODULE} ]]
    do
        v_module_error=''
        v_module_return=0

        case ${v_exec_module} in
            0) Func_Transfer_Module ;;
        esac

        v_module_error="${ERROR_MESSAGE}"
        v_module_return="${RETURN_CODE}"

        if [[ ${v_module_return} -eq 9 ]]
        then
            break;
        fi

        v_exec_module=`expr ${v_exec_module} + 1`

        PATH_TEMP_DIR="${PATH_TEMP}/Transfer_Jc"
    done

    PATH_TEMP_DIR="${PATH_TEMP}/Transfer_Jc"
    ERROR_MESSAGE="${v_module_error}"
    RETURN_CODE="${v_module_return}"
    return ${v_module_return}
}


#***************************************************************************************
#  Main Program
#***************************************************************************************
Func_Set_Transfer_Property
if [[ ${RETURN_CODE} -eq 9 ]]
then
	Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "${SOURCE_SCHEMA}.${SOURCE_TABLE}" "${TARGET_SCHEMA}.${TARGET_TABLE}" "${LOG_FILE}" "DATA_TRANSFER"
    Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
    return ${RETURN_CODE}
fi

##Detail function in file - Helper_Function
Func_Initial_Job_Control "${AREA_CODE}" "${JOB_NAME}"
if [[ ${RETURN_CODE} -eq 9 ]]
then
    Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "${SOURCE_SCHEMA}.${SOURCE_TABLE}" "${TARGET_SCHEMA}.${TARGET_TABLE}" "${LOG_FILE}" "DATA_TRANSFER"
    Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
    return ${RETURN_CODE}
else
    EXECUTION_ID=`echo "${RESULT_VALUE}" | cut -f1 -d','`
    LAST_JOB_STATUS=`echo "${RESULT_VALUE}" | cut -f2 -d','`
    TMP_LOG="${LOG_FILE}"
    LOG_FILE="${PATH_LOG}/${AREA_CODE}/${EXECUTION_ID}_${JOB_NAME}.log"

    ## Get IMP_HOST from Func Load Balancing ##
    #if [[ "${TRANSFER_TO}" == "IMPALA" ]]
    ##then
    #    Func_Get_Impala_Host "${EXECUTION_ID}"
    #    if [[ ${RETURN_CODE} -ne 9 ]] && [[ "${RESULT_VALUE}" != '' ]]
    #    then
    #        IMP_HOST="${RESULT_VALUE}"
    #    else
    #        RETURN_CODE=9
    #        if [[ "${ERROR_MESSAGE}" == '' ]]
    #        then
    #            ERROR_MESSAGE='Can not Get Imapala Host.!'
    #        fi
    #    fi
    #fi

    Func_Rename_File "${TMP_LOG}" "${LOG_FILE}"
    > ${LOG_FILE}

    Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "${SOURCE_SCHEMA}.${SOURCE_TABLE}" "${TARGET_SCHEMA}.${TARGET_TABLE}" "${LOG_FILE}" "DATA_TRANSFER"
fi

if [[ "${LAST_JOB_STATUS}" == "F" ]]
then
    ##Detail function in file - Control_Status
    Func_Get_Failure_Module "${EXECUTION_ID}" "${JOB_NAME}"

    if [[ ${RETURN_CODE} -ne 9 ]]
    then
        FAIL_MODULE_NAME="${RESULT_VALUE}"
        START_MODULE_INDEX=0

        while [[ ${START_MODULE_INDEX} -lt ${NUM_OF_MODULE} ]]
        do
            if [[ "${MODULE_CTRL[${START_MODULE_INDEX}]}" == "${FAIL_MODULE_NAME}" ]]
            then
                Func_PrintInfo_Failure_Step "${EXECUTION_ID}" "${JOB_NAME}" "${MODULE_CTRL[${START_MODULE_INDEX}]}" "N/A"
                break;
            fi

            START_MODULE_INDEX=`expr ${START_MODULE_INDEX} + 1`
        done;

        if [[ ${START_MODULE_INDEX} -ge ${NUM_OF_MODULE} ]]
        then
            START_MODULE_INDEX=0
        fi
    else
        Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
    fi
fi

JC_ERROR_MESSAGE="${ERROR_MESSAGE}"
JC_RETURN_CODE="${RETURN_CODE}"

if [[ ${RETURN_CODE} -ne 9 ]]
then
    Func_Transfer_Job_Control
    JC_ERROR_MESSAGE="${ERROR_MESSAGE}"
    JC_RETURN_CODE="${RETURN_CODE}"
fi

case ${RETURN_CODE} in
    0) JOB_STATUS='C' ;;
    5) JOB_STATUS='W' ;;
    9) JOB_STATUS='F' ;;
esac

Func_Update_End_Job "${EXECUTION_ID}" "${JOB_NAME}" "N/A" "N/A" "${JOB_STATUS}"

ERROR_MESSAGE="${JC_ERROR_MESSAGE}"
RETURN_CODE="${JC_RETURN_CODE}"
return ${RETURN_CODE}
