#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_VCDM_Transform_Vertica_Mc.ksh
# Description    : Transform script module control
# Parameter      : 1. AREA_CODE
#                  2. SUMMARY_NAME
#                  3. PERIOD_ID
#                  3. SUMMARY_EXT
# Create Date    : 13-JUN-2024                                                           #
# Author         : Tanapat W.                                                       #
# Usage          : Ebiz_OLAP_VCDM_Transform_Vertica_Mc.ksh ${AREA_CODE} ${SUMMARY_NAME} ${PERIOD_ID}
##########################################################################################

#***************************************************************************************
#  Input argument
#***************************************************************************************
AREA_CODE="${1}"
SUMMARY_NAME="${2}"
PERIOD_ID="${3}"
SUMMARY_EXT="${4}"
#DB_TRG_VCDM="EDWACS"
#DB_TRG_VCDM="EDMACS"

#DB_CONDITON="DATA_DT=${DATA_DATE}"

#if [[ "${SUMMARY_NAME}" != 'VCDM_DIM_IDNT_MAPPING' ]]
#then
#    DB_CONDITON="DATA_DT=TO_DATE('${DATA_DATE}','YYYYMMDD')"
#fi


echo "AREA_CODE=${AREA_CODE}"
echo "SUMMARY_NAME=${SUMMARY_NAME}"
echo "PERIOD_ID=${PERIOD_ID}"
echo "SUMMARY_EXT=${SUMMARY_EXT}"
#echo "DB_CONDITON=${DB_CONDITON}"

#***************************************************************************************
#  Initialize variable
#***************************************************************************************
MODULE_START="$(date +'%Y-%m-%d %H:%M:%S')"
if [[ "${TARGET_EXT}" != '' ]]
then
    MODULE_NAME="Transform_Mc_${AREA_CODE}_${SUMMARY_NAME}:${SUMMARY_EXT}"
else
    MODULE_NAME="Transform_Mc_${AREA_CODE}_${SUMMARY_NAME}"
fi

unset MODULE_STEP
MODULE_STEP[0]="Validate_Staging_Table"
NUM_OF_STEP="${#MODULE_STEP[*]}"

START_STEP_INDEX=0

#PATH_TEMP_DIR="${PATH_TEMP}/Transform_Mc"
PATH_TEMP_DIR="${PATH_TEMP}/Transform_VCDM_Mc"
LOG_FILE="${PATH_LOG}/${AREA_CODE}/${EXECUTION_ID}_${JOB_NAME}.log"

v_transform_script="Transform_${PROJECT_CODE}_${AREA_CODE}_${SUMMARY_NAME}.sql"

export TOTAL_OUTPUT=0
FAIL_STEP_NAME=''
MC_ERROR_MESSAGE=''
MC_RETURN_CODE=0
ERROR_MESSAGE=''
RETURN_CODE=0

Func_Create_Directory "${PATH_TEMP_DIR}"

#****************************************************************************************
# Function Name        : Func_Validate_Table_Step
# Function Description : Validate source file.
#****************************************************************************************
Func_Validate_Table_Step()
{


    v_error_message=''
    v_return_code=0

    Func_Is_Table_Exist_VCDM "${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_table_exist="${RESULT_VALUE}"

    if [[ ${v_return_code} -eq 9 ]]
    then
            v_error_message="Target table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
            v_return_code=9
       
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}
#****************************************************************************************
# Function Name        : Func_Setup_Transform_Step
# Function Description : Setup Transform Step
#****************************************************************************************
Func_Setup_Transform_Step()
{
    v_error_message=''
    v_return_code=0

    v_number_step=${NUM_OF_STEP}
    v_transform_script="Transform_${PROJECT_CODE}_${AREA_CODE}_${SUMMARY_NAME}_???.sql"
    for v_script_file in `ls ${PATH_SCRIPT_TRANSFORM}/${v_transform_script} 2>/dev/null | sort`
    do
        MODULE_STEP[${v_number_step}]=`echo "${v_script_file}" | awk -F'/' '{print $NF}' | cut -f1 -d'.'`
        v_number_step=`expr ${v_number_step} + 1`
    done

    if [[ ${v_number_step} -eq ${NUM_OF_STEP} ]]
    then
        v_error_message="Transform step not found, Transform_${PROJECT_CODE}_${AREA_CODE}_${SUMMARY_NAME}_???.sql"
        v_return_code=9
    else
        NUM_OF_STEP=${v_number_step}
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Transform_Step
# Function Description : Transform data from source to target
# Parameter            : 1. Transform step number
#****************************************************************************************
Func_Transform_Step()
{
    v_error_message=''
    v_return_code=0
    v_transform_script="${MODULE_STEP[${1}]}.sql"
    #v_transform_script="Transform_${PROJECT_CODE}_${AREA_CODE}_${SUMMARY_NAME}_001.sql"  

    if [[ -f ${PATH_SCRIPT_TRANSFORM}/${v_transform_script} ]]
    then
       # Func_SQL_Handler ${PATH_SCRIPT_TRANSFORM}/${v_transform_script}
       # Func_SQL_Handler_With_Label ${PATH_SCRIPT_TRANSFORM}/${v_transform_script}
	   
	   	if  [[ "${AREA_CODE}" == 'VC2VCDM' ]]
        then
          Func_SQL_Handler_With_Label ${PATH_SCRIPT_TRANSFORM}/${v_transform_script}
	    else
	      Func_SQL_Handler_With_Label_VCDM ${PATH_SCRIPT_TRANSFORM}/${v_transform_script}
		fi
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"
    else
		echo "PATH_SCRIPT_TRANSFORM=${PATH_SCRIPT_TRANSFORM}"
		echo "v_transform_script}=${v_transform_script}}"												  								   
        v_error_message="Script not exist, ${PATH_SCRIPT_TRANSFORM}/${v_transform_script}"
        v_return_code=9
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Transform_Summary
# Function Description : Display summary
# Parameter            : N/A
#****************************************************************************************
Func_Transform_Summary()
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
# Function Name            : Func_Transform_Module_Control
# Function Description     : Transform transition control.
#********************************************************************************
Func_Transform_Module_Control()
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
            0) Func_Validate_Table_Step  ;;
            *) Func_Transform_Step "${v_exec_step}" ;;
		   #0) Func_Transform_Step "${v_exec_step}" ;;							 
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

    Func_PrintHeader_ModuleInfo "Unknow" "${MODULE_NAME}" "${TARGET_SCHEMA}.${TARGET_TABLE}"
    Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
    return ${RETURN_CODE}
fi

Func_PrintHeader_ModuleInfo "${EXECUTION_ID}" "${MODULE_NAME}" "${TARGET_SCHEMA}.${TARGET_TABLE}"

Func_Setup_Transform_Step
if [[ ${RETURN_CODE} -eq 9 ]]
then
    Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
    return ${RETURN_CODE}
fi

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
    Func_Transform_Module_Control
    MC_ERROR_MESSAGE="${ERROR_MESSAGE}"
    MC_RETURN_CODE="${RETURN_CODE}"

    if [[ ${RETURN_CODE} -eq 0 ]]
    then
       # Func_Get_Table_Record ${DB_STAGE}.${RTG_TABLE_NAME} 

       #if [[ "${SUMMARY_NAME}" == "VCDM_NW_AGG_SUBS_REV_CELLSITE_M" ]]
       #then
       #    Func_Get_DML_Record_VCDM ${DB_TRG_VCDM}.${TARGET_TABLE}
       #else
	   #
	   #Func_Get_DML_Record_VCDM ${TARGET_SCHEMA}.${TARGET_TABLE} ${DB_CONDITON}
       #fi
	   
       Func_Get_DML_Record_VCDM ${DB_TRG_VCDM}.${TARGET_TABLE}    

        if [[ ${RETURN_CODE} -eq 9 ]]
        then
            #ERROR_MESSAGE='Error on counting record from ${DB_STAGE}.${RTG_TABLE_NAME}'
			ERROR_MESSAGE='Error on counting record from ${TARGET_SCHEMA}.${TARGET_TABLE}'
            RETURN_CODE=5
        else
            TOTAL_OUTPUT="${RESULT_VALUE}"
        fi
    fi
fi

case ${RETURN_CODE} in
    0) JOB_STATUS='C' ;;
    5) JOB_STATUS='W' ;;
    9) JOB_STATUS='F' ;;
esac

if [[ ${RETURN_CODE} == 0 ]];
then
    Func_Transform_Summary
fi

Func_Update_End_Job "${EXECUTION_ID}" "${JOB_NAME}" "${MODULE_NAME}" "N/A" "${JOB_STATUS}"

ERROR_MESSAGE="${MC_ERROR_MESSAGE}"
RETURN_CODE="${MC_RETURN_CODE}"
return ${RETURN_CODE}

