#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Outbound_Mc.ksh
# Description    : Outbound script module control
# Parameter      : 1. AREA_CODE
#                  2. FILE_PATTERN
#                  3. PERIOD_ID
# Create Date    : 12-FEB-2020                                                           #
# Author         : Gun Thep-injai                                                        #
# Usage          : N/A
##########################################################################################

#***************************************************************************************
#  Input argument
#***************************************************************************************
AREA_CODE="${1}"
FILE_PATTERN="${2}"
PERIOD_ID="${3}"

#***************************************************************************************
#  Initialize variable
#***************************************************************************************
MODULE_NAME="Outbound_Mc_${AREA_CODE}_${FILE_PATTERN}"
MODULE_START="$(date +'%Y-%m-%d %H:%M:%S')"

unset MODULE_STEP
MODULE_STEP[0]="Outbound_${PROJECT_CODE}_${AREA_CODE}_${FILE_PATTERN}"
MODULE_STEP[1]="Formatting_File_${FILE_PATTERN}"
NUM_OF_STEP="${#MODULE_STEP[*]}"

START_STEP_INDEX=0

PATH_TEMP_DIR="${PATH_TEMP}/Outbound_Mc"
LOG_FILE="${PATH_LOG}/${AREA_CODE}/${EXECUTION_ID}_${JOB_NAME}.log"

TOTAL_OUTPUT=0
FAIL_STEP_NAME=''
MC_ERROR_MESSAGE=''
MC_RETURN_CODE=0
ERROR_MESSAGE=''
RETURN_CODE=0

if [[ "${OUTPUT_FILE_NAME}" == "" ]]
then
    OUTPUT_FILE_NAME="${FILE_PATTERN}_$(date +'%Y%m%d_%H%M%S')"
fi

Func_Create_Directory "${PATH_TEMP_DIR}/${AREA_CODE}"

if [[ ( "${FILE_HEADTAIL}" == "Y" ) || ( "${RECORD_PREFIX}" == "Y" ) ]]
then
    TARGET_FILE1="${PATH_TEMP_DIR}/${AREA_CODE}/${OUTPUT_FILE_NAME}.tmp"
else
    TARGET_FILE1="${TARGET_PATH}/${OUTPUT_FILE_NAME}.${OUTPUT_DATA_EXT}"
fi

TARGET_FILE2="${TARGET_PATH}/${OUTPUT_FILE_NAME}.${OUTPUT_DATA_EXT}"

#****************************************************************************************
# Function Name        : Func_Outbound_Step
# Function Description : Outbound data from source to target
# Parameter            : 1. Outbound step
#                        2. Output file
#****************************************************************************************
Func_Outbound_Step()
{
    v_error_message=''
    v_return_code=0
    v_outbound_script="${PATH_SCRIPT_OUTBOUND}/${MODULE_STEP[${1}]}.sql"
    v_output_file="${2}"

    if [[ -f ${v_outbound_script} ]]
    then
        Func_Export_Handler "${v_outbound_script}" "${v_output_file}" "${COLUMN_HEADER}"
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"
    else
        v_error_message="Script not exist, ${v_outbound_script}"
        v_return_code=9
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Format_File
# Function Description : Format file with head/tail
# Parameter            : 1. Input file
#                        2. Output file
#****************************************************************************************
Func_Format_File()
{
    v_error_message=''
    v_return_code=0
    v_input_file="${1}"
    v_output_file="${2}"

    if [[ ! -f ${v_input_file} ]]
    then
        v_error_message="File does not exist, ${v_input_file}"
        v_return_code=9
    else
        > ${v_output_file}

        if [[ "${FILE_HEADTAIL}" == 'Y' ]]
        then
            echo "01|$(date +'%Y%m%d_%H%M%S')" >> ${v_output_file}
        fi

        if [[ "${RECORD_PREFIX}" == 'Y' ]]
        then
            cat ${v_input_file} | sed s/^/'02|'/ >> ${v_output_file}
        else
            cat ${v_input_file} >> ${v_output_file}
        fi

        if [[ "${FILE_HEADTAIL}" == 'Y' ]]
        then
            v_total_rec=`wc -l ${v_input_file} | awk '{print $1}'`
            echo "09|${v_total_rec}" >> ${v_output_file}
        fi
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Outbound_Summary
# Function Description : Display summary
# Parameter            : N/A
#****************************************************************************************
Func_Outbound_Summary()
{
    TOTAL_OUTPUT=`echo ${TOTAL_OUTPUT}`

    v_timestamp="$(date +'%Y-%m-%d %H:%M:%S')"
    v_start="${MODULE_START}"
    v_finish="${v_timestamp}"

    echo "## [${v_timestamp}] -------------------------------------------------------"
    echo "## [${v_timestamp}] SUMMARY"
    echo "## [${v_timestamp}] Total Output   : ${TOTAL_OUTPUT}"

    Func_Insert_Summary_Log "${v_start}" "${v_finish}" "0" "${TOTAL_OUTPUT}" "0" "0" "0"
}

#********************************************************************************
# Function Name            : Func_Outbound_Module_Control
# Function Description     : Outbound transition control.
#********************************************************************************
Func_Outbound_Module_Control()
{
    v_step_error=''
    v_step_return=0
    v_status_code=''
    v_exec_step=${START_STEP_INDEX}

    while [[ ${v_exec_step} -lt ${NUM_OF_STEP} ]]
    do
        v_step_error=''
        v_step_return=0

        Func_PrintStep_Startup "${MODULE_STEP[${v_exec_step}]}"

        if [[ "${MODULE_STEP[${v_exec_step}]}" == "${FAIL_STEP_NAME}" ]]
        then
            Func_Update_Restart_Job "${EXECUTION_ID}" "${JOB_NAME}" "${MODULE_NAME}" "${MODULE_STEP[${v_exec_step}]}" "I"
            v_step_error="${ERROR_MESSAGE}"
            v_step_return="${RETURN_CODE}"
        else
            Func_Insert_Status_Job "${EXECUTION_ID}" "${JOB_NAME}" "${MODULE_NAME}" "${MODULE_STEP[${v_exec_step}]}"
            v_step_error="${ERROR_MESSAGE}"
            v_step_return="${RETURN_CODE}"
        fi

        if [[ ${v_step_return} -eq 9 ]]
        then
            break;
        fi

        case ${v_exec_step} in
            0) Func_Outbound_Step "${v_exec_step}" "${TARGET_FILE1}" ;;
            1) Func_Format_File "${TARGET_FILE1}" "${TARGET_FILE2}" ;;
        esac

        v_step_error="${ERROR_MESSAGE}"
        v_step_return="${RETURN_CODE}"

        case ${v_step_return} in
            0) v_status_code='C' ;;
            5) v_status_code='W' ;;
            9) v_status_code='F' ;;
        esac

        if [[ ( ${v_step_return} -eq 5 ) || ( ${v_step_return} -eq 9 ) ]]
        then
            Func_PrintAlert_Log "${v_status_code}" "${v_error_message}"
        fi

        Func_PrintLog_End_Step  "${v_status_code}"
        Func_Update_End_Job "${EXECUTION_ID}" "${JOB_NAME}" "${MODULE_NAME}" "${MODULE_STEP[${v_exec_step}]}" "${v_status_code}"

        if [[ "${v_status_code}" == "F" ]]
        then
            break;
        fi

        v_exec_step=`expr ${v_exec_step} + 1`

        if [[ ${v_exec_step} -eq 1 ]]
        then
            if [[ ( "${FILE_HEADTAIL}" == "N" ) && ( "${RECORD_PREFIX}" == "N" ) ]]
            then
                v_exec_step=`expr ${v_exec_step} + 1`
            fi
        fi
    done

    ERROR_MESSAGE="${v_step_error}"
    RETURN_CODE="${v_step_return}"
    return ${v_step_return}
}

#***************************************************************************************
#  Main Program
#***************************************************************************************
if [[ "${EXECUTION_ID}" == "" ]]
then
    ERROR_MESSAGE="Execution ID can not be null, EXECUTION_ID: '${EXECUTION_ID}'"
    RETURN_CODE=9

    Func_PrintHeader_ModuleInfo "N/A" "${MODULE_NAME}" "${TARGET_PATH}/${OUTPUT_FILE_NAME}.${OUTPUT_DATA_EXT}"
    Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
    return ${RETURN_CODE}
fi

Func_PrintHeader_ModuleInfo "${EXECUTION_ID}" "${MODULE_NAME}" "${TARGET_PATH}/${OUTPUT_FILE_NAME}.${OUTPUT_DATA_EXT}"

if [[ "${FAIL_MODULE_NAME}" == "${MODULE_NAME}" ]]
then
    Func_Get_Failure_Step "${EXECUTION_ID}" "${JOB_NAME}" "${MODULE_NAME}"

    if [[ ${RETURN_CODE} -ne 9 ]]
    then
        FAIL_STEP_NAME="${RESULT_VALUE}"
        START_STEP_INDEX=0

        while [[ ${START_STEP_INDEX} -lt ${NUM_OF_STEP} ]]
        do
            if [[ "${MODULE_STEP[${START_STEP_INDEX}]}" == "${FAIL_STEP_NAME}" ]]
            then
                Func_PrintInfo_Failure_Step "${EXECUTION_ID}" "${JOB_NAME}" "${MODULE_NAME}" "${MODULE_STEP[${START_STEP_INDEX}]}"
                break;
            fi

            START_STEP_INDEX=`expr ${START_STEP_INDEX} + 1`
        done;

        if [[ ${START_STEP_INDEX} -ge ${NUM_OF_STEP} ]]
        then
            START_STEP_INDEX=0
        fi

        Func_Update_Restart_Job "${EXECUTION_ID}" "${JOB_NAME}" "${MODULE_NAME}" "N/A" "I"
    else
        Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
    fi
else
    Func_Insert_Status_Job "${EXECUTION_ID}" "${JOB_NAME}" "${MODULE_NAME}" "N/A"
fi

MC_ERROR_MESSAGE="${ERROR_MESSAGE}"
MC_RETURN_CODE="${RETURN_CODE}"

if [[ ${RETURN_CODE} -ne 9 ]]
then
    Func_Outbound_Module_Control
    MC_ERROR_MESSAGE="${ERROR_MESSAGE}"
    MC_RETURN_CODE="${RETURN_CODE}"

    if [[ ${RETURN_CODE} -ne 9 ]]
    then
        if [[ "${FILE_HEADTAIL}" == 'Y' ]]
        then
#Modify
            if [[ "${OUTPUT_SYNC_BYTE}" == "SYNCBYTE" ]]
            then
              TOTAL_BYTE=$(ls -l ${TARGET_PATH}/${OUTPUT_FILE_NAME}.${OUTPUT_DATA_EXT} | awk  '{print $5}')
              echo "${OUTPUT_FILE_NAME}.${OUTPUT_DATA_EXT}|${TOTAL_BYTE}" > ${TARGET_PATH}/${OUTPUT_FILE_NAME}.${OUTPUT_SYNC_EXT}
            else
              TOTAL_OUTPUT=$(tail ${TARGET_PATH}/${OUTPUT_FILE_NAME}.${OUTPUT_DATA_EXT} | grep ^'09' | awk -F'|' '{print $NF}')
              echo "${OUTPUT_FILE_NAME}.${OUTPUT_DATA_EXT}|${TOTAL_OUTPUT}|${PERIOD_ID}" > ${TARGET_PATH}/${OUTPUT_FILE_NAME}.${OUTPUT_SYNC_EXT}
            fi
            Func_Delete_File ${TARGET_FILE1}
        else
            Func_Get_File_Record ${TARGET_PATH}/${OUTPUT_FILE_NAME}.${OUTPUT_DATA_EXT}
            if [[ ${RETURN_CODE} -ne 9 ]]
            then
                TOTAL_OUTPUT="${RESULT_VALUE}"
                echo "${OUTPUT_FILE_NAME}.${OUTPUT_DATA_EXT}|${TOTAL_OUTPUT}|${PERIOD_ID}" > ${TARGET_PATH}/${OUTPUT_FILE_NAME}.${OUTPUT_SYNC_EXT}
                if [[ "${RECORD_PREFIX}" == "Y" ]]
                then
                    Func_Delete_File ${TARGET_FILE1}
                fi
            fi
        fi
    fi
fi

case ${RETURN_CODE} in
    0) JOB_STATUS='C' ;;
    5) JOB_STATUS='W' ;;
    9) JOB_STATUS='F' ;;
esac

Func_Outbound_Summary
Func_Update_End_Job "${EXECUTION_ID}" "${JOB_NAME}" "${MODULE_NAME}" "N/A" "${JOB_STATUS}"

ERROR_MESSAGE="${MC_ERROR_MESSAGE}"
RETURN_CODE="${MC_RETURN_CODE}"
return ${RETURN_CODE}
