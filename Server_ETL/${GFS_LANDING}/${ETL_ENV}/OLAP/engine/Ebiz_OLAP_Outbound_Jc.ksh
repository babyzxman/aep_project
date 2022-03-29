#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Outbound_Jc.ksh
# Description    : Outbound script control
# Parameter      : 1. AREA_CODE
#                  2. FILE_PATTERN
#                  3. PERIOD_ID
# Create Date    : 12-FEB-2020                                                           #
# Author         : Gun Thep-injai                                                        #
# Usage          : Ebiz_OLAP_Outbound_Jc.ksh <AREA_CODE> <FILE_PATTERN> <PERIOD_ID>      #
##########################################################################################

#***************************************************************************************
#  Input argument
#***************************************************************************************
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
JOB_NAME="Outbound_Jc_${AREA_CODE}_${FILE_PATTERN}"

unset MODULE_CTRL
MODULE_CTRL[0]="Outbound_Mc_${AREA_CODE}_${FILE_PATTERN}"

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

PATH_TEMP_DIR="${PATH_TEMP}/Outbound_Jc"
FILE_OUTBOUND_CONFIG="${PATH_CONFIG}/Ebiz_${PROJECT_CODE}_${AREA_CODE}_Outbound.cfg"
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
OUTPUT_TYPE=''
OUTPUT_PATTERN='FILENAME,PARAMETER,FILEDATE,FILETIME'
OUTPUT_FORMAT='COLUMN_HEADER,FILE_HEADTAIL,RECORD_PREFIX'
OUTPUT_FILE_NAME="${FILE_PATTERN}_$(date +'%Y%m%d_%H%M%S')"
OUTPUT_DATA_EXT='dat'
OUTPUT_SYNC_EXT='sync'
OUTPUT_SYNC_BYTE=''
COLUMN_HEADER='N'
FILE_HEADTAIL='N'
RECORD_PREFIX='N'

Func_Create_Directory "${PATH_TEMP_DIR}/${AREA_CODE}"
Func_Create_Directory "${PATH_LOG}/${AREA_CODE}"


#****************************************************************************************
# Function Name        : Func_Set_Outbound_Property
# Function Description : Setup outbound step
#****************************************************************************************
Func_Set_Outbound_Property()
{
    v_error_message=''
    v_return_code=0
    v_config_record=''
#Modify
    TEMP_FILE_CONFIG="${PATH_TEMP_DIR}/${AREA_CODE}/${FILE_PATTERN}.$$.lst"
    
    if [[ -f ${FILE_OUTBOUND_CONFIG} ]]
    then
        cat ${FILE_OUTBOUND_CONFIG} | cut -f1 -d'#' | sed s/' '//g > ${TEMP_FILE_CONFIG}
        while read -r v_file_record
        do
            v_file_pattern=`echo ${v_file_record} | awk -F'|' '{print $1}'`
            if [[ "${v_file_pattern}" == "${FILE_PATTERN}" ]]
            then
                v_config_record="${v_file_record}"
                break;
            fi
        done < ${TEMP_FILE_CONFIG}
        rm ${TEMP_FILE_CONFIG}

        if [[ "${v_config_record}" == "" ]]
        then
            v_error_message="Cannot find configuration for ${FILE_PATTERN}, Please check ${FILE_OUTBOUND_CONFIG}"
            v_return_code=9
        fi
    else
        v_error_message="Outbound configuration file not exist, ${FILE_OUTBOUND_CONFIG}"
        v_return_code=9
    fi

    if [[ ${v_return_code} -eq 0 ]]
    then
        OUTPUT_TYPE=`echo "${v_config_record}" | cut -f2 -d'|'`
        TARGET_PATH=`echo "${v_config_record}" | cut -f3 -d'|'`
    fi

    if [[ ${v_return_code} -eq 0 ]]
    then
        if [[ ( ${OUTPUT_TYPE} != 'DAILY_OUTPUT' ) && ( ${OUTPUT_TYPE} != 'MONTHLY_OUTPUT' ) && ( ${OUTPUT_TYPE} != 'REPORT_OUTPUT' ) ]]
        then
            v_error_message="Unknow summary type '${OUTPUT_TYPE}', Please check ${FILE_OUTBOUND_CONFIG}"
            v_return_code=9
        else
            case ${OUTPUT_TYPE} in
                'DAILY_OUTPUT') Func_Validate_DateID ${PERIOD_ID} ;;
                'MONTHLY_OUTPUT') Func_Validate_MonthID ${PERIOD_ID} ;;
            esac

            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"

            if [[ ${v_return_code} -eq 0 ]]
            then
                if [[ ${OUTPUT_TYPE} == 'DAILY_OUTPUT' ]]
                then
                    DATE_ID="${PERIOD_ID}"
                    MONTH_ID=`echo "${PERIOD_ID}" | cut -c1-6`
                elif [[ ${OUTPUT_TYPE} == 'MONTHLY_OUTPUT' ]]
                then
                    DATE_ID="${PERIOD_ID}01"
                    MONTH_ID="${PERIOD_ID}"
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

    if [[ ${v_return_code} -eq 0 ]]
    then
        TARGET_PATH=`echo "${v_config_record}" | cut -f3 -d'|'`
    fi

    if [[ ( "${TARGET_PATH}" == "" ) && ( ${v_return_code} -eq 0 ) ]]
    then
        v_error_message="The target path/directory had not been set, Please check ${FILE_OUTBOUND_CONFIG}"
        v_return_code=9
    fi

    if [[ ( ! -d "${TARGET_PATH}") && ( ${v_return_code} -eq 0 ) ]]
    then
        v_error_message="The target path/directory not found, Please check ${TARGET_PATH}"
        v_return_code=9
    fi

    if [[ ( ! -w "${TARGET_PATH}") && ( ${v_return_code} -eq 0 ) ]]
    then
        v_error_message="The target path/directory is not writable, Please check ${TARGET_PATH}"
        v_return_code=9
    fi

    if [[ ${v_return_code} -eq 0 ]]
    then
        OUTPUT_PATTERN=`echo "${v_config_record}" | cut -f4 -d'|'`
    fi

    if [[ ( "${OUTPUT_PATTERN}" == "" ) && ( ${v_return_code} -eq 0 ) ]]
    then
        v_error_message="Output file pattern had not been specified, Please check ${FILE_OUTBOUND_CONFIG}"
        v_return_code=9
    else
        OUTPUT_FILE_NAME=''
        v_file_pattern="${FILE_PATTERN}"
        v_parameter="${PERIOD_ID}"
        v_file_date="$(date +'%Y%m%d')"
        v_file_time="$(date +'%H%M%S')"
        v_invalid_name=0

        for pattern in `echo ${OUTPUT_PATTERN} | sed s/','/' '/g`
        do
            if [[ ( "${pattern}" != "TXT" ) && ( "${pattern}" != "END" ) && ( "${pattern}" != "DAT" ) && ( "${pattern}" != "SYNC" ) && ( "${pattern}" != "SYNCBYTE" ) ]]
            then
                if [[ "${OUTPUT_FILE_NAME}" != "" ]]
                then
                    OUTPUT_FILE_NAME="${OUTPUT_FILE_NAME}_"
                fi

                if [[ ${OUTPUT_TYPE} != 'REPORT_OUTPUT' ]]
                then
                    case ${pattern} in
                        'FILENAME') OUTPUT_FILE_NAME="${OUTPUT_FILE_NAME}${v_file_pattern}" ;;
                        'FILEDATE') OUTPUT_FILE_NAME="${OUTPUT_FILE_NAME}${v_file_date}" ;;
                        'FILETIME') OUTPUT_FILE_NAME="${OUTPUT_FILE_NAME}${v_file_time}" ;;
                        'PARAMETER') OUTPUT_FILE_NAME="${OUTPUT_FILE_NAME}${v_parameter}" ;;
                                  *) v_invalid_name=1 ;;
                    esac
                else
                    case ${pattern} in
                        'FILENAME') OUTPUT_FILE_NAME="${OUTPUT_FILE_NAME}${v_file_pattern}" ;;
                        'FILEDATE') OUTPUT_FILE_NAME="${OUTPUT_FILE_NAME}${v_file_date}" ;;
                        'FILETIME') OUTPUT_FILE_NAME="${OUTPUT_FILE_NAME}${v_file_time}" ;;
                                 *) v_invalid_name=1 ;;
                    esac
                fi
#Modify
            else
                case ${pattern} in
                     'TXT')  OUTPUT_DATA_EXT='txt'  ;;
                     'END')  OUTPUT_SYNC_EXT='end'  ;;
                     'DAT')  OUTPUT_DATA_EXT='dat'  ;;
                     'SYNC') OUTPUT_SYNC_EXT='sync' ;;
                     'SYNCBYTE')
                             OUTPUT_SYNC_EXT='sync'
                             OUTPUT_SYNC_BYTE='SYNCBYTE'
                     ;;
                esac
            fi

            if [[ ( ${v_invalid_name} -gt 0 ) || ( "${OUTPUT_FILE_NAME}" == "" ) ]]
            then
                v_error_message="Invalid file pattern, Please check ${FILE_OUTBOUND_CONFIG}"
                v_return_code=9
                break;
            fi
        done
    fi

    if [[ ${v_return_code} -eq 0 ]]
    then
        OUTPUT_FORMAT=`echo "${v_config_record}" | cut -f5 -d'|'`
    fi

    if [[ ( "${OUTPUT_FORMAT}" != "" ) && ( ${v_return_code} -eq 0 ) ]]
    then
        v_invalid_name=0
        COLUMN_HEADER='N'
        FILE_HEADTAIL='N'
        RECORD_PREFIX='N'

        for format in `echo ${OUTPUT_FORMAT} | sed s/','/' '/g`
        do
            case ${format} in
                'COLUMN_HEADER') COLUMN_HEADER='Y' ;;
                'FILE_HEADTAIL') FILE_HEADTAIL='Y' ;;
                'RECORD_PREFIX') RECORD_PREFIX='Y' ;;
                              *) v_invalid_name=1  ;;
            esac

            if [[ ${v_invalid_name} -gt 0 ]]
            then
                v_error_message="Invalid output file format, Please check ${FILE_OUTBOUND_CONFIG}"
                v_return_code=9
                break;
            fi
        done
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}



#*****************************************************************************************
# Function Name        : Func_Outbound_Module
# Function Description : Outbound module
# Parameter            : N/A
#*****************************************************************************************
Func_Outbound_Module()
{
    v_error_message=''
    v_return_code=0

    . ${PATH_SCRIPT_CONTROL}/Ebiz_${PROJECT_CODE}_Outbound_Mc.ksh ${AREA_CODE} ${FILE_PATTERN} ${PERIOD_ID}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Outbound_Job_Control
# Function Description : Outbound transition control.
# Parameter            : N/A
#*****************************************************************************************
Func_Outbound_Job_Control()
{
    v_module_error=''
    v_module_return=0
    v_exec_module=${START_MODULE_INDEX}

    while [[ ${v_exec_module} -lt ${NUM_OF_MODULE} ]]
    do
        v_module_error=''
        v_module_return=0

        case ${v_exec_module} in
            0) Func_Outbound_Module ;;
        esac

        v_module_error="${ERROR_MESSAGE}"
        v_module_return="${RETURN_CODE}"

        if [[ ${v_module_return} -eq 9 ]]
        then
            break;
        fi

        v_exec_module=`expr ${v_exec_module} + 1`

        PATH_TEMP_DIR="${PATH_TEMP}/Outbound_Jc"
    done

    PATH_TEMP_DIR="${PATH_TEMP}/Outbound_Jc"
    ERROR_MESSAGE="${v_module_error}"
    RETURN_CODE="${v_module_return}"
    return ${v_module_return}
}


#***************************************************************************************
#  Main Program
#***************************************************************************************
Func_Set_Outbound_Property
if [[ ${RETURN_CODE} -eq 9 ]]
then
    Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "N/A" "N/A" "${LOG_FILE}"
    Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
    return ${RETURN_CODE}
fi

Func_Initial_Job_Control "${AREA_CODE}" "${JOB_NAME}"
if [[ ${RETURN_CODE} -eq 9 ]]
then
    Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "${OUTPUT_TYPE}" "${TARGET_PATH}" "${LOG_FILE}"
    Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
    return ${RETURN_CODE}
else
    EXECUTION_ID=`echo "${RESULT_VALUE}" | cut -f1 -d','`
    LAST_JOB_STATUS=`echo "${RESULT_VALUE}" | cut -f2 -d','`
    TMP_LOG="${LOG_FILE}"
    LOG_FILE="${PATH_LOG}/${AREA_CODE}/${EXECUTION_ID}_${JOB_NAME}.log"

    Func_Rename_File "${TMP_LOG}" "${LOG_FILE}"
    > ${LOG_FILE}

    Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "${OUTPUT_TYPE}" "${TARGET_PATH}" "${LOG_FILE}"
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
    Func_Outbound_Job_Control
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

