#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Control_Status.ksh                                          #
# Description    : ETL load control status                                               #
# Parameter      : N/A                                                                   #
# Version        : Version 1.0                                                           #
# Create Date    : 12-FEB-2020                                                           #
# Author         : Gun Thep-injai                                                        #
# Usage          : N/A                                                                   #
##########################################################################################

#*****************************************************************************************
#  Process status column order definition
#*****************************************************************************************
export COL_EXECUTION_ID=1
export COL_JOB_NAME=2
export COL_MODULE_NAME=3
export COL_MODULE_STEP=4
export COL_STATUS_CD=5
export COL_START_TS=6
export COL_FINISH_TS=7
export COL_RESTART_TS=8
export COL_RESTART_CN=9

#*****************************************************************************************
# Job control status variable
#*****************************************************************************************
export JOB_EXECUTION_ID
export JOB_JOB_NAME
export JOB_MODULE_NAME
export JOB_MODULE_STEP
export JOB_STATUS_CD
export JOB_START_TS
export JOB_FINISH_TS
export JOB_RESTART_TS
export JOB_RESTART_CN

#*****************************************************************************************
# Initial variable
#*****************************************************************************************
export RESULT_VALUE=''

#*****************************************************************************************
# Function Name        : Func_Get_Impala_Host
# Function Description : Random impala host for load balancing.
# Parameter            : N/A
#*****************************************************************************************
Func_Get_Impala_Host()
{
    v_execution_id="${1}"
    v_imp_host=""
##! v_imp_host="${IMP_HOST}"
    v_error_message=''
    v_return_code=0

    if [[ "${v_execution_id}" != '' ]]
    then
        v_idx=$(expr ${v_execution_id} % ${IMP_MAX_HOST})
        v_imp_host="${ARR_IMP_HOST[${v_idx}]}"
        
        if [[ "${v_imp_host}" == '' ]]
        then
            v_imp_host=${v_execution_id:(-1)}
            v_error_message="${v_error_message}"
            v_return_code="${v_return_code}"
        fi
    else
        v_error_message="Can not get Impala Host, please check EXECUTION_ID."
        v_return_code=9
        v_imp_host=''
    fi

##! echo "v_execution_id=$v_execution_id , IMP_MAX_HOST=$IMP_MAX_HOST, v_imp_host=$v_imp_host" > /usr/home/aepuser/OLAP/host.txt
    
    RESULT_VALUE="${v_imp_host}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Create_ExecSequence_IfNotExist
# Function Description : Create execution_id object sequence if not exist.
# Parameter            : N/A
#*****************************************************************************************
Func_Create_ExecSequence_IfNotExist()
{
    v_error_message=''
    v_return_code=0
    v_object_exist=''

    v_object_seq=`echo "${DB_EXECUTION_SEQ}" | tr '[A-Z]' '[a-z]'`
    v_object_schema=`echo "${v_object_seq}" | cut -f1 -d'.'`
    v_object_name=`echo "${v_object_seq}" | cut -f2 -d'.'`

    v_object_exist=`vsql -qtc "\ds ${v_object_seq}" 2>> ${LOG_FILE} | grep "${v_object_name}" | wc -l`
    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ( ${v_object_exist} -eq 0 ) && ( ${v_return_code} -ne 9 ) ]]
    then
        Func_Write_Log_Header "Object ${v_object_seq} does not exist, Object ${v_object_seq} is auto created."

        vsql -a -c "create sequence ${v_object_seq};" >> ${LOG_FILE} 2>&1
        Func_Grep_Error_Log ${LOG_FILE}
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        if [[ ${v_return_code} -eq 0 ]]
        then
            Func_Grant_Schema_Object ${v_object_seq}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Create_SystemTable_IfNotExist
# Function Description : Create table system table if not exist.
# Parameter            : <SYTEM_TABLE_NAME>
#*****************************************************************************************
Func_Create_SystemTable_IfNotExist()
{
    v_system_table="${1}"
    v_error_message=''
    v_return_code=0
    v_object_exist=''

    v_object_table=`echo "${v_system_table}" | tr '[A-Z]' '[a-z]'`
    v_object_schema=`echo "${v_object_table}" | cut -f1 -d'.'`
    v_object_name=`echo "${v_object_table}" | cut -f2 -d'.'`

    v_object_exist=`vsql -qtc "\dt ${v_object_table}" 2>> ${LOG_FILE} | grep "${v_object_name}" | wc -l`
    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ( ${v_object_exist} -le 0 ) && ( ${v_return_code} -eq 0 ) ]]
    then
        Func_Write_Log_Header "Table ${v_object_table} does not exist, Table ${v_object_table} is auto created."

        v_table_name=`echo "${v_system_table}" | cut -f2 -d'.'`
        v_table_script="${PATH_SCRIPT_TABLE}/Ebiz_${PROJECT_CODE}_Table_${v_table_name}_System.sql"

        if [[ -f ${v_table_script} ]]
        then
            Func_SQL_Handler ${v_table_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        else
            v_error_message="Script does not exist, ${v_table_script}"
            v_return_code=9
        fi

        if [[ ${v_return_code} -eq 0 ]]
        then
            Func_Grant_Schema_Object ${v_object_table}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Update_Status_Variable
# Function Description : Update the job status code
# Parameter            : 1. JOB_STATUS_RECORD
#*****************************************************************************************
Func_Update_Status_Variable()
{
    JOB_STATUS_RECORD="${1}"
    JOB_EXECUTION_ID=`echo "${JOB_STATUS_RECORD}" | cut -f${COL_EXECUTION_ID} -d'|'`
    JOB_JOB_NAME=`echo "${JOB_STATUS_RECORD}" | cut -f${COL_JOB_NAME} -d'|'`
    JOB_MODULE_NAME=`echo "${JOB_STATUS_RECORD}" | cut -f${COL_MODULE_NAME} -d'|'`
    JOB_MODULE_STEP=`echo "${JOB_STATUS_RECORD}" | cut -f${COL_MODULE_STEP} -d'|'`
    JOB_STATUS_CD=`echo "${JOB_STATUS_RECORD}" | cut -f${COL_STATUS_CD} -d'|'`
    JOB_START_TS=`echo "${JOB_STATUS_RECORD}" | cut -f${COL_START_TS} -d'|'`
    JOB_FINISH_TS=`echo "${JOB_STATUS_RECORD}" | cut -f${COL_FINISH_TS} -d'|'`
    JOB_RESTART_TS=`echo "${JOB_STATUS_RECORD}" | cut -f${COL_RESTART_TS} -d'|'`
    JOB_RESTART_CN=`echo "${JOB_STATUS_RECORD}" | cut -f${COL_RESTART_CN} -d'|'`

    if [[ "${JOB_RESTART_CN}" == "" ]]
    then
        JOB_RESTART_CN=0
    fi
}

#*****************************************************************************************
# Function Name        : Func_Print_Status_Record
# Function Description : Print the current status record
# Parameter            : N/A
#*****************************************************************************************
Func_Print_Status_Record()
{
    if [[ "${JOB_RESTART_CN}" == "" ]]
    then
        JOB_RESTART_CN=0
    fi

    echo "${JOB_EXECUTION_ID}|${JOB_JOB_NAME}|${JOB_MODULE_NAME}|${JOB_MODULE_STEP}|${JOB_STATUS_CD}|${JOB_START_TS}|${JOB_FINISH_TS}|${JOB_RESTART_TS}|${JOB_RESTART_CN}"
}

#*****************************************************************************************
# Function Name        : Func_Get_Last_Failure_Job
# Function Description : Get last etl failed job name
# Parameter            : N/A
#*****************************************************************************************
Func_Get_Last_Failure_Job()
{
    v_error_message=''
    v_return_code=0
    v_job_name=''

    if [[ -f ${ETL_STATUS_LOG} ]]
    then
        v_error_message='Last failure job name not found.'
        v_return_code=5

        while read -r v_status_record
        do
            Func_Update_Status_Variable "${v_status_record}"

            if [[ ( "${JOB_MODULE_NAME}" == 'N/A' ) && ( "${JOB_MODULE_STEP}" == 'N/A' ) && ( "${JOB_STATUS_CD}" == 'F' ) ]]
            then
                v_job_name="${JOB_JOB_NAME}"

                v_error_message=''
                v_return_code=0
                break
            fi
        done < ${ETL_STATUS_LOG}
    else
        v_error_message="Status log not found, ${ETL_STATUS_LOG}."
        v_return_code=9
    fi

    RESULT_VALUE="${v_job_name}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Get_Running_Job
# Function Description : Get last etl failed job name
# Parameter            : N/A
#*****************************************************************************************
Func_Get_Running_Job()
{
    v_return_code=0
    v_error_message=''
    v_job_name=''

    if [[ -f ${ETL_STATUS_LOG} ]]
    then
        while read -r v_status_record
        do
            Func_Update_Status_Variable "${v_status_record}"

            if [[ ( "${JOB_MODULE_NAME}" == 'N/A' ) && ( "${JOB_MODULE_STEP}" == 'N/A' ) && ( "${JOB_STATUS_CD}" == 'I' ) ]]
            then
                v_job_name="${JOB_JOB_NAME}"
                v_return_code=0
                break
            fi
        done < ${ETL_STATUS_LOG}
    else
        v_error_message="Status log not found, ${ETL_STATUS_LOG}."
        v_return_code=9
    fi

    RESULT_VALUE="${v_job_name}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Insert_Status_Job
# Function Description : Update the job status code
# Parameter            : 1. EXECUTION_ID
#                        2. JOB_NAME
#                        3. MODULE_NAME
#                        4. MODULE_STEP
#*****************************************************************************************
Func_Insert_Status_Job()
{
    v_error_message=''
    v_return_code=0
    v_num_of_param="${#}"

    if [[ ${v_num_of_param} -ne 4 ]]
    then
        v_error_message='Insert status record failed, parameter missing.'
        v_return_code=9
    else
        v_execution_id="${1}"
        v_job_name="${2}"
        v_module_name="${3}"
        v_module_step="${4}"

        Func_Remove_Status_Record "${v_execution_id}" "${v_job_name}" "${v_module_name}" "${v_module_step}"
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        if [[ ${v_return_code} -ne 9 ]]
        then
            JOB_EXECUTION_ID="${v_execution_id}"
            JOB_JOB_NAME="${v_job_name}"
            JOB_MODULE_NAME="${v_module_name}"
            JOB_MODULE_STEP="${v_module_step}"
            JOB_START_TS="$(date +'%Y-%m-%d %H:%M:%S')"
            JOB_FINISH_TS=""
            JOB_STATUS_CD="I"
            JOB_RESTART_TS=""
            JOB_RESTART_CN="0"

            Func_Print_Status_Record >> ${ETL_STATUS_LOG}

            v_error_message=''
            v_return_code=0
        fi
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Remove_Status_Record
# Function Description : Remove status record from the status file.
# Parameter            : 1. EXECUTION_ID
#                        2. JOB_NAME
#                        3. MODULE_NAME
#                        4. MODULE_STEP
#*****************************************************************************************
Func_Remove_Status_Record()
{
    v_error_message=''
    v_return_code=0
    v_num_of_param="${#}"

    if [[ ${v_num_of_param} -ne 4 ]]
    then
        v_error_message='Remove status record failed, parameter missing.'
        v_return_code=9
    else
        v_execution_id="${1}"
        v_job_name="${2}"
        v_module_name="${3}"
        v_module_step="${4}"
        v_total_record=0

        if [[ -f ${ETL_STATUS_LOG} ]]
        then
            v_tmp_process_status="${PATH_TEMP_DIR}/${v_execution_id}_${v_job_name}_$$.status"
            > ${v_tmp_process_status}

            while read -r STATUS_RECORD
            do
                Func_Update_Status_Variable "${STATUS_RECORD}"

                if [[ ( "${v_execution_id}" == "${JOB_EXECUTION_ID}" ) && ( "${v_job_name}" == "${JOB_JOB_NAME}" ) && ( "${v_module_name}" == "${JOB_MODULE_NAME}" ) && ( "${v_module_step}" == "${JOB_MODULE_STEP}" ) ]]
                then
                    v_total_record=`expr ${v_total_record} + 1`
                else
                    echo "${STATUS_RECORD}" >> ${v_tmp_process_status}
                fi
            done < ${ETL_STATUS_LOG}

            if [[ ${v_total_record} -gt 0 ]]
            then
                mv ${v_tmp_process_status} ${ETL_STATUS_LOG}
            else
                rm ${v_tmp_process_status}
            fi
        else
            v_error_message="Remove status record failed, status log does not exist - ${ETL_STATUS_LOG}."
            v_return_code=9
        fi
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Update_Job_Status
# Function Description : Update the job status code
# Parameter            : 1. EXECUTION_ID
#                        2. JOB_NAME
#                        3. MODULE_NAME
#                        4. MODULE_STEP
#                        5. STATUS_CODE
#*****************************************************************************************
Func_Update_Job_Status()
{
    v_error_message=''
    v_return_code=0
    v_num_of_param="${#}"

    if [[ ${v_num_of_param} -ne 5 ]]
    then
        v_error_message='Update job status failed, parameter missing.'
        v_return_code=9
    else
        v_execution_id="${1}"
        v_job_name="${2}"
        v_module_name="${3}"
        v_module_step="${4}"
        v_status_code="${5}"

        if [[ -f ${ETL_STATUS_LOG} ]]
        then
            v_tmp_process_status="${PATH_TEMP_DIR}/${v_execution_id}_${v_job_name}_$$.status"
            > ${v_tmp_process_status}

            v_error_message=''
            v_return_code=5

            while read -r STATUS_RECORD
            do
                Func_Update_Status_Variable "${STATUS_RECORD}"

                if [[ ( "${v_execution_id}" == "${JOB_EXECUTION_ID}" ) && ( "${v_job_name}" == "${JOB_JOB_NAME}" ) && ( "${v_module_name}" == "${JOB_MODULE_NAME}" ) && ( "${v_module_step}" == "${JOB_MODULE_STEP}" ) ]]
                then
                    JOB_STATUS_CD="${v_status_code}"

                    Func_Print_Status_Record >> ${v_tmp_process_status}
                    v_return_code=0
                else
                    echo "${STATUS_RECORD}" >> ${v_tmp_process_status}
                fi
            done < ${ETL_STATUS_LOG}

            if [[ ${v_return_code} -eq 0 ]]
            then
                mv ${v_tmp_process_status} ${ETL_STATUS_LOG}
            else
                rm ${v_tmp_process_status}
            fi
        else
            v_error_message="Update job status failed, status log does not exist - ${ETL_STATUS_LOG}."
            v_return_code=9
        fi
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Update_Restart_Job
# Function Description : Update the restart job
# Parameter            : 1. EXECUTION_ID
#                        2. JOB_NAME
#                        3. MODULE_NAME
#                        4. MODULE_STEP
#                        5. STATUS_CODE
#*****************************************************************************************
Func_Update_Restart_Job()
{
    v_error_message=''
    v_return_code=0
    v_num_of_param="${#}"

    if [[ ${v_num_of_param} -ne 5 ]]
    then
        v_error_message='Update restart job status failed, parameter missing.'
        v_return_code=9
    else
        v_execution_id="${1}"
        v_job_name="${2}"
        v_module_name="${3}"
        v_module_step="${4}"
        v_status_code="${5}"

        if [[ -f ${ETL_STATUS_LOG} ]]
        then
            v_tmp_process_status="${PATH_TEMP_DIR}/${v_execution_id}_${v_job_name}_$$.status"
            > ${v_tmp_process_status}

            v_error_message=''
            v_return_code=5

            while read -r STATUS_RECORD
            do
                Func_Update_Status_Variable "${STATUS_RECORD}"

                if [[ ( "${v_execution_id}" == "${JOB_EXECUTION_ID}" ) && ( "${v_job_name}" == "${JOB_JOB_NAME}" ) && ( "${v_module_name}" == "${JOB_MODULE_NAME}" ) && ( "${v_module_step}" == "${JOB_MODULE_STEP}" ) ]]
                then
                    JOB_RESTART_TS="$(date +'%Y-%m-%d %H:%M:%S')"
                    JOB_RESTART_CN=`expr ${JOB_RESTART_CN} + 1`
                    JOB_STATUS_CD="${v_status_code}"

                    Func_Print_Status_Record >> ${v_tmp_process_status}
                    v_return_code=0
                else
                    echo "${STATUS_RECORD}" >> ${v_tmp_process_status}
                fi
            done < ${ETL_STATUS_LOG}

            if [[ ${v_return_code} -eq 0 ]]
            then
                mv ${v_tmp_process_status} ${ETL_STATUS_LOG}
            else
                rm ${v_tmp_process_status}
            fi
        else
            v_error_message="Update restart job status failed, status log does not exist - ${ETL_STATUS_LOG}."
            v_return_code=9
        fi
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Update_End_Job
# Function Description : Update the end status job
# Parameter            : 1. EXECUTION_ID
#                        2. JOB_NAME
#                        3. MODULE_NAME
#                        4. MODULE_STEP
#                        5. STATUS_CODE
#*****************************************************************************************
Func_Update_End_Job()
{
    v_error_message=''
    v_return_code=0
    v_num_of_param="${#}"

    if [[ ${v_num_of_param} -ne 5 ]]
    then
        v_error_message='Update end job status failed, parameter missing.'
        v_return_code=9
    else
        v_execution_id="${1}"
        v_job_name="${2}"
        v_module_name="${3}"
        v_module_step="${4}"
        v_status_code="${5}"

        if [[ -f ${ETL_STATUS_LOG} ]]
        then
            v_tmp_process_status="${PATH_TEMP_DIR}/${v_execution_id}_${v_job_name}_$$.status"
            > ${v_tmp_process_status}

            v_error_message=''
            v_return_code=5

            while read -r STATUS_RECORD
            do
                Func_Update_Status_Variable "${STATUS_RECORD}"

                if [[ ( "${v_execution_id}" == "${JOB_EXECUTION_ID}" ) && ( "${v_job_name}" == "${JOB_JOB_NAME}" ) && ( "${v_module_name}" == "${JOB_MODULE_NAME}" ) && ( "${v_module_step}" == "${JOB_MODULE_STEP}" ) ]]
                then
                    JOB_FINISH_TS="$(date +'%Y-%m-%d %H:%M:%S')"
                    JOB_STATUS_CD="${v_status_code}"

                    Func_Print_Status_Record >> ${v_tmp_process_status}
                    v_return_code=0
                else
                    echo "${STATUS_RECORD}" >> ${v_tmp_process_status}
                fi
            done < ${ETL_STATUS_LOG}

            if [[ ${v_return_code} -eq 0 ]]
            then
                mv ${v_tmp_process_status} ${ETL_STATUS_LOG}
            else
                rm ${v_tmp_process_status}
            fi
        else
            v_error_message="Update end job status failed, status log does not exist - ${ETL_STATUS_LOG}."
            v_return_code=9
        fi
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Get_Last_Status
# Function Description : Update the end status job
# Parameter            : 1. JOB_NAME
#                        2. MODULE_NAME
#                        3. MODULE_STEP
#*****************************************************************************************
Func_Get_Last_Status()
{
    v_error_message=''
    v_return_code=0
    v_num_of_param="${#}"

    if [[ ${v_num_of_param} -ne 3 ]]
    then
        v_error_message='Get last job status failed, parameter missing.'
        v_return_code=9
    else
        v_job_name="${1}"
        v_module_name="${2}"
        v_module_step="${3}"
        v_status_cd=''

        if [[ -f ${ETL_STATUS_LOG} ]]
        then
            v_error_message=''
            v_return_code=5

            while read -r STATUS_RECORD
            do
                Func_Update_Status_Variable "${STATUS_RECORD}"

                if [[ ( "${v_job_name}" == "${JOB_JOB_NAME}" ) && ( "${v_module_name}" == "${JOB_MODULE_NAME}" ) && ( "${v_module_step}" == "${JOB_MODULE_STEP}" ) ]]
                then
                    v_status_cd="${JOB_STATUS_CD}"
                    v_return_code=0
                    break
                fi
            done < ${ETL_STATUS_LOG}
        else
            v_error_message="Get last job status failed, status log does not exist - ${ETL_STATUS_LOG}."
            v_return_code=9
        fi
    fi

    RESULT_VALUE="${v_status_cd}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${RETURN_CODE}
}


#*****************************************************************************************
# Function Name        : Func_Get_Next_ExecutionID
# Function Description : Get new execution identifier
# Parameter            : N/A
#*****************************************************************************************
Func_Get_Next_ExecutionID()
{
    v_error_message=''
    v_return_code=0
    v_execution_id=''

    Func_Write_Log_Header "Get new execution identifier"

    v_execution_id=`vsql -tc "select 'execution_id=' || nextval('${DB_EXECUTION_SEQ}'); " 2>> ${LOG_FILE} | grep 'execution_id=' | cut -d'=' -f2`

    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        Func_Write_Log_Message "Execution Identifier: ${v_execution_id}"
    fi

    RESULT_VALUE="${v_execution_id}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Get_Failure_ExecutionID
# Function Description : Update the end status job
# Parameter            : 1. JOB_NAME
#*****************************************************************************************
Func_Get_Failure_ExecutionID()
{
    v_error_message=''
    v_return_code=0
    v_num_of_param="${#}"

    if [[ ${v_num_of_param} -ne 1 ]]
    then
        v_error_message='Get failure execution id failed, parameter missing.'
        v_return_code=9
    else
        v_job_name="${1}"
        v_execution_id=''

        if [[ -f ${ETL_STATUS_LOG} ]]
        then
            v_error_message='No failure execution id found.'
            v_return_code=5

            while read -r STATUS_RECORD
            do
                Func_Update_Status_Variable "${STATUS_RECORD}"

                if [[ ( "${v_job_name}" == "${JOB_JOB_NAME}" ) && ( "${JOB_MODULE_NAME}" == 'N/A' ) && ( "${JOB_MODULE_STEP}" == 'N/A' ) && ( "${JOB_STATUS_CD}" == 'F' ) ]]
                then
                    v_execution_id="${JOB_EXECUTION_ID}"
                    v_error_message=''
                    v_return_code=0
                    break
                fi
            done < ${ETL_STATUS_LOG}
        else
            v_error_message="Get failure execution id failed, status log does not exist - ${ETL_STATUS_LOG}."
            v_return_code=9
        fi
    fi

    RESULT_VALUE="${v_execution_id}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Get_Failure_Module
# Function Description : Update the end status job
# Parameter            : 1. EXECUTION_ID
#                        2. JOB_NAME
#*****************************************************************************************
Func_Get_Failure_Module()
{
    v_error_message=''
    v_return_code=0
    v_num_of_param="${#}"

    if [[ ${v_num_of_param} -ne 2 ]]
    then
        v_error_message='Get failure module failed, parameter missing.'
        v_return_code=9
    else
        v_execution_id="${1}"
        v_job_name="${2}"
        v_module_name=''

        if [[ -f ${ETL_STATUS_LOG} ]]
        then
            v_error_message='No failure module found.'
            v_return_code=5

            while read -r STATUS_RECORD
            do
                Func_Update_Status_Variable "${STATUS_RECORD}"

                if [[ ( "${v_execution_id}" == "${JOB_EXECUTION_ID}" ) && ( "${v_job_name}" == "${JOB_JOB_NAME}" ) && ( "${JOB_MODULE_NAME}" != 'N/A' ) && ( "${JOB_MODULE_STEP}" == 'N/A' ) && ( "${JOB_STATUS_CD}" == 'F' ) ]]
                then
                    v_module_name="${JOB_MODULE_NAME}"
                    v_error_message=''
                    v_return_code=0
                    break
                fi
            done < ${ETL_STATUS_LOG}
        else
            v_error_message="Get failure module failed, status log does not exist - ${ETL_STATUS_LOG}."
            v_return_code=9
        fi
    fi

    RESULT_VALUE="${v_module_name}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Get_Failure_Step
# Function Description : Update the end status job
# Parameter            : 1. EXECUTION_ID
#                        2. JOB_NAME
#                        3. MODULE_NAME
#*****************************************************************************************
Func_Get_Failure_Step()
{
    v_error_message=''
    v_return_code=0
    v_num_of_param="${#}"

    if [[ ${v_num_of_param} -ne 3 ]]
    then
        v_error_message='Get failure step failed, parameter missing.'
        v_return_code=9
    else
        v_execution_id="${1}"
        v_job_name="${2}"
        v_module_name="${3}"
        v_module_step=''

        if [[ -f ${ETL_STATUS_LOG} ]]
        then
            v_error_message='No failure step found.'
            v_return_code=5

            while read -r STATUS_RECORD
            do
                Func_Update_Status_Variable "${STATUS_RECORD}"

                if [[ ( "${v_execution_id}" == "${JOB_EXECUTION_ID}" ) && ( "${v_job_name}" == "${JOB_JOB_NAME}" ) && ( "${v_module_name}" == "${JOB_MODULE_NAME}" ) && ( "${JOB_MODULE_STEP}" != 'N/A' ) && ( "${JOB_STATUS_CD}" == 'F' ) ]]
                then
                    v_module_step="${JOB_MODULE_STEP}"
                    v_error_message=''
                    v_return_code=0
                    break
                fi
            done < ${ETL_STATUS_LOG}
        else
            v_error_message="Get failure step failed, status log does not exist - ${ETL_STATUS_LOG}."
            v_return_code=9
        fi
    fi

    RESULT_VALUE="${v_module_step}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Insert_Summary_Log
# Function Description : Insert process status file into table load_control
# Parameter            : 1. START_DATETIME
#                        2. FINISH_DATETIME
#                        3. TOTAL_INPUT
#                        4. TOTAL_OUTPUT
#                        5. TOTAL_UPDATE
#                        6. TOTAL_INSERT
#                        7. TOTAL_ERROR
#*****************************************************************************************
Func_Insert_Summary_Log()
{
    v_execution_id="${EXECUTION_ID}"
    v_job_name="${JOB_NAME}"
    v_module_name="${MODULE_NAME}"
    v_start_datetime="${1}"
    v_finish_datetime="${2}"
    v_total_input="${3}"
    v_total_output="${4}"
    v_total_update="${5}"
    v_total_insert="${6}"
    v_total_error="${7}"

    echo "${v_execution_id}|${v_job_name}|${v_module_name}|${v_start_datetime}|${v_finish_datetime}|${v_total_input}|${v_total_output}|${v_total_update}|${v_total_insert}|${v_total_error}" >> ${ETL_SUMMARY_LOG}
}


#*****************************************************************************************
# Function Name        : Func_Insert_LoadControl
# Function Description : Insert process status file into table load_control
# Parameter            : 1. ETL_CONFIG_NAME
#*****************************************************************************************
Func_Insert_LoadControl()
{
    v_error_message=''
    v_return_code=0
    v_config_name="${1}"
    v_fastload_dir="${PATH_STATUS}/complete/$$"
    Func_Create_Directory "${v_fastload_dir}"

    > ${v_fastload_dir}/${v_config_name}.dat
    > ${v_fastload_dir}/${v_config_name}.list

    for v_file_sync in `ls ${PATH_STATUS}/complete/${v_config_name}*.sync`
    do
        v_file_dat=`echo ${v_file_sync} | sed s/'\.sync'$/'\.dat'/`

        if [[ -f ${v_file_dat} ]]
        then
            v_file_name=`echo ${v_file_dat} | awk -F'/' '{print $NF}'`
            v_period_id=`echo ${v_file_name} | awk -F'_' '{print $NF}' | cut -f1 -d'.' |sed 's/-//g'`

            cat  ${v_file_dat} | sed s/$/"|${v_period_id}"/ >> ${v_fastload_dir}/${v_config_name}.dat
            echo ${v_file_sync} >> ${v_fastload_dir}/${v_config_name}.list
        fi
    done;

    if [[ -f ${v_fastload_dir}/${v_config_name}.dat ]]
    then
        v_total_rec=`head ${v_fastload_dir}/${v_config_name}.dat | wc -l`
        if [[ ${v_total_rec} -eq 0 ]]
        then
            Func_Delete_File ${v_fastload_dir}/${v_config_name}.dat
        fi
    fi

    if [[ -f ${v_fastload_dir}/${v_config_name}.dat ]]
    then
        v_object_table=`echo "${TBL_LOAD_CONTROL}" | tr '[A-Z]' '[a-z]'`
        v_object_schema=`echo "${v_object_table}" | cut -f1 -d'.'`
        v_object_name=`echo "${v_object_table}" | cut -f2 -d'.'`
        TMP_LOAD_CONTROL="tmp_${v_object_name}"

        v_sql_script="${v_fastload_dir}/${v_config_name}.sql"
        > ${v_sql_script}
       {
         echo '\set STOP_ON_ERROR ON;'
         echo "CREATE LOCAL TEMP TABLE ${TMP_LOAD_CONTROL} "
         echo "("
         echo " execution_id  integer "
         echo ",job_name      varchar(100) "
         echo ",module_name   varchar(100) "
         echo ",step_name     varchar(100) "
         echo ",status_code   varchar(2) "
         echo ",start_ts      timestamp(0) "
         echo ",finish_ts     timestamp(0) "
         echo ",restart_ts    timestamp(0) "
         echo ",restart_count integer "
         echo ",period_id     varchar(100) "
         echo ") ON COMMIT PRESERVE ROWS; "
         echo ""
         echo "COPY ${TMP_LOAD_CONTROL} FROM LOCAL '${v_fastload_dir}/${v_config_name}.dat' with delimiter as '|' null as '' DIRECT ABORT ON ERROR;"
         echo "INSERT INTO ${TBL_LOAD_CONTROL}"
         echo "(execution_id, job_name, module_name, step_name, status_code, start_ts, finish_ts, restart_ts, restart_count, period_id)"
         echo "SELECT"
         echo " execution_id, job_name, module_name, step_name, status_code, start_ts, finish_ts, restart_ts, restart_count, period_id"
         echo "FROM ${TMP_LOAD_CONTROL};"
        } >> ${v_sql_script}

        Func_SQL_Handler ${v_sql_script}
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        Func_Delete_File ${v_sql_script}

        if [[ ${v_return_code} -eq 0 ]]
        then
            for v_file_sync in `cat ${v_fastload_dir}/${v_config_name}.list`
            do
                v_file_dat=`echo ${v_file_sync} | sed s/'\.sync'$/'\.dat'/`

                Func_Delete_File ${v_file_sync}
                Func_Delete_File ${v_file_dat}
            done;
        fi
    fi

    ##! Func_Delete_Directory "${v_fastload_dir}"

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Insert_LoadSummary
# Function Description : Insert process summary into table load_summary
# Parameter            : 1. ETL_CONFIG_NAME
#                        2. Loading parameter
#*****************************************************************************************
Func_Insert_LoadSummary()
{
    v_error_message=''
    v_return_code=0
    v_config_name="${1}"
    v_fastload_dir="${PATH_STATUS}/summary/$$"
    Func_Create_Directory "${v_fastload_dir}"

    > ${v_fastload_dir}/${v_config_name}.dat
    > ${v_fastload_dir}/${v_config_name}.list

    for v_file_sync in `ls ${PATH_STATUS}/summary/${v_config_name}*.sync`
    do
        v_file_dat=`echo ${v_file_sync} | sed s/'\.sync'$/'\.dat'/`

        if [[ -f ${v_file_dat} ]]
        then
            v_file_name=`echo ${v_file_dat} | awk -F'/' '{print $NF}'`
            v_period_id=`echo ${v_file_name} | awk -F'_' '{print $NF}' | cut -f1 -d'.' |sed 's/-//g' `

            cat  ${v_file_dat} | sed s/$/"|${v_period_id}"/ >> ${v_fastload_dir}/${v_config_name}.dat
            echo ${v_file_sync} >> ${v_fastload_dir}/${v_config_name}.list
        fi
    done;

    if [[ -f ${v_fastload_dir}/${v_config_name}.dat ]]
    then
        v_total_rec=`head ${v_fastload_dir}/${v_config_name}.dat | wc -l`
        if [[ ${v_total_rec} -eq 0 ]]
        then
            Func_Delete_File ${v_fastload_dir}/${v_config_name}.dat
        fi
    fi

    if [[ -f ${v_fastload_dir}/${v_config_name}.dat ]]
    then
        v_object_table=`echo "${TBL_LOAD_SUMMARY}" | tr '[A-Z]' '[a-z]'`
        v_object_schema=`echo "${v_object_table}" | cut -f1 -d'.'`
        v_object_name=`echo "${v_object_table}" | cut -f2 -d'.'`
        TMP_LOAD_SUMMARY="tmp_${v_object_name}"

        v_sql_script="${v_fastload_dir}/${v_config_name}.sql"
        > ${v_sql_script}
       {
        echo '\set ON_ERROR_STOP ON;'
        echo "CREATE LOCAL TEMP TABLE ${TMP_LOAD_SUMMARY} "
        echo "( "
        echo "execution_id int, "
        echo "job_name        varchar(150), "
        echo "module_name     varchar(150), "
        echo "start_datetime  timestamp(0), "
        echo "finish_datetime timestamp(0), "
        echo "total_input     int, "
        echo "total_output    int, "
        echo "total_update    int, "
        echo "total_insert    int, "
        echo "total_error     int, "
        echo "period_id       varchar(100) "
        echo ") ON COMMIT PRESERVE ROWS; "
        echo ""
        echo "COPY ${TMP_LOAD_SUMMARY} FROM LOCAL '${v_fastload_dir}/${v_config_name}.dat' with delimiter as '|' null as '' DIRECT ABORT ON ERROR;"
        echo ""
        echo "INSERT INTO ${TBL_LOAD_SUMMARY} "
        echo "(execution_id, job_name, module_name, start_datetime, finish_datetime, total_input, total_output, total_update, total_insert,total_error, period_id)"
        echo "SELECT "
        echo " execution_id, job_name, module_name, start_datetime, finish_datetime, total_input, total_output, total_update, total_insert,total_error, period_id"
        echo "FROM ${TMP_LOAD_SUMMARY};"
        echo ""
       } >> ${v_sql_script}

        Func_SQL_Handler ${v_sql_script}
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        #Func_Delete_File ${v_sql_script}

        if [[ ${v_return_code} -eq 0 ]]
        then
            for v_file_sync in `cat ${v_fastload_dir}/${v_config_name}.list`
            do
                v_file_dat=`echo ${v_file_sync} | sed s/'\.sync'$/'\.dat'/`

               Func_Delete_File ${v_file_sync}
               Func_Delete_File ${v_file_dat}
            done;
        fi
    fi

    ##! Func_Delete_Directory "${v_fastload_dir}"

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

