#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Loading_Jc.ksh
# Description    : Loading job control
# Parameter      : 1. AREA_CODE
#                  2. SUMMARY_NAME (PROCESS_NAME)
#                  3. PERIOD_ID
#                  4. DB_CONN
# Create Date    : 12-FEB-2020                                                           #
# Author         : Gun Thep-injai                                                        #
# Usage          : Ebiz_OLAP_Loading_Jc.ksh <AREA_CODE> <SUMMARY_NAME> <PERIOD_ID>
##########################################################################################

#***************************************************************************************
#  Input argument
#***************************************************************************************
AREA_CODE="${1}"
SUMMARY_NAME=`echo "${2}" | awk -F':' '{print $1}' | sed s/' '//g`
SUMMARY_EXT=`echo "${2}"  | awk -F':' '{print $2}' | sed s/' '//g`
PERIOD_ID="${3}"
DB_CONN="${4}"

case ${DB_CONN} in
  "I") export DB_RUNNING="IMPALA"  ;;
  "V") export DB_RUNNING="VERTICA" ;;
esac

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
# unset JOB_NAME
# JOB_NAME="${SUMMARY_NAME}"
JOB_NAME="Loading_Jc_${AREA_CODE}_${SUMMARY_NAME}"

unset PROCESS_NAME
PROCESS_NAME="${SUMMARY_NAME}"
FRMWRK_DATE_DATE="${DATE_DATE}"

unset MODULE_CTRL
MODULE_CTRL[0]="Loading_Mc_${AREA_CODE}_${SUMMARY_NAME}"

unset CYCLE_NO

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

if [[ "${SUMMARY_EXT}" != "" ]]
then
    MODULE_CTRL[0]="Loading_Mc_${AREA_CODE}_${SUMMARY_NAME}:${SUMMARY_EXT}"
fi

NUM_OF_MODULE="${#MODULE_CTRL[*]}"
START_MODULE_INDEX=0
EXECUTION_ID="$$"

PATH_TEMP_DIR="${PATH_TEMP}/Loading_Jc"
FILE_LOADING_CONFIG="${PATH_CONFIG}/Ebiz_${PROJECT_CODE}_${AREA_CODE}_Loading.cfg"
LOG_FILE="${PATH_LOG}/${AREA_CODE}/${EXECUTION_ID}_${JOB_NAME}.log"

LAST_JOB_STATUS=''
FAIL_MODULE_NAME=''
JC_ERROR_MESSAGE=''
JC_RETURN_CODE=0
ERROR_MESSAGE=''
RETURN_CODE=0

#***************************************************************************************
#  Loading config variable
#***************************************************************************************
TARGET_SCHEMA=''
TARGET_TABLE=''
RTG_TABLE_NAME=''
LOAD_METHOD=''
KEY1_COLUMN=''
KEY2_COLUMN=''
KEY3_COLUMN=''
KEY4_COLUMN=''

Func_Create_Directory "${PATH_TEMP_DIR}"
Func_Create_Directory "${PATH_LOG}/${AREA_CODE}"

#*****************************************************************************************
# Function Name        : Func_Set_Loading_Property
# Function Description : Read and set loading config variable
# Parameter            : No
#*****************************************************************************************
Func_Set_Loading_Property()
{
    v_error_message=''
    v_return_code=0
    v_config_record=''
    v_file=${PATH_TEMP_DIR}/tmpOLAPLoading.$$   
    if [[ -f ${FILE_LOADING_CONFIG} ]]
    then
        cat ${FILE_LOADING_CONFIG} | cut -f1 -d'#' | sed s/' '//g | grep ^"${SUMMARY_NAME}|" > ${v_file}
        while read -r v_file_record
        do
            v_config_record="${v_file_record}"
            break;
        done < ${v_file}

        rm -f ${v_file}

        if [[ "${v_config_record}" == "" ]]
        then
            v_error_message="Cannot find configuration ${SUMMARY_NAME}, Please check ${FILE_LOADING_CONFIG}"
            v_return_code=9
        fi
    else
        v_error_message="Loading configuration file not exist, ${FILE_LOADING_CONFIG}"
        v_return_code=9
    fi

    if [[ ${v_return_code} -eq 0 ]]
    then
        LOAD_METHOD=`echo "${v_config_record}"   | cut -f2 -d'|' | tr '[a-z]' '[A-Z]'`
        TARGET_SCHEMA=`echo "${v_config_record}" | cut -f3 -d'|' | tr '[A-Z]' '[a-z]'`
        TARGET_TABLE=`echo "${v_config_record}"  | cut -f4 -d'|' | tr '[A-Z]' '[a-z]'`
        KEY1_COLUMN=`echo "${v_config_record}"   | cut -f5 -d'|' | tr '[A-Z]' '[a-z]'`
        KEY2_COLUMN=`echo "${v_config_record}"   | cut -f6 -d'|' | tr '[A-Z]' '[a-z]'`
        KEY3_COLUMN=`echo "${v_config_record}"   | cut -f7 -d'|' | tr '[A-Z]' '[a-z]'`
        KEY4_COLUMN=`echo "${v_config_record}"   | cut -f8 -d'|' | tr '[A-Z]' '[a-z]'`

        if [[ "${SUMMARY_EXT}" != '' ]]
        then
            RTG_TABLE_NAME=`echo "${TARGET_TABLE}_${AREA_CODE}_${SUMMARY_EXT}" | tr '[A-Z]' '[a-z]'`
        else
            RTG_TABLE_NAME=`echo "${TARGET_TABLE}_${AREA_CODE}" | tr '[A-Z]' '[a-z]'`
        fi

    fi

    if [[ "${TARGET_SCHEMA}" == "" ]]
    then
        v_error_message="No target schema specified."
        v_return_code=9
    fi

    if [[ ${v_return_code} -eq 0 ]]
    then
        if [[ "${LOAD_METHOD}" == "INSERT_ONLY" ]]
        then
            v_error_message=""
            v_return_code=0
        elif [[ "${LOAD_METHOD}" == "DELETE_INSERT" ]]
        then
            v_error_message=""
            v_return_code=0
        elif [[ "${LOAD_METHOD}" == "TRUNCATE_INSERT" ]]
        then
            v_error_message=""
            v_return_code=0
        elif [[ "${LOAD_METHOD}" == "UPDATE_INSERT" ]]
        then
            if [[ "${KEY1_COLUMN}" == "" ]]
            then
                v_error_message="No primary key specified."
                v_return_code=9
            fi
        elif [[ "${LOAD_METHOD}" == "UPDATE_INSERT2" ]]
        then
            if [[ "${KEY1_COLUMN}" == "" ]]
            then
                v_error_message="No primary key specified."
                v_return_code=9
            fi
        elif [[ "${LOAD_METHOD}" == "DAILY_SUMMARY" ]]
        then
            if [[ "${KEY1_COLUMN}" == "" ]]
            then
                v_error_message="No Date_ID column specified."
                v_return_code=9
            fi
        elif [[ "${LOAD_METHOD}" == "MONTHLY_SUMMARY" ]]
        then
            if [[ "${KEY1_COLUMN}" == "" ]]
            then
                v_error_message="No Month_ID column specified."
                v_return_code=9
            fi
        elif [[ "${LOAD_METHOD}" == "HISTORY_INSERT" ]]
        then
            if [[ "${KEY1_COLUMN}" == "" ]]
            then
                v_error_message="No observe column specified."
                v_return_code=9
            elif [[ "${KEY2_COLUMN}" == "" ]]
            then
                v_error_message="No status column specified."
                v_return_code=9
            fi
        else
            v_error_message="Loading method '${LOAD_METHOD}' is unknowable."
            v_return_code=9
        fi
    fi

    if [[ ${v_return_code} -eq 0 ]]
    then
        if [[ ( "${LOAD_METHOD}" == 'DAILY_SUMMARY' ) || ( "${LOAD_METHOD}" == 'MONTHLY_SUMMARY' ) ]]
        then
            case ${LOAD_METHOD} in
                'DAILY_SUMMARY') Func_Validate_DateID ${PERIOD_ID} ;;
                'MONTHLY_SUMMARY') Func_Validate_MonthID ${PERIOD_ID} ;;
            esac

            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"

            if [[ ${v_return_code} -eq 0 ]]
            then
                if [[ ${LOAD_METHOD} == 'DAILY_SUMMARY' ]]
                then
                    DATE_ID="${PERIOD_ID}"
                    MONTH_ID=`echo "${PERIOD_ID}" | cut -c1-6`
                elif [[ ${LOAD_METHOD} == 'MONTHLY_SUMMARY' ]]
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
                Func_Bill_Cycle ${DATE_ID}

                CYCLE_NO="${BC_CYCLE_NO}"
                MONTH_YEAR="${PREV_MONTH_YEAR[0]}"
                MONTH_MONTH="${PREV_MONTH_MONTH[0]}"
                MONTH_LDAY="${PREV_MONTH_LDAY[0]}"
                MONTH_LDATE="${PREV_MONTH_LDATE[0]}"
                MONTH_FDATE="${PREV_MONTH_FDATE[0]}"

                DATE_YEAR="${PREV_DATE_YEAR[0]}"
                DATE_MONTH="${PREV_DATE_MONTH[0]}"
                DATE_DAY="${PREV_DATE_DAY[0]}"
                DATE_DATE="${PREV_DATE_DATE[0]}"
                FRMWRK_DATE_DATE="${PREV_DATE_DATE[0]}"
            fi
        fi
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}


#*****************************************************************************************
# Function Name        : Func_Loading_Module
# Function Description : Loading file into a table
# Parameter            : N/A
#*****************************************************************************************
Func_Loading_Module()
{
    v_error_message=''
    v_return_code=0

    if [[ "${DB_RUNNING}" == "IMPALA" ]]
    then
    . ${PATH_ENGINE}/Ebiz_${PROJECT_CODE}_Loading_Impala_Mc.ksh "${AREA_CODE}" "${SUMMARY_NAME}" "${PERIOD_ID}"
    else
    . ${PATH_ENGINE}/Ebiz_${PROJECT_CODE}_Loading_Vertica_Mc.ksh "${AREA_CODE}" "${SUMMARY_NAME}" "${PERIOD_ID}" "${SUMMARY_EXT}"
    fi

    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Loading_Job_Control
# Function Description : Loading transition control.
# Parameter            : N/A
#*****************************************************************************************
Func_Loading_Job_Control()
{
    v_module_error=''
    v_module_return=0
    v_exec_module=${START_MODULE_INDEX}

    while [[ ${v_exec_module} -lt ${NUM_OF_MODULE} ]]
    do
        v_module_error=''
        v_module_return=0

        case ${v_exec_module} in
            0) Func_Loading_Module ;;
        esac

        v_module_error="${ERROR_MESSAGE}"
        v_module_return="${RETURN_CODE}"

        if [[ ${v_module_return} -eq 9 ]]
        then
            break;
        fi

        v_exec_module=`expr ${v_exec_module} + 1`

        PATH_TEMP_DIR="${PATH_TEMP}/Loading_Jc"
    done

    PATH_TEMP_DIR="${PATH_TEMP}/Loading_Jc"
    ERROR_MESSAGE="${v_module_error}"
    RETURN_CODE="${v_module_return}"
    return ${v_module_return}
}

#***************************************************************************************
#  Main Program
#***************************************************************************************
Func_Set_Loading_Property
if [[ ${RETURN_CODE} -eq 9 ]]
then
    Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "N/A" "N/A" "${LOG_FILE}" "${DB_RUNNING}"
    Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
    return ${RETURN_CODE}
fi

Func_Initial_Job_Control "${AREA_CODE}" "${JOB_NAME}"
if [[ ${RETURN_CODE} -eq 9 ]]
then
    if [[ "${SUMMARY_EXT}" != "" ]]
    then
        Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "${LOAD_METHOD}" "${TARGET_SCHEMA}.${TARGET_TABLE}:${SUMMARY_EXT}" "${LOG_FILE}" "${DB_RUNNING}"
    else
        Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "${LOAD_METHOD}" "${TARGET_SCHEMA}.${TARGET_TABLE}" "${LOG_FILE}" "${DB_RUNNING}"
    fi

    Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
    return ${RETURN_CODE}
else
    EXECUTION_ID=`echo "${RESULT_VALUE}" | cut -f1 -d','`
    LAST_JOB_STATUS=`echo "${RESULT_VALUE}" | cut -f2 -d','`
    TMP_LOG="${LOG_FILE}"
    LOG_FILE="${PATH_LOG}/${AREA_CODE}/${EXECUTION_ID}_${JOB_NAME}.log"

    ## Get IMP_HOST from Func Load Balancing ##
    #if [[ "${DB_RUNNING}" == "IMPALA" ]]
    #then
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

    if [[ "${SUMMARY_EXT}" != "" ]]
    then
        Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "${LOAD_METHOD}" "${TARGET_SCHEMA}.${TARGET_TABLE}:${SUMMARY_EXT}" "${LOG_FILE}" "${DB_RUNNING}"
    else
        Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "${LOAD_METHOD}" "${TARGET_SCHEMA}.${TARGET_TABLE}" "${LOG_FILE}" "${DB_RUNNING}"
    fi
fi

if [[ "${LAST_JOB_STATUS}" == "F" ]]
then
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
    Func_Loading_Job_Control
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

