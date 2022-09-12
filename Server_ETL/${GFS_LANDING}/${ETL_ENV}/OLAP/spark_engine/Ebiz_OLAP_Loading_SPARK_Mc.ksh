#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Loading_Impala_Mc.ksh
# Description    : Loading module control
# Parameter      : 1. AREA_CODE
#                  2. SUMMARY_NAME
#                  3. PERIOD_ID
# Create Date    : 12-FEB-2020                                                           #
# Author         : Gun Thep-injai                                                        #
# Usage          : N/A
##########################################################################################

#***************************************************************************************
#  Input argument
#***************************************************************************************
AREA_CODE="${1}"
SUMMARY_NAME="${2}"
PERIOD_ID="${3}"

#***************************************************************************************
#  Initialize variable
#***************************************************************************************
MODULE_START="$(date +'%Y-%m-%d %H:%M:%S')"
if [[ "${SUMMARY_EXT}" != "" ]]
then
    MODULE_NAME="Loading_Mc_${AREA_CODE}_${SUMMARY_NAME}:${SUMMARY_EXT}"
else
    MODULE_NAME="Loading_Mc_${AREA_CODE}_${SUMMARY_NAME}"
fi

unset MODULE_STEP
if [[ "${LOAD_METHOD}" == 'INSERT_ONLY' ]]
then
    MODULE_STEP[0]="Insert_Table_${SUMMARY_NAME}"
    
elif [[ "${LOAD_METHOD}" == 'TRUNCATE_INSERT' ]]
then
    MODULE_STEP[0]="Truncate_Table_${SUMMARY_NAME}"
    MODULE_STEP[1]="Insert_Table_${SUMMARY_NAME}"

elif [[ "${LOAD_METHOD}" == 'DAILY_SUMMARY' ]]
then
    MODULE_STEP[0]="Truncate_${SUMMARY_NAME}_DateID[${PERIOD_ID}]"
    MODULE_STEP[1]="Insert_${SUMMARY_NAME}_DateID[${PERIOD_ID}]"

elif [[ "${LOAD_METHOD}" == 'MONTHLY_SUMMARY' ]]
then
    MODULE_STEP[0]="Truncate_${SUMMARY_NAME}_MonthID[${PERIOD_ID}]"
    MODULE_STEP[1]="Insert_${SUMMARY_NAME}_MonthID[${PERIOD_ID}]"
fi

NUM_OF_STEP="${#MODULE_STEP[*]}"
START_STEP_INDEX=0

PATH_TEMP_DIR="${PATH_TEMP}/Loading_Mc"
INSERT_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${SUMMARY_NAME}_Loading_InsertResult.log"
QUERY_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${SUMMARY_NAME}_Loading_QueryResult.log"
##UPDATE_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${SUMMARY_NAME}_Loading_UpdateResult.log"
##DELETE_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${SUMMARY_NAME}_Loading_DeleteResult.log"
LOG_FILE="${PATH_LOG}/${AREA_CODE}/${EXECUTION_ID}_${JOB_NAME}.log"

export TOTAL_COUNT=0
export TOTAL_INPUT=0
export TOTAL_INSERT=0
##TOTAL_UPDATE=0
##TOTAL_DELETE=0

FAIL_STEP_NAME=''
MC_ERROR_MESSAGE=''
MC_RETURN_CODE=0
ERROR_MESSAGE=''
RETURN_CODE=0

Func_Create_Directory "${PATH_TEMP_DIR}"

#****************************************************************************************
# Function Name        : Func_Insert_Target_Step
# Function Description : Insert data to target table
#****************************************************************************************
Func_Insert_Target_Step()
{	
    v_error_message=''
    v_return_code=0

    v_source_table="${1}"
    v_target_table="${2}"

    Func_IMP_Is_Table_Exist "${v_source_table}"
    v_table_exist="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        if [[ ${v_table_exist} -gt 0 ]]
        then
            v_insert_script="${PATH_TEMP_DIR}/$$_InsertTarget.sql"
            > ${v_insert_script}

            echo "insert into ${v_target_table}    " >> ${v_insert_script}
            echo "select * from ${v_source_table}; " >> ${v_insert_script}
            echo "refresh ${v_target_table};       " >> ${v_insert_script}

            Func_SPARK_SQL_Handler ${v_insert_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"

            ## Get Log step Insert_to_Target to INSERT_RESULT's file ##
            tail -4 ${LOG_FILE} > ${INSERT_RESULT}

            Func_Delete_File ${v_insert_script}
        else
            v_error_message="Load table not exist, ${v_source_table}"
            v_return_code=9
        fi
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Truncate_Target_Step
# Function Description : Insert data to target table
#****************************************************************************************
Func_Truncate_Target_Step()
{
    v_error_message=''
    v_return_code=0
    v_scma_tbl_name="${1}"

    Func_IMP_Is_Table_Exist "${v_scma_tbl_name}"
    v_table_exist="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        if [[ ${v_table_exist} -gt 0 ]]
        then
            Func_IMP_Truncate_Table "${v_scma_tbl_name}"
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        else
            v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
            v_return_code=9
        fi
    fi
    
    if [[ ${v_return_code} -eq 0 ]]
    then
        if [[ ${v_table_exist} -gt 0 ]]
        then
            v_query_script="${PATH_TEMP_DIR}/$$_QueryTarget.sql"
            > ${v_query_script}
            
            echo "                                       " >> ${v_query_script}
            echo "select count(*) from ${v_scma_tbl_name}" >> ${v_query_script}
            echo ";                                      " >> ${v_query_script}
            echo "                                       " >> ${v_query_script}

            Func_SPARK_SQL_Handler ${v_query_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"

            ## Get Log step Query to QUERY_RESULT's file ##
            tail -4 ${LOG_FILE} > ${QUERY_RESULT}
            
            if [[ ${v_return_code} -eq 0 ]]
            then
                Func_IMP_Get_Effective_Record ${QUERY_RESULT}
                TOTAL_COUNT="${RESULT_VALUE}"
            fi
            
            if [[ ${TOTAL_COUNT} -gt 0 ]]
            then 
                Func_IMP_Truncate_Table "${v_scma_tbl_name}"
                v_error_message="${ERROR_MESSAGE}"
                v_return_code="${RETURN_CODE}"
            fi
        else
            v_error_message="Target table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
            v_return_code=9
        fi
        Func_Delete_File ${v_query_script}
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Truncate_Partition_Step
# Function Description : Delete daily data from target
#****************************************************************************************
Func_Truncate_Partition_Step()
{
    v_error_message=''
    v_return_code=0
    v_scma_tbl_name="${1}"
    v_period_col=`echo "${KEY1_COLUMN}" |awk -F',' '{print $1}'| sed s/' '/''/g`
    v_period_id=$(echo "${PERIOD_ID}" |awk '{print substr($1,1,4)"-"substr($1,5,2)"-"substr($1,7,2)}')

    Func_IMP_Is_Table_Exist "${v_scma_tbl_name}"
    v_table_exist="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        if [[ ${v_table_exist} -gt 0 ]]
        then
            v_query_script="${PATH_TEMP_DIR}/$$_QueryTarget.sql"
            > ${v_query_script}
            
            echo "                                       " >> ${v_query_script}
            echo "select count(*) from ${v_scma_tbl_name}" >> ${v_query_script}
            echo "where ${v_period_col}='${v_period_id}';" >> ${v_query_script}

            Func_SPARK_SQL_Handler ${v_query_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"

            ## Get Log step Query to QUERY_RESULT's file ##
            tail -4 ${LOG_FILE} > ${QUERY_RESULT}
            
            TOTAL_COUNT=`cat "${QUERY_RESULT}" | grep '|' | tail -1 | cut -f2 -d'|' | awk -F' ' '{print $1}'`
            
            if [[ ${TOTAL_COUNT} -gt 0 ]]
            then 
                v_delete_script="${PATH_TEMP_DIR}/$$_DeleteTarget.sql"
                > ${v_delete_script}

                echo " " >> ${v_delete_script}
                ##! echo "alter table ${v_scma_tbl_name} drop partition (${v_period_col}='${PERIOD_ID}')" >> ${v_delete_script}
                echo "alter table ${v_scma_tbl_name} drop partition (${v_period_col}='${v_period_id}'); " >> ${v_delete_script}
                echo "invalidate metadata ${v_scma_tbl_name}; "                                   >> ${v_delete_script}
                
                Func_SPARK_SQL_Handler ${v_delete_script}
                v_error_message="${ERROR_MESSAGE}"
                v_return_code="${RETURN_CODE}"
            elif [[ ${v_return_code} -ne 0 ]] && [[ ${TOTAL_COUNT} -eq 0 ]]
            then
                v_return_code=0
                v_error_message=''
            fi
        else
            v_error_message="Target table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
            v_return_code=9
        fi
        Func_Delete_File ${v_query_script}
        Func_Delete_File ${v_delete_script}
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}


#****************************************************************************************
# Function Name        : Func_Insert_Partition_Step
# Function Description : Delete daily data from target
#****************************************************************************************
Func_Insert_Partition_Step()
{
    v_error_message=''
    v_return_code=0
    v_source_table="${1}"
    v_target_table="${2}"
    v_period_col=`echo "${KEY1_COLUMN}" | sed s/' '/''/g`

    v_period_col_del=`echo "${KEY1_COLUMN}" |awk -F',' '{print $1}'| sed s/' '/''/g`
    v_period_id_del=$(echo "${PERIOD_ID}"   |awk '{print substr($1,1,4)"-"substr($1,5,2)"-"substr($1,7,2)}')

    Func_IMP_Is_Table_Exist "${v_source_table}"
    v_table_exist="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        if [[ ${v_table_exist} -gt 0 ]]
        then
            v_insert_script="${PATH_TEMP_DIR}/$$_InsertTarget.sql"
            > ${v_insert_script}
            echo "alter table ${v_target_table} drop if exists partition (${v_period_col_del}='${v_period_id_del}'); " >> ${v_insert_script}
            echo "invalidate metadata ${v_target_table}; "                                                   >> ${v_insert_script}

            Func_IMP_Get_Table_Column "${v_target_table}"
            v_column_tbl="${RESULT_VALUE}"
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
            
            if [[ ${v_return_code} -eq 0 ]] && [[ "${v_column_tbl}" != '' ]]
            then
                v_ctn_col_tbl=`echo "${v_column_tbl}" | wc -l`
                ## Cut last record(partition column) ##
                v_column_tbl=`echo "${v_column_tbl}" | awk '{if((NR!=1)){if(NR==2){print "  "$0}else{print ", "$0}}}' parti_line=${v_ctn_col_tbl}`
                
                echo "insert into ${v_target_table} partition (${v_period_col}) "                  >> ${v_insert_script}
                echo "select                                                                     " >> ${v_insert_script}
                echo "${v_column_tbl}                                                            " >> ${v_insert_script}
                echo "from ${v_source_table}                                                     " >> ${v_insert_script}
                echo ";                                                                          " >> ${v_insert_script}
                
                Func_SPARK_SQL_Handler ${v_insert_script}
                v_error_message="${ERROR_MESSAGE}"
                v_return_code="${RETURN_CODE}"
                
                ## Get Log step Query to QUERY_RESULT's file ##
                tail -4 ${LOG_FILE} > ${INSERT_RESULT}
                
                Func_Delete_File ${v_insert_script}
            fi
        else
            v_error_message="Table not exist, ${v_source_table}"
            v_return_code="${RETURN_CODE}"
        fi
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}


###  #****************************************************************************************
###  # Function Name        : Func_Truncate_Monthly_Step
###  # Function Description : Delete daily data from target
###  #****************************************************************************************
###  Func_Truncate_Monthly_Step()
###  {
###      v_error_message=''
###      v_return_code=0
###  
###      v_period_col=`echo "${KEY1_COLUMN}" | sed s/' '/''/g`
###  
###      Func_Describe_Table "${TARGET_SCHEMA}.${TARGET_TABLE}"
###      v_table_desc="${RESULT_VALUE}"
###      v_error_message="${ERROR_MESSAGE}"
###      v_return_code="${RETURN_CODE}"
###  
###      if [[ ${v_return_code} -eq 0 ]]
###      then
###          v_delete_script="${PATH_TEMP_DIR}/$$_DeleteTarget.sql"
###          > ${v_delete_script}
###  
###          v_data_type=`echo "${v_table_desc}" | grep ${v_period_col} | awk -F'|' '{print $2}' | awk -F'(' '{print $1}'`
###          v_data_type=`echo ${v_data_type}` #-- trim space
###  
###          > ${DELETE_RESULT}
###          echo "\o ${DELETE_RESULT}"                           >> ${v_delete_script}
###          echo "delete from ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_delete_script}
###  
###          if [[ "${v_data_type}" == 'integer' ]]
###          then
###              echo "where ${v_period_col} = ${MONTH_ID}; " >> ${v_delete_script}
###          elif [[ "${v_data_type}" == 'timestamp' ]]
###          then
###              echo "where ${v_period_col} >= '${MONTH_FDATE} 00:00:00' " >> ${v_delete_script}
###              echo "  and ${v_period_col} <= '${MONTH_LDATE} 23:59:59';" >> ${v_delete_script}
###          elif [[ "${v_data_type}" == 'date' ]]
###          then
###              echo "where ${v_period_col} >= '${MONTH_FDATE}' " >> ${v_delete_script}
###              echo "  and ${v_period_col} <= '${MONTH_LDATE}';" >> ${v_delete_script}
###          elif [[ ( "${v_data_type}" == 'character varying' ) || ( "${v_data_type}" == 'character' ) ]]
###          then
###              echo "where ${v_period_col} = '${MONTH_ID}';" >> ${v_delete_script}
###          else
###              v_error_message="Period data type '${v_data_type}' not support, column ${v_period_col}."
###              v_return_code=9
###          fi
###  
###          if [[ ${v_return_code} -eq 0 ]]
###          then
###              Func_IMP_SQL_Handler ${v_delete_script}
###              v_error_message="${ERROR_MESSAGE}"
###              v_return_code="${RETURN_CODE}"
###          fi
###  
###          Func_Delete_File ${v_delete_script}
###          cat ${DELETE_RESULT} >> ${LOG_FILE}
###      else
###          v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
###          v_return_code="${RETURN_CODE}"
###      fi
###  
###      ERROR_MESSAGE="${v_error_message}"
###      RETURN_CODE="${v_return_code}"
###      return ${v_return_code}
###  }
###  
###  
###  #****************************************************************************************
###  # Function Name        : Func_Insert_Monthly_Step
###  # Function Description : Delete daily data from target
###  #****************************************************************************************
###  Func_Insert_Monthly_Step()
###  {
###      v_error_message=''
###      v_return_code=0
###  
###      v_period_col=`echo "${KEY1_COLUMN}" | sed s/' '/''/g`
###  
###      Func_Describe_Table "${TARGET_SCHEMA}.${TARGET_TABLE}"
###      v_table_desc="${RESULT_VALUE}"
###      v_error_message="${ERROR_MESSAGE}"
###      v_return_code="${RETURN_CODE}"
###  
###      if [[ ${v_return_code} -eq 0 ]]
###      then
###          v_insert_script="${PATH_TEMP_DIR}/$$_InsertTarget.sql"
###          > ${v_insert_script}
###  
###          v_data_type=`echo "${v_table_desc}" | grep ${v_period_col} | awk -F'|' '{print $2}' | awk -F'(' '{print $1}'`
###          v_data_type=`echo ${v_data_type}` #-- trim space
###  
###          > ${INSERT_RESULT}
###          echo "\o ${INSERT_RESULT}"                           >> ${v_insert_script}
###          echo "insert into ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_insert_script}
###          echo "select * from ${DB_STAGE}.${RTG_TABLE_NAME}  " >> ${v_insert_script}
###  
###          if [[ "${v_data_type}" == 'integer' ]]
###          then
###              echo "where ${v_period_col} = ${MONTH_ID}; " >> ${v_insert_script}
###          elif [[ "${v_data_type}" == 'timestamp' ]]
###          then
###              echo "where ${v_period_col} >= '${MONTH_FDATE} 00:00:00' " >> ${v_insert_script}
###              echo "  and ${v_period_col} <= '${MONTH_LDATE} 23:59:59';" >> ${v_insert_script}
###          elif [[ "${v_data_type}" == 'date' ]]
###          then
###              echo "where ${v_period_col} >= '${MONTH_FDATE}' " >> ${v_insert_script}
###              echo "  and ${v_period_col} <= '${MONTH_LDATE}';" >> ${v_insert_script}
###          elif [[ ( "${v_data_type}" == 'character varying' ) || ( "${v_data_type}" == 'character' ) ]]
###          then
###              echo "where ${v_period_col} = '${MONTH_ID}';" >> ${v_insert_script}
###          else
###              v_error_message="Period data type '${v_data_type}' not support, column ${v_period_col}."
###              v_return_code=9
###          fi
###  
###          if [[ ${v_return_code} -eq 0 ]]
###          then
###  #Modify: 2016-09-02
###              echo "truncate table ${DB_STAGE}.${RTG_TABLE_NAME};" >> ${v_insert_script}
###  
###              Func_IMP_SQL_Handler ${v_insert_script}
###              v_error_message="${ERROR_MESSAGE}"
###              v_return_code="${RETURN_CODE}"
###          fi
###  
###          Func_Delete_File ${v_insert_script}
###          cat ${INSERT_RESULT} >> ${LOG_FILE}
###      else
###          v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
###          v_return_code="${RETURN_CODE}"
###      fi
###  
###      ERROR_MESSAGE="${v_error_message}"
###      RETURN_CODE="${v_return_code}"
###      return ${v_return_code}
###  }

#****************************************************************************************
# Function Name        : Func_Loading_Summary
# Function Description : Display summary
# Parameter            : N/A
#****************************************************************************************
Func_Loading_Summary()
{
    v_timestamp="$(date +'%Y-%m-%d %H:%M:%S')"
    v_start="${MODULE_START}"
    v_finish="${v_timestamp}"
    v_input=0
    v_output=0
    ##v_update=0
    v_delete=0
    v_insert=0
    v_error=0

    if [[ "${LOAD_METHOD}" == 'INSERT_ONLY' ]]
    then
        v_input=`echo ${TOTAL_INPUT}`
        v_insert=`echo ${TOTAL_INSERT}`
    
        echo "## [${v_timestamp}] -------------------------------------------------------"
        echo "## [${v_timestamp}] SUMMARY"
        echo "## [${v_timestamp}] Total Input    : ${v_input}"
        echo "## [${v_timestamp}] Total Insert   : ${v_insert}"
    
    elif [[ ( "${LOAD_METHOD}" == 'FULL_REFRESH' ) || ( "${LOAD_METHOD}" == 'DAILY_SUMMARY' ) || ( "${LOAD_METHOD}" == 'MONTHLY_SUMMARY' ) ]]
    then
        v_input=`echo ${TOTAL_INPUT}`
        v_delete=`echo ${TOTAL_COUNT}`
        v_insert=`echo ${TOTAL_INSERT}`
    
        echo "## [${v_timestamp}] -------------------------------------------------------"
        echo "## [${v_timestamp}] SUMMARY"
        echo "## [${v_timestamp}] Total Input    : ${v_input}"
        echo "## [${v_timestamp}] Total Delete   : ${v_delete}"
        echo "## [${v_timestamp}] Total Insert   : ${v_insert}"
    fi

    Func_Insert_Summary_Log "${v_start}" "${v_finish}" "${v_input}" "${v_output}" "${v_update}" "${v_insert}" "${v_error}"
}

#****************************************************************************************
# Function Name            : Func_Loading_Module_Control
# Function Description     : Loading transition control.
#****************************************************************************************
Func_Loading_Module_Control()
{
    v_step_error=''
    v_step_return=0
    v_status_code=''
    v_exec_step=${START_STEP_INDEX}
	
    Func_IMP_Is_Table_Exist "${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_table_exist="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]] && [[ ${v_table_exist} -gt 0 ]]
    then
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
        
            if [[ "${LOAD_METHOD}" == 'INSERT_ONLY' ]]
            then
                case ${v_exec_step} in
                    0) Func_Insert_Target_Step "${DB_STAGE}.${RTG_TABLE_NAME}" "${TARGET_SCHEMA}.${TARGET_TABLE}" ;;
                esac
            elif [[ "${LOAD_METHOD}" == 'TRUNCATE_INSERT' ]]
            then
                case ${v_exec_step} in
                    0) Func_Truncate_Target_Step "${TARGET_SCHEMA}.${TARGET_TABLE}" ;;
                    1) Func_Insert_Target_Step "${DB_STAGE}.${RTG_TABLE_NAME}" "${TARGET_SCHEMA}.${TARGET_TABLE}" ;;
                esac
            elif [[ "${LOAD_METHOD}" == 'DAILY_SUMMARY' ]]
            then
                case ${v_exec_step} in
                    0) Func_Truncate_Partition_Step "${TARGET_SCHEMA}.${TARGET_TABLE}" ;;
                    1) Func_Insert_Partition_Step "${DB_STAGE}.${RTG_TABLE_NAME}" "${TARGET_SCHEMA}.${TARGET_TABLE}" ;;
                esac
            elif [[ "${LOAD_METHOD}" == 'MONTHLY_SUMMARY' ]]
            then
                case ${v_exec_step} in
                    0) Func_Truncate_Partition_Step "${TARGET_SCHEMA}.${TARGET_TABLE}" ;;
                    1) Func_Insert_Partition_Step "${DB_STAGE}.${RTG_TABLE_NAME}" "${TARGET_SCHEMA}.${TARGET_TABLE}" ;;
                esac
            fi
        
            v_step_error="${ERROR_MESSAGE}"
            v_step_return="${RETURN_CODE}"
        
            case ${v_step_return} in
                0) v_status_code='C' ;;
                5) v_status_code='W' ;;
                9) v_status_code='F' ;;
            esac
        
            if [[ ( ${v_step_return} -eq 5 ) || ( ${v_step_return} -eq 9 ) ]]
            then
                Func_PrintAlert_Log "${v_status_code}" "${v_step_error}"
            fi
        
            Func_PrintLog_End_Step "${v_status_code}"
            Func_Update_End_Job "${EXECUTION_ID}" "${JOB_NAME}" "${MODULE_NAME}" "${MODULE_STEP[${v_exec_step}]}" "${v_status_code}"
        
            if [[ "${v_status_code}" == "F" ]]
            then
                break;
            fi
        
            v_exec_step=`expr ${v_exec_step} + 1`
        done
        
        ### if [[ ${v_step_return} -eq 0 ]]
        ### then    
        ###     echo "truncate table ${DB_STAGE}.${RTG_TABLE_NAME};" >> ${v_insert_script}
        
        ### Func_IMP_Invalidate_Metadata "${TARGET_SCHEMA}.${TARGET_TABLE}"
    else
        v_step_return=9
        v_step_error="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
    fi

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

    if [[ "${SUMMARY_EXT}" != "" ]]
    then
        Func_PrintHeader_ModuleInfo "${EXECUTION_ID}" "${MODULE_NAME}" "${TARGET_SCHEMA}.${TARGET_TABLE}:${SUMMARY_EXT}"
    else
        Func_PrintHeader_ModuleInfo "${EXECUTION_ID}" "${MODULE_NAME}" "${TARGET_SCHEMA}.${TARGET_TABLE}"
    fi

    Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
    return ${RETURN_CODE}
fi

if [[ "${SUMMARY_EXT}" != "" ]]
then
    Func_PrintHeader_ModuleInfo "${EXECUTION_ID}" "${MODULE_NAME}" "${TARGET_SCHEMA}.${TARGET_TABLE}:${SUMMARY_EXT}"
else
    Func_PrintHeader_ModuleInfo "${EXECUTION_ID}" "${MODULE_NAME}" "${TARGET_SCHEMA}.${TARGET_TABLE}"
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
    Func_Loading_Module_Control
    MC_ERROR_MESSAGE="${ERROR_MESSAGE}"
    MC_RETURN_CODE="${RETURN_CODE}"

    if [[ ${RETURN_CODE} -ne 9 ]]
    then
        Func_IMP_Get_Table_Record "${DB_STAGE}.${RTG_TABLE_NAME}"
        TOTAL_INPUT="${RESULT_VALUE}"

        Func_IMP_Get_Effective_Record ${INSERT_RESULT}
        TOTAL_INSERT="${RESULT_VALUE}"

        ##Func_Get_Effective_Record ${UPDATE_RESULT}
        TOTAL_UPDATE="0"

        ##Func_IMP_Get_Effective_Record ${DELETE_RESULT}
        TOTAL_DELETE="0"

        ERROR_MESSAGE="${MC_ERROR_MESSAGE}"
        RETURN_CODE="${MC_RETURN_CODE}"

        Func_Delete_File ${INSERT_RESULT}
        ##Func_Delete_File ${UPDATE_RESULT}
        ##Func_Delete_File ${DELETE_RESULT}
    fi
fi

case ${RETURN_CODE} in
    0) JOB_STATUS='C' ;;
    5) JOB_STATUS='W' ;;
    9) JOB_STATUS='F' ;;
esac

if [[ ${RETURN_CODE} = 0 ]];
then
   Func_Loading_Summary
fi

Func_Update_End_Job "${EXECUTION_ID}" "${JOB_NAME}" "${MODULE_NAME}" "N/A" "${JOB_STATUS}"

ERROR_MESSAGE="${MC_ERROR_MESSAGE}"
RETURN_CODE="${MC_RETURN_CODE}"
return ${RETURN_CODE}

