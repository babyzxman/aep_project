#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Loading_Vertica_Mc.ksh
# Description    : Loading module control
# Parameter      : 1. AREA_CODE
#                  2. SUMMARY_NAME
#                  3. SUMMARY_EXT
#                  4. PERIOD_ID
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
SUMMARY_EXT="${4}"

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
elif [[ "${LOAD_METHOD}" == 'DELETE_INSERT' ]]
then
    MODULE_STEP[0]="Delete_Table_${SUMMARY_NAME}"
    MODULE_STEP[1]="Insert_Table_${SUMMARY_NAME}"
elif [[ "${LOAD_METHOD}" == 'TRUNCATE_INSERT' ]]
then
    MODULE_STEP[0]="Truncate_Table_${SUMMARY_NAME}"
    MODULE_STEP[1]="Insert_Table_${SUMMARY_NAME}"
elif [[ "${LOAD_METHOD}" == 'UPDATE_INSERT' ]]
then
    MODULE_STEP[0]="Update_Table_${SUMMARY_NAME}"
    MODULE_STEP[1]="Insert_Table_${SUMMARY_NAME}"

elif [[ "${LOAD_METHOD}" == 'UPDATE_INSERT2' ]]
then
    MODULE_STEP[0]="Update_Type2_Table_${SUMMARY_NAME}"
    MODULE_STEP[1]="Insert_Type2_Table_${SUMMARY_NAME}"
elif [[ "${LOAD_METHOD}" == 'DAILY_SUMMARY' ]]
then
    MODULE_STEP[0]="Delete_${SUMMARY_NAME}_DateID[${PERIOD_ID}]"
    MODULE_STEP[1]="Insert_${SUMMARY_NAME}_DateID[${PERIOD_ID}]"

elif [[ "${LOAD_METHOD}" == 'MONTHLY_SUMMARY' ]]
then
    MODULE_STEP[0]="Delete_${SUMMARY_NAME}_MonthID[${PERIOD_ID}]"
    MODULE_STEP[1]="Insert_${SUMMARY_NAME}_MonthID[${PERIOD_ID}]"

elif [[ "${LOAD_METHOD}" == "HISTORY_INSERT" ]]
then
    MODULE_STEP[0]="Update_History_Table_${TARGET_TABLE}"
    MODULE_STEP[1]="Insert_History_Table_${TARGET_TABLE}"
fi

NUM_OF_STEP="${#MODULE_STEP[*]}"
START_STEP_INDEX=0

PATH_TEMP_DIR="${PATH_TEMP}/Loading_Mc"
INSERT_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${SUMMARY_NAME}_Loading_InsertResult.log"
UPDATE_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${SUMMARY_NAME}_Loading_UpdateResult.log"
DELETE_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${SUMMARY_NAME}_Loading_DeleteResult.log"
TRUNCATE_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${SUMMARY_NAME}_Loading_TruncateResult.log"
TRUNCATE_READY_TEMP_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${SUMMARY_NAME}_Loading_Truncate_ReadyToTargetResult.log"
LOG_FILE="${PATH_LOG}/${AREA_CODE}/${EXECUTION_ID}_${JOB_NAME}.log"

export TOTAL_INPUT=0
export TOTAL_INSERT=0
export TOTAL_UPDATE=0
export TOTAL_DELETE=0

FAIL_STEP_NAME=''
MC_ERROR_MESSAGE=''
MC_RETURN_CODE=0
ERROR_MESSAGE=''
RETURN_CODE=0

Func_Create_Directory "${PATH_TEMP_DIR}"

#****************************************************************************************
# Function Name        : Func_Insert_Target_Step_old
# Function Description : Insert data to target table
#****************************************************************************************
Func_Insert_Target_Step_old()
{
    v_error_message=''
    v_return_code=0

    Func_Is_Table_Exist "${DB_STAGE}.${RTG_TABLE_NAME}"
    v_table_exist="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        if [[ ${v_table_exist} -gt 0 ]]
        then
            v_insert_script="${PATH_TEMP_DIR}/$$_InsertTarget.sql"
            > ${v_insert_script}

            > ${INSERT_RESULT}
            echo "\o ${INSERT_RESULT}"                           >> ${v_insert_script}
            echo "insert /*+direct*/ into ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_insert_script}
            echo "select * from ${DB_STAGE}.${RTG_TABLE_NAME}; " >> ${v_insert_script}
            
          #  Func_SQL_Handler ${v_insert_script}
            Func_SQL_Handler_With_Label  ${v_insert_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"

            cat ${INSERT_RESULT} >> ${LOG_FILE}
        fi
    else
        v_error_message="Load table not exist, ${DB_STAGE}.${RTG_TABLE_NAME}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Insert_Target_Step
# Function Description : Insert data to target table
#****************************************************************************************
Func_Insert_Target_Step()
{
    v_error_message=''
    v_return_code=0
    v_target_table=$(echo "${TARGET_TABLE}" |tr '[A-Z]' '[a-z]')

    Func_Describe_Table "${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_insert_script="${PATH_TEMP_DIR}/$$_InsertTarget.sql"
        > ${v_insert_script}

        v_col_list=$(echo "${v_table_desc}" | grep ${v_target_table} | awk -F'|' '{print $3}') # get list-columns

        > ${INSERT_RESULT}
        echo "\o ${INSERT_RESULT}"                           >> ${v_insert_script}
        echo "insert into ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_insert_script}
        echo "("                                             >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "    ${v_col}" >> ${v_insert_script}
                v_first_col='N'
            else
                echo "   ,${v_col}" >> ${v_insert_script}
            fi
        done
	 
        echo ") "                                                 >> ${v_insert_script}
        echo "select "                                            >> ${v_insert_script}
	 
        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "    rtg.${v_col}" >> ${v_insert_script}
                v_first_col='N'
            elif [[ "${v_col}" == "execution_id" ]]
            then
                echo "   ,${EXECUTION_ID}::INT as execution_id" >> ${v_insert_script}
            elif [[ "${v_col}" == "process_name" ]]
            then
                echo "   ,'${SUMMARY_NAME}' as process_name"    >> ${v_insert_script}
            elif [[ "${v_col}" == "dw_last_update_time" ]]
            then
                echo "   ,now()::timestamp(0) as dw_last_update_time" >> ${v_insert_script}
            else
                echo "   ,rtg.${v_col}" >> ${v_insert_script}
            fi
        done

        echo "from ${DB_STAGE}.${RTG_TABLE_NAME} rtg;"    >> ${v_insert_script}

      #  Func_SQL_Handler ${v_insert_script}
        Func_SQL_Handler_With_Label ${v_insert_script}
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        ## Func_Delete_File ${v_insert_script}
        cat ${INSERT_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Load table not exist, ${DB_STAGE}.${RTG_TABLE_NAME}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}


#****************************************************************************************
# Function Name        : Func_Truncate_ReadyToTarget_temp_Table
# Function Description : Truncate data on Readly to target temporary table after Target loaded
#****************************************************************************************
Func_Truncate_ReadyToTarget_temp_Table()
{
    v_error_message=''
    v_return_code=0

    Func_Describe_Table "${DB_STAGE}.${RTG_TABLE_NAME}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_truncate_ReadyTemp_script="${PATH_TEMP_DIR}/$$_TruncateReadyToTarget_Temp.sql"
        > ${v_truncate_ReadyTemp_script}

        > ${TRUNCATE_READY_TEMP_RESULT}
        echo "\o ${TRUNCATE_READY_TEMP_RESULT}"               >> ${v_truncate_ReadyTemp_script}
        echo "TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME}; " >> ${v_truncate_ReadyTemp_script}

        if [[ ${v_return_code} -eq 0 ]]
        then
           # echo "## $(date +'[%Y-%m-%d %H:%M:%S]') Clear Readly to target temporary table"
           # echo "## $(date +'[%Y-%m-%d %H:%M:%S]') Truncating a ${DB_STAGE}.${RTG_TABLE_NAME} table."
            Func_PrintStep_Startup "Truncate_ReadyToTarget_Temp_Table[${DB_STAGE}.${RTG_TABLE_NAME}]"
            Func_SQL_Handler ${v_truncate_ReadyTemp_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

        cat ${TRUNCATE_READY_TEMP_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Don't need to clear ${DB_STAGE}.${RTG_TABLE_NAME} temp table."
        v_return_code="0"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}


#****************************************************************************************
# Function Name        : Func_Insert_Process_Load_Summary_Info
# Function Description : Insert loaded information to Mysql, record count info
#****************************************************************************************
Func_Insert_Process_Load_Summary_Info()
{
    v_proc_name=$1
    v_db_name=$2
    v_tbl_name=$3
    v_ttl_rc=$(echo $4 | tr -d " ")
    v_ttl_ins_rc=$(echo $5 | tr -d " ")
    v_ttl_upd_rc=$(echo $6 | tr -d " ")
    v_ttl_del_rc=$(echo $7 | tr -d " ")
    v_businessdt=$(echo $8 | tr -d " ")
    v_error_message=''
    v_return_code=0
  #  Func_Check_Exists_MySQL_Table ""
   if [[ ${v_return_code} -eq 0 ]]
    then

        v_Insert_SUM_Info_script="${PATH_TEMP_DIR}/$$_${RANDOM}_MySql_Proc_Sum_Info.sql"
        > ${v_Insert_SUM_Info_script}

        echo "replace into aep_process_summary" >>  ${v_Insert_SUM_Info_script}
        echo "(process_name,database_name,table_name,total_record,total_inserted_record,total_updated_record,total_deletd_record,business_date,update_dttm)" >>  ${v_Insert_SUM_Info_script}
        echo "values" >>  ${v_Insert_SUM_Info_script}
        echo "('${v_proc_name}','${v_db_name}','${v_tbl_name}',${v_ttl_rc},${v_ttl_ins_rc},${v_ttl_upd_rc},${v_ttl_del_rc},'${v_businessdt}', CURRENT_TIMESTAMP);" >>  ${v_Insert_SUM_Info_script} 
        Func_PrintStep_Startup "Insert_AEP_Process_Summary_Info[aep_process_summary:${v_ttl_rc},${v_ttl_ins_rc},${v_ttl_upd_rc},${v_ttl_del_rc},'${v_businessdt}']" 
        Func_MySQL_Handler ${v_Insert_SUM_Info_script}
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        ERROR_MESSAGE="${v_error_message}"
        RETURN_CODE="${v_return_code}"

        Func_Delete_File ${v_Insert_SUM_Info_script}
    fi
    return ${v_return_code}

}

#****************************************************************************************
# Function Name        : Func_Delete_Target_Step
# Function Description : Insert data to target table
#****************************************************************************************
Func_Delete_Target_Step()
{
    v_error_message=''
    v_return_code=0

    Func_Describe_Table "${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_delete_script="${PATH_TEMP_DIR}/$$_DeleteTarget.sql"
        > ${v_delete_script}

        > ${DELETE_RESULT}
        echo "\o ${DELETE_RESULT}"                            >> ${v_delete_script}
        echo "delete from ${TARGET_SCHEMA}.${TARGET_TABLE}; " >> ${v_delete_script}

        if [[ ${v_return_code} -eq 0 ]]
        then
           # Func_SQL_Handler ${v_delete_script}
            Func_SQL_Handler_With_Label ${v_delete_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

        cat ${DELETE_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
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

    Func_Describe_Table "${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_truncate_script="${PATH_TEMP_DIR}/$$_TruncateTarget.sql"
        > ${v_truncate_script}

        > ${TRUNCATE_RESULT}
        echo "\o ${TRUNCATE_RESULT}"                            >> ${v_truncate_script}
        echo "TRUNCATE TABLE ${TARGET_SCHEMA}.${TARGET_TABLE}; " >> ${v_truncate_script}

        if [[ ${v_return_code} -eq 0 ]]
        then
            Func_SQL_Handler ${v_truncate_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

        cat ${TRUNCATE_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Update_Exist_Step
# Function Description : Update data to target table
#****************************************************************************************
Func_Update_Exist_Step()
{
    v_error_message=''
    v_return_code=0

    v_target_schema="${TARGET_SCHEMA}"
    v_target_table="${TARGET_TABLE}"
    v_staging_schema="${DB_STAGE}"
    v_staging_table="${RTG_TABLE_NAME}"

    v_primary_key=`echo "${KEY1_COLUMN}" | sed s/','/' '/g`

    Func_Describe_Table "${v_target_schema}.${v_target_table}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_update_script="${PATH_TEMP_DIR}/$$_UpdateExist.sql"
        > ${v_update_script}

        v_col_list=$(echo "${v_table_desc}" | grep ${v_target_table} | awk -F'|' '{print $3}')

        > ${UPDATE_RESULT}
        echo "\o ${UPDATE_RESULT}"                          >> ${v_update_script}
        echo "update ${v_target_schema}.${v_target_table}"  >> ${v_update_script}
        echo "set "                                         >> ${v_update_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            v_pk_col='N'
            for v_pk in `echo ${v_primary_key}`
            do
                if [[ "${v_pk}" == "${v_col}" ]]
                then
                    v_pk_col='Y'
                    break
                fi
            done

            if [[ ${v_pk_col} == 'N' ]]
            then
                if [[ "${v_first_col}" == "Y" ]]
                then
                    echo " ${v_col} = rtg.${v_col}" >> ${v_update_script}
                    v_first_col='N'
                elif [[ "${v_col}" == "execution_id" ]]
                then
                    echo ",${v_col} = ${EXECUTION_ID}::INT" >> ${v_update_script}
                elif [[ "${v_col}" == "process_name" ]]
                then
                    echo ",${v_col} = '${SUMMARY_NAME}'" >> ${v_update_script}
                elif [[ "${v_col}" == "dw_last_update_time" ]]
                then
                    echo ",${v_col} = now()::timestamp(0)" >> ${v_update_script}
                else
                    echo ",${v_col} = rtg.${v_col}" >> ${v_update_script}
                fi
            fi
        done

        echo "from ${v_staging_schema}.${v_staging_table} rtg" >> ${v_update_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            v_pk_col='N'
            for v_pk in `echo ${v_primary_key}`
            do
                if [[ "${v_pk}" == "${v_col}" ]]
                then
                    v_pk_col='Y'
                    break
                fi
            done

            if [[ ${v_pk_col} == 'Y' ]]
            then
                if [[ "${v_first_col}" == "Y" ]]
                then
                    echo "where ${v_target_schema}.${v_target_table}.${v_col} = rtg.${v_col}" >> ${v_update_script}
                    v_first_col='N'
                else
                    echo "and   ${v_target_schema}.${v_target_table}.${v_col} = rtg.${v_col}" >> ${v_update_script}
                fi
            fi
        done

        echo "; " >> ${v_update_script}
        
       # Func_SQL_Handler ${v_update_script}
        Func_SQL_Handler_With_Label ${v_update_script}
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        ## Func_Delete_File ${v_update_script}
        cat ${UPDATE_RESULT} >> ${LOG_FILE}
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Insert_NotExist_Step
# Function Description : Insert data to target table
#****************************************************************************************
Func_Insert_NotExist_Step()
{
    v_error_message=''
    v_return_code=0

    v_target_schema="${TARGET_SCHEMA}"
    v_target_table="${TARGET_TABLE}"
    v_staging_schema="${DB_STAGE}"
    v_staging_table="${RTG_TABLE_NAME}"

    v_primary_key=`echo "${KEY1_COLUMN}" | sed s/','/' '/g`

    Func_Describe_Table "${v_target_schema}.${v_target_table}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_insert_script="${PATH_TEMP_DIR}/$$_InsertNonExist.sql"
        > ${v_insert_script}

        v_col_list=$(echo "${v_table_desc}" | grep ${v_target_table} | awk -F'|' '{print $3}')

        > ${INSERT_RESULT}
        echo "\o ${INSERT_RESULT}"                                >> ${v_insert_script}
        echo "insert into ${v_target_schema}.${v_target_table} (" >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "    ${v_col}" >> ${v_insert_script}
                v_first_col='N'
            else
                echo "   ,${v_col}" >> ${v_insert_script}
            fi
        done

        echo ") "                                                 >> ${v_insert_script}
        echo "select "                                            >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "    rtg.${v_col}" >> ${v_insert_script}
                v_first_col='N'
            elif [[ "${v_col}" == "execution_id" ]]
            then
                echo "   ,${EXECUTION_ID}::INT as execution_id" >> ${v_insert_script}
			elif [[ "${v_col}" == "process_name" ]]
            then
                echo "   ,'${SUMMARY_NAME}'    as process_name" >> ${v_insert_script}
            elif [[ "${v_col}" == "dw_last_update_time" ]]
            then
                echo "   ,now()::timestamp(0) as dw_last_update_time" >> ${v_insert_script}
			else
                echo "   ,rtg.${v_col}" >> ${v_insert_script}
            fi
        done

        echo "from ${v_staging_schema}.${v_staging_table} rtg"    >> ${v_insert_script}
        echo "left join ${v_target_schema}.${v_target_table} trg" >> ${v_insert_script}
        echo "on "                                                >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            v_pk_col='N'
            for v_pk in `echo ${v_primary_key}`
            do
                if [[ "${v_pk}" == "${v_col}" ]]
                then
                    v_pk_col='Y'
                    break
                fi
            done

            if [[ ${v_pk_col} == 'Y' ]]
            then
                if [[ "${v_first_col}" == "Y" ]]
                then
                    echo "    trg.${v_col} = rtg.${v_col}" >> ${v_insert_script}
                    v_first_col='N'
                else
                    echo "and trg.${v_col} = rtg.${v_col}" >> ${v_insert_script}
                fi
            fi
        done

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            v_pk_col='N'
            for v_pk in `echo ${v_primary_key}`
            do
                if [[ "${v_pk}" == "${v_col}" ]]
                then
                    v_pk_col='Y'
                    break
                fi
            done

            if [[ ${v_pk_col} == 'Y' ]]
            then
                if [[ "${v_first_col}" == "Y" ]]
                then
                    echo "where trg.${v_col} is null" >> ${v_insert_script}
                    v_first_col='N'
                else
                    echo "and   trg.${v_col} is null" >> ${v_insert_script}
                fi
            fi
        done
        echo "; "  >> ${v_insert_script}

       # Func_SQL_Handler ${v_insert_script}
        Func_SQL_Handler_With_Label ${v_insert_script}
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        ## Func_Delete_File ${v_insert_script}
        cat ${INSERT_RESULT} >> ${LOG_FILE}
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Update_Type2_Step
# Function Description : Update / Insert type 2
#                STEP  1. Clone table like target table.
#                      2. Insert correct data to temp step1. Record in part update.
#****************************************************************************************
Func_Update_Type2_Step()
{
    v_error_message=''
    v_return_code=0

    v_target_schema="${TARGET_SCHEMA}"
    v_target_table="${TARGET_TABLE}"
    v_staging_schema="${DB_STAGE}"
    v_staging_table="${RTG_TABLE_NAME}"

    v_primary_key=`echo "${KEY1_COLUMN}" | sed s/','/' '/g`

    Func_Describe_Table "${v_target_schema}.${v_target_table}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_update_script="${PATH_TEMP_DIR}/$$_InsertType2_Exists.sql"
        > ${v_update_script}

        v_col_list=$(echo "${v_table_desc}" | grep ${v_target_table} | awk -F'|' '{print $3}')

        echo "drop table if exists dtpvtt.${v_target_table};" >> ${v_update_script}
        echo "create table dtpvtt.${v_target_table} like ${v_target_schema}.${v_target_table} including projections;" >> ${v_update_script}

        > ${UPDATE_RESULT}
        echo "\o ${UPDATE_RESULT}"                            >> ${v_update_script}
        echo "insert into dtpvtt.${v_target_table} ("         >> ${v_update_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "    ${v_col}" >> ${v_update_script}
                v_first_col='N'
            else
                echo "   ,${v_col}" >> ${v_update_script}
            fi
        done

        echo ") "                                                 >> ${v_update_script}
        echo "select "                                            >> ${v_update_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "    rtg.${v_col}" >> ${v_update_script}
                v_first_col='N'
            elif [[ "${v_col}" == "execution_id" ]]
            then
                echo "   ,${EXECUTION_ID}::INT as execution_id" >> ${v_update_script}
			elif [[ "${v_col}" == "process_name" ]]
            then
                echo "   ,'${SUMMARY_NAME}'    as process_name" >> ${v_update_script}
            elif [[ "${v_col}" == "dw_last_update_time" ]]
            then
                echo "   ,now()::timestamp(0) as dw_last_update_time" >> ${v_update_script}
			else
                echo "   ,rtg.${v_col}" >> ${v_update_script}
            fi
        done

        echo "from ${v_staging_schema}.${v_staging_table}     as rtg" >> ${v_update_script}
        echo "inner join ${v_target_schema}.${v_target_table} as trg" >> ${v_update_script}
        echo "on "                                                    >> ${v_update_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            v_pk_col='N'
            for v_pk in `echo ${v_primary_key}`
            do
                if [[ "${v_pk}" == "${v_col}" ]]
                then
                    v_pk_col='Y'
                    break
                fi
            done

            if [[ ${v_pk_col} == 'Y' ]]
            then
                if [[ "${v_first_col}" == "Y" ]]
                then
                    echo "    trg.${v_col} = rtg.${v_col}" >> ${v_update_script}
                    v_first_col='N'
                else
                    echo "and trg.${v_col} = rtg.${v_col}" >> ${v_update_script}
                fi
            fi
        done
        echo "; " >> ${v_update_script}

       # Func_SQL_Handler ${v_update_script}
        Func_SQL_Handler_With_Label ${v_update_script}
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        Func_Delete_File ${v_update_script}
        cat ${UPDATE_RESULT} >> ${LOG_FILE}
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Insert_Type2_Step
# Function Description : Update / Insert type 2
#                STEP  1. Insert new data into to temp table.
#                      2. Swap schema between temp and target table & drop temp table.
#****************************************************************************************
Func_Insert_Type2_Step()
{
    v_error_message=''
    v_return_code=0

    v_target_schema="${TARGET_SCHEMA}"
    v_target_table="${TARGET_TABLE}"
    v_staging_schema="${DB_STAGE}"
    v_staging_table="${RTG_TABLE_NAME}"

    v_primary_key=`echo "${KEY1_COLUMN}" | sed s/','/' '/g`

    Func_Describe_Table "${v_target_schema}.${v_target_table}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_insert_script="${PATH_TEMP_DIR}/$$_InsertType2_NewRows.sql"
        > ${v_insert_script}

        v_col_list=$(echo "${v_table_desc}" | grep ${v_target_table} | awk -F'|' '{print $3}')

        > ${INSERT_RESULT}
        echo "\o ${INSERT_RESULT}"                    >> ${v_insert_script}
        echo "insert into dtpvtt.${v_target_table} (" >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "    ${v_col}" >> ${v_insert_script}
                v_first_col='N'
            else
                echo "   ,${v_col}" >> ${v_insert_script}
            fi
        done

        echo ") "                                                 >> ${v_insert_script}
        echo "select "                                            >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "    rtg.${v_col}" >> ${v_insert_script}
                v_first_col='N'
            elif [[ "${v_col}" == "execution_id" ]]
            then
                echo "   ,${EXECUTION_ID}::INT as execution_id" >> ${v_insert_script}
			elif [[ "${v_col}" == "process_name" ]]
            then
                echo "   ,'${SUMMARY_NAME}'    as process_name" >> ${v_insert_script}
            elif [[ "${v_col}" == "dw_last_update_time" ]]
            then
                echo "   ,now()::timestamp(0) as dw_last_update_time" >> ${v_insert_script}
			else
                echo "   ,rtg.${v_col}" >> ${v_insert_script}
            fi
        done

        echo "from ${v_staging_schema}.${v_staging_table} rtg"    >> ${v_insert_script}
        echo "left join ${v_target_schema}.${v_target_table} trg" >> ${v_insert_script}
        echo "on "                                                >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            v_pk_col='N'
            for v_pk in `echo ${v_primary_key}`
            do
                if [[ "${v_pk}" == "${v_col}" ]]
                then
                    v_pk_col='Y'
                    break
                fi
            done

            if [[ ${v_pk_col} == 'Y' ]]
            then
                if [[ "${v_first_col}" == "Y" ]]
                then
                    echo "    trg.${v_col} = rtg.${v_col}" >> ${v_insert_script}
                    v_first_col='N'
                else
                    echo "and trg.${v_col} = rtg.${v_col}" >> ${v_insert_script}
                fi
            fi
        done

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            v_pk_col='N'
            for v_pk in `echo ${v_primary_key}`
            do
                if [[ "${v_pk}" == "${v_col}" ]]
                then
                    v_pk_col='Y'
                    break
                fi
            done

            if [[ ${v_pk_col} == 'Y' ]]
            then
                if [[ "${v_first_col}" == "Y" ]]
                then
                    echo "where trg.${v_col} is null" >> ${v_insert_script}
                    v_first_col='N'
                else
                    echo "and   trg.${v_col} is null" >> ${v_insert_script}
                fi
            fi
        done
        echo "; "  >> ${v_insert_script}
        echo "alter table ${v_target_schema}.${v_target_table} set schema dtpvte cascade; "  >> ${v_insert_script}
        echo "alter table dtpvtt.${v_target_table} set schema ${v_target_schema} cascade; "  >> ${v_insert_script}
        echo "drop table dtpvte.${v_target_table} cascade; "                                 >> ${v_insert_script}

       # Func_SQL_Handler ${v_insert_script}
        Func_SQL_Handler_With_Label ${v_insert_script}
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        Func_Delete_File ${v_insert_script}
        cat ${INSERT_RESULT} >> ${LOG_FILE}
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Delete_Daily_Step
# Function Description : Drop partition by daily from target
#****************************************************************************************
Func_Delete_Daily_Step()
{
    v_error_message=''
    v_return_code=0

    v_period_col=`echo "${KEY1_COLUMN}" | sed s/' '/''/g |tr '[A-Z]' '[a-z]'`

    Func_Is_Table_Partition "${TARGET_SCHEMA}.${TARGET_TABLE}"
	v_flag_yes="${RESULT_VALUE}"
##
## Case table partition.
##
   if [[ ${v_flag_yes} -gt 0 ]]
   then
    Func_Describe_Table "${TARGET_SCHEMA}.${TARGET_TABLE}"

    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_delete_script="${PATH_TEMP_DIR}/$$_DeleteTarget.sql"
        > ${v_delete_script}

        v_data_type=`echo "${v_table_desc}" | grep "| ${v_period_col} " | awk -F'|' '{print $4}' | sed 's/ //g' `

        # check timestamp(0),timestamp(6)
        v_data_type_ts=$(echo ${v_data_type} | cut -c1-9)
        [[ "${v_data_type_ts}" == "timestamp" ]] && v_data_type="timestamp"

        > ${DELETE_RESULT}
        echo "\o ${DELETE_RESULT}"                           >> ${v_delete_script}
        echo "select count(1) from ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_delete_script}

        if [[ "${v_data_type}" == 'int' ]]
        then
            echo "where ${v_period_col} = ${DATE_ID}; " >> ${v_delete_script}
            echo "SELECT DROP_PARTITIONS ('${TARGET_SCHEMA}.${TARGET_TABLE}', ${DATE_ID}, ${DATE_ID});" >> ${v_delete_script}
			
        elif [[ "${v_data_type}" == 'timestamp' ]]
        then
            echo "where ${v_period_col} >= '${DATE_DATE} 00:00:00' " >> ${v_delete_script}
            echo "  and ${v_period_col} <= '${DATE_DATE} 23:59:59';" >> ${v_delete_script}
            echo "SELECT DROP_PARTITIONS ('${TARGET_SCHEMA}.${TARGET_TABLE}', '${DATE_DATE} 00:00:00', '${DATE_DATE} 23:59:59','true');" >> ${v_delete_script}
			
        elif [[ "${v_data_type}" == 'date' ]]
        then
            echo "where ${v_period_col} = '${DATE_DATE}';" >> ${v_delete_script}
            echo "SELECT DROP_PARTITIONS ('${TARGET_SCHEMA}.${TARGET_TABLE}', '${DATE_DATE}', '${DATE_DATE}');" >> ${v_delete_script}
			
        elif [[ ( "${v_data_type}" == 'varchar' ) || ( "${v_data_type}" == 'char' ) ]]
        then
            echo "where ${v_period_col} = '${DATE_ID}';" >> ${v_delete_script}
            echo "SELECT DROP_PARTITIONS ('${TARGET_SCHEMA}.${TARGET_TABLE}', '${DATE_ID}', '${DATE_ID}');" >> ${v_delete_script}
        else
            v_error_message="Func_Delete_Daily_Step() Period data type '${v_data_type}' not support, column ${v_period_col}."
            v_return_code=9
        fi

        if [[ ${v_return_code} -eq 0 ]]
        then
            Func_SQL_Handler ${v_delete_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

        # Func_Delete_File ${v_delete_script}
    else
        v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
    fi
##
## Case table No partition.
##
  else
    Func_Describe_Table "${TARGET_SCHEMA}.${TARGET_TABLE}"

    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_delete_script="${PATH_TEMP_DIR}/$$_DeleteTarget.sql"
        > ${v_delete_script}

        v_data_type=`echo "${v_table_desc}" | grep "| ${v_period_col} " | awk -F'|' '{print $4}' | sed 's/ //g' `

        # check timestamp(0),timestamp(6)
        v_data_type_ts=$(echo ${v_data_type} | cut -c1-9)
        [[ "${v_data_type_ts}" == "timestamp" ]] && v_data_type="timestamp"

        > ${DELETE_RESULT}
        echo "\o ${DELETE_RESULT}"                           >> ${v_delete_script}
        echo "delete from ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_delete_script}

        if [[ "${v_data_type}" == 'int' ]]
        then
            echo "where ${v_period_col} = ${DATE_ID}; " >> ${v_delete_script}
        elif [[ "${v_data_type}" == 'timestamp' ]]
        then
            echo "where ${v_period_col} >= '${DATE_DATE} 00:00:00' " >> ${v_delete_script}
            echo "  and ${v_period_col} <= '${DATE_DATE} 23:59:59';" >> ${v_delete_script}
        elif [[ "${v_data_type}" == 'date' ]]
        then
            echo "where ${v_period_col} = '${DATE_DATE}';" >> ${v_delete_script}
        elif [[ ( "${v_data_type}" == 'varchar' ) || ( "${v_data_type}" == 'char' ) ]]
        then
            echo "where ${v_period_col} = '${DATE_ID}';" >> ${v_delete_script}
        else
            v_error_message="Func_Delete_Daily_Step() Period data type '${v_data_type}' not support, column ${v_period_col}."
            v_return_code=9
        fi

        if [[ ${v_return_code} -eq 0 ]]
        then
           # Func_SQL_Handler ${v_delete_script}
            Func_SQL_Handler_With_Label ${v_delete_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

        Func_Delete_File ${v_delete_script}
    else
        v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
    fi
  fi

  ERROR_MESSAGE="${v_error_message}"
  RETURN_CODE="${v_return_code}"
  return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Delete_Daily_Step_old
# Function Description : Drop partition by daily from target
#****************************************************************************************
Func_Delete_Daily_Step_old()
{
    v_error_message=''
    v_return_code=0

    v_period_col=`echo "${KEY1_COLUMN}" | sed s/' '/''/g |tr '[A-Z]' '[a-z]'`

    Func_Describe_Table "${TARGET_SCHEMA}.${TARGET_TABLE}"

    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_delete_script="${PATH_TEMP_DIR}/$$_DeleteTarget.sql"
        > ${v_delete_script}

        v_data_type=`echo "${v_table_desc}" | grep "| ${v_period_col} " | awk -F'|' '{print $4}' | sed 's/ //g' `

        # check timestamp(0),timestamp(6)
        v_data_type_ts=$(echo ${v_data_type} | cut -c1-9)
        [[ "${v_data_type_ts}" == "timestamp" ]] && v_data_type="timestamp"

        > ${DELETE_RESULT}
        echo "\o ${DELETE_RESULT}"                           >> ${v_delete_script}
        echo "delete from ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_delete_script}

        if [[ "${v_data_type}" == 'int' ]]
        then
            echo "where ${v_period_col} = ${DATE_ID}; " >> ${v_delete_script}
        elif [[ "${v_data_type}" == 'timestamp' ]]
        then
            echo "where ${v_period_col} >= '${DATE_DATE} 00:00:00' " >> ${v_delete_script}
            echo "  and ${v_period_col} <= '${DATE_DATE} 23:59:59';" >> ${v_delete_script}
        elif [[ "${v_data_type}" == 'date' ]]
        then
            echo "where ${v_period_col} = '${DATE_DATE}';" >> ${v_delete_script}
        elif [[ ( "${v_data_type}" == 'varchar' ) || ( "${v_data_type}" == 'char' ) ]]
        then
            echo "where ${v_period_col} = '${DATE_ID}';" >> ${v_delete_script}
        else
            v_error_message="Func_Delete_Daily_Step() Period data type '${v_data_type}' not support, column ${v_period_col}."
            v_return_code=9
        fi

        if [[ ${v_return_code} -eq 0 ]]
        then
           # Func_SQL_Handler ${v_delete_script}
            Func_SQL_Handler_With_Label ${v_delete_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

        # Func_Delete_File ${v_delete_script}
    else
        v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}


#****************************************************************************************
# Function Name        : Func_Insert_Daily_Step
# Function Description : Delete daily data from target
#****************************************************************************************
Func_Insert_Daily_Step()
{
    v_error_message=''
    v_return_code=0

    v_period_col=`echo "${KEY1_COLUMN}" | sed s/' '/''/g`
    v_target_table=$(echo "${TARGET_TABLE}" |tr '[A-Z]' '[a-z]')

    Func_Describe_Table "${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_insert_script="${PATH_TEMP_DIR}/$$_InsertTarget.sql"
        > ${v_insert_script}

        v_data_type=`echo "${v_table_desc}" | grep "| ${v_period_col} " | awk -F'|' '{print $4}' | sed 's/ //g' `
        v_col_list=$(echo "${v_table_desc}" | grep ${v_target_table} | awk -F'|' '{print $3}')

        # check timestamp(0),timestamp(6)
        v_data_type_ts=$(echo ${v_data_type} | cut -c1-9)
        [[ "${v_data_type_ts}" == "timestamp" ]] && v_data_type="timestamp"

        > ${INSERT_RESULT}
        echo "\o ${INSERT_RESULT}"                           >> ${v_insert_script}
        echo "insert into ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_insert_script}
        echo "("                                             >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "    ${v_col}" >> ${v_insert_script}
                v_first_col='N'
            else
                echo "   ,${v_col}" >> ${v_insert_script}
            fi
        done
        echo ") "                                            >> ${v_insert_script}
        echo "select "                                       >> ${v_insert_script}
	 
        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "    ${v_col}" >> ${v_insert_script}
                v_first_col='N'
            elif [[ "${v_col}" == "execution_id" ]]
            then
                echo "   ,${EXECUTION_ID}::INT as execution_id" >> ${v_insert_script}
            elif [[ "${v_col}" == "process_name" ]]
            then
                echo "   ,'${SUMMARY_NAME}' as process_name"    >> ${v_insert_script}
            elif [[ "${v_col}" == "dw_last_update_time" ]]
            then
                echo "   ,now()::timestamp(0) as dw_last_update_time" >> ${v_insert_script}
            else
                echo "   ,${v_col}" >> ${v_insert_script}
            fi
        done
        
        echo "from ${DB_STAGE}.${RTG_TABLE_NAME}"    >> ${v_insert_script}

        if [[ "${v_data_type}" == 'int' ]]
        then
            echo "where ${v_period_col} = ${DATE_ID}; " >> ${v_insert_script}
        elif [[ "${v_data_type}" == 'timestamp' ]]
        then
            echo "where ${v_period_col} >= '${DATE_DATE} 00:00:00' " >> ${v_insert_script}
            echo "  and ${v_period_col} <= '${DATE_DATE} 23:59:59';" >> ${v_insert_script}
        elif [[ "${v_data_type}" == 'date' ]]
        then
            echo "where ${v_period_col} = '${DATE_DATE}';" >> ${v_insert_script}
        elif [[ ( "${v_data_type}" == 'varchar' ) || ( "${v_data_type}" == 'char' ) ]]
        then
            echo "where ${v_period_col} = '${DATE_ID}';" >> ${v_insert_script}
        else
            v_error_message="Func_Insert_Daily_Step() Period data type '${v_data_type}' not support, column ${v_period_col}."
            v_return_code=9
        fi

        if [[ ${v_return_code} -eq 0 ]]
        then
           # Func_SQL_Handler ${v_insert_script}
            Func_SQL_Handler_With_Label ${v_insert_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

        Func_Delete_File ${v_insert_script}
        cat ${INSERT_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}


#****************************************************************************************
# Function Name        : Func_Delete_Monthly_Step
# Function Description : Delete daily data from target
#****************************************************************************************
Func_Delete_Monthly_Step()
{
    v_error_message=''
    v_return_code=0

    v_period_col=`echo "${KEY1_COLUMN}" | sed s/' '/''/g`

    Func_Is_Table_Partition "${TARGET_SCHEMA}.${TARGET_TABLE}"
	v_flag_yes="${RESULT_VALUE}"
##
## Case table partition.
##
   if [[ ${v_flag_yes} -gt 0 ]]
   then
    Func_Describe_Table "${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_delete_script="${PATH_TEMP_DIR}/$$_DeleteTarget.sql"
        > ${v_delete_script}

        v_data_type=`echo "${v_table_desc}" | grep "| ${v_period_col} " | awk -F'|' '{print $4}' | sed 's/ //g' `

        # check timestamp(0),timestamp(6)
        v_data_type_ts=$(echo ${v_data_type} | cut -c1-9)
        [[ "${v_data_type_ts}" == "timestamp" ]] && v_data_type="timestamp"

        > ${DELETE_RESULT}
        echo "\o ${DELETE_RESULT}"                           >> ${v_delete_script}
        echo "select count(1) from ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_delete_script}

        if [[ "${v_data_type}" == 'int' ]]
        then
            echo "where ${v_period_col} = ${MONTH_ID}; " >> ${v_delete_script}
            echo "SELECT DROP_PARTITIONS ('${TARGET_SCHEMA}.${TARGET_TABLE}', ${MONTH_ID}, ${MONTH_ID});" >> ${v_delete_script}

        elif [[ "${v_data_type}" == 'timestamp' ]]
        then
            echo "where ${v_period_col} >= '${MONTH_FDATE} 00:00:00' " >> ${v_delete_script}
            echo "  and ${v_period_col} <= '${MONTH_LDATE} 23:59:59';" >> ${v_delete_script}
            echo "SELECT DROP_PARTITIONS ('${TARGET_SCHEMA}.${TARGET_TABLE}', '${MONTH_FDATE} 00:00:00', '${MONTH_LDATE} 23:59:59', 'true');" >> ${v_delete_script}

        elif [[ "${v_data_type}" == 'date' ]]
        then
            echo "where ${v_period_col} >= '${MONTH_FDATE}' " >> ${v_delete_script}
            echo "  and ${v_period_col} <= '${MONTH_LDATE}';" >> ${v_delete_script}
            echo "SELECT DROP_PARTITIONS ('${TARGET_SCHEMA}.${TARGET_TABLE}', '${MONTH_FDATE}', '${MONTH_LDATE}','true');" >> ${v_delete_script}

        elif [[ ( "${v_data_type}" == 'varchar' ) || ( "${v_data_type}" == 'char' ) ]]
        then
            echo "where ${v_period_col} = '${MONTH_ID}';" >> ${v_delete_script}
            echo "SELECT DROP_PARTITIONS ('${TARGET_SCHEMA}.${TARGET_TABLE}', '${MONTH_ID}', '${MONTH_ID}');" >> ${v_delete_script}

        else
            v_error_message="Func_Delete_Monthly_Step() Period data type '${v_data_type}' not support, column ${v_period_col}."
            v_return_code=9
        fi

        if [[ ${v_return_code} -eq 0 ]]
        then
            Func_SQL_Handler ${v_delete_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

        Func_Delete_File ${v_delete_script}
        cat ${DELETE_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
    fi
##
## Case table No partition.
##
  else
    Func_Describe_Table "${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_delete_script="${PATH_TEMP_DIR}/$$_DeleteTarget.sql"
        > ${v_delete_script}

        v_data_type=`echo "${v_table_desc}" | grep "| ${v_period_col} " | awk -F'|' '{print $4}' | sed 's/ //g' `

        # check timestamp(0),timestamp(6)
        v_data_type_ts=$(echo ${v_data_type} | cut -c1-9)
        [[ "${v_data_type_ts}" == "timestamp" ]] && v_data_type="timestamp"

        > ${DELETE_RESULT}
        echo "\o ${DELETE_RESULT}"                           >> ${v_delete_script}
        echo "delete from ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_delete_script}

        if [[ "${v_data_type}" == 'int' ]]
        then
            echo "where ${v_period_col} = ${MONTH_ID}; " >> ${v_delete_script}
        elif [[ "${v_data_type}" == 'timestamp' ]]
        then
            echo "where ${v_period_col} >= '${MONTH_FDATE} 00:00:00' " >> ${v_delete_script}
            echo "  and ${v_period_col} <= '${MONTH_LDATE} 23:59:59';" >> ${v_delete_script}
        elif [[ "${v_data_type}" == 'date' ]]
        then
            echo "where ${v_period_col} >= '${MONTH_FDATE}' " >> ${v_delete_script}
            echo "  and ${v_period_col} <= '${MONTH_LDATE}';" >> ${v_delete_script}
        elif [[ ( "${v_data_type}" == 'varchar' ) || ( "${v_data_type}" == 'char' ) ]]
        then
            echo "where ${v_period_col} = '${MONTH_ID}';" >> ${v_delete_script}
        else
            v_error_message="Func_Delete_Monthly_Step() Period data type '${v_data_type}' not support, column ${v_period_col}."
            v_return_code=9
        fi

        if [[ ${v_return_code} -eq 0 ]]
        then
           # Func_SQL_Handler ${v_delete_script}
            Func_SQL_Handler_With_Label ${v_delete_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

        Func_Delete_File ${v_delete_script}
        cat ${DELETE_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
    fi
  fi
  
  ERROR_MESSAGE="${v_error_message}"
  RETURN_CODE="${v_return_code}"
  return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Delete_Monthly_Step_old
# Function Description : Delete daily data from target
#****************************************************************************************
Func_Delete_Monthly_Step_old()
{
    v_error_message=''
    v_return_code=0

    v_period_col=`echo "${KEY1_COLUMN}" | sed s/' '/''/g`

    Func_Describe_Table "${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_delete_script="${PATH_TEMP_DIR}/$$_DeleteTarget.sql"
        > ${v_delete_script}

        v_data_type=`echo "${v_table_desc}" | grep "| ${v_period_col} " | awk -F'|' '{print $4}' | sed 's/ //g' `

        # check timestamp(0),timestamp(6)
        v_data_type_ts=$(echo ${v_data_type} | cut -c1-9)
        [[ "${v_data_type_ts}" == "timestamp" ]] && v_data_type="timestamp"

        > ${DELETE_RESULT}
        echo "\o ${DELETE_RESULT}"                           >> ${v_delete_script}
        echo "delete from ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_delete_script}

        if [[ "${v_data_type}" == 'int' ]]
        then
            echo "where ${v_period_col} = ${MONTH_ID}; " >> ${v_delete_script}
        elif [[ "${v_data_type}" == 'timestamp' ]]
        then
            echo "where ${v_period_col} >= '${MONTH_FDATE} 00:00:00' " >> ${v_delete_script}
            echo "  and ${v_period_col} <= '${MONTH_LDATE} 23:59:59';" >> ${v_delete_script}
        elif [[ "${v_data_type}" == 'date' ]]
        then
            echo "where ${v_period_col} >= '${MONTH_FDATE}' " >> ${v_delete_script}
            echo "  and ${v_period_col} <= '${MONTH_LDATE}';" >> ${v_delete_script}
        elif [[ ( "${v_data_type}" == 'varchar' ) || ( "${v_data_type}" == 'char' ) ]]
        then
            echo "where ${v_period_col} = '${MONTH_ID}';" >> ${v_delete_script}
        else
            v_error_message="Func_Delete_Monthly_Step() Period data type '${v_data_type}' not support, column ${v_period_col}."
            v_return_code=9
        fi

        if [[ ${v_return_code} -eq 0 ]]
        then
           # Func_SQL_Handler ${v_delete_script}
            Func_SQL_Handler_With_Label ${v_delete_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

        Func_Delete_File ${v_delete_script}
        cat ${DELETE_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Insert_Monthly_Step
# Function Description : Delete daily data from target
#****************************************************************************************
Func_Insert_Monthly_Step()
{
    v_error_message=''
    v_return_code=0

    v_period_col=`echo "${KEY1_COLUMN}" | sed s/' '/''/g`
    v_target_table=$(echo "${TARGET_TABLE}" |tr '[A-Z]' '[a-z]')

    Func_Describe_Table "${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_insert_script="${PATH_TEMP_DIR}/$$_InsertTarget.sql"
        > ${v_insert_script}

        v_data_type=`echo "${v_table_desc}" | grep "| ${v_period_col} " | awk -F'|' '{print $4}' | sed 's/ //g' `
        v_col_list=$(echo "${v_table_desc}" | grep ${v_target_table} | awk -F'|' '{print $3}')

        # check timestamp(0),timestamp(6)
        v_data_type_ts=$(echo ${v_data_type} | cut -c1-9)
        [[ "${v_data_type_ts}" == "timestamp" ]] && v_data_type="timestamp"

        > ${INSERT_RESULT}
        echo "\o ${INSERT_RESULT}"                           >> ${v_insert_script}
        echo "insert into ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_insert_script}
		echo "("                                             >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "    ${v_col}" >> ${v_insert_script}
                v_first_col='N'
            else
                echo "   ,${v_col}" >> ${v_insert_script}
            fi
        done
        echo ") "                                            >> ${v_insert_script}
        echo "select "                                       >> ${v_insert_script}
	 
        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "    ${v_col}" >> ${v_insert_script}
                v_first_col='N'
            elif [[ "${v_col}" == "execution_id" ]]
            then
                echo "   ,${EXECUTION_ID}::INT as execution_id" >> ${v_insert_script}
            elif [[ "${v_col}" == "process_name" ]]
            then
                echo "   ,'${SUMMARY_NAME}' as process_name"    >> ${v_insert_script}
            elif [[ "${v_col}" == "dw_last_update_time" ]]
            then
                echo "   ,now()::timestamp(0) as dw_last_update_time" >> ${v_insert_script}
            else
                echo "   ,${v_col}" >> ${v_insert_script}
            fi
        done
        
        echo "from ${DB_STAGE}.${RTG_TABLE_NAME}"    >> ${v_insert_script}

        if [[ "${v_data_type}" == 'int' ]]
        then
            echo "where ${v_period_col} = ${MONTH_ID}; " >> ${v_insert_script}
        elif [[ "${v_data_type}" == 'timestamp' ]]
        then
            echo "where ${v_period_col} >= '${MONTH_FDATE} 00:00:00' " >> ${v_insert_script}
            echo "  and ${v_period_col} <= '${MONTH_LDATE} 23:59:59';" >> ${v_insert_script}
        elif [[ "${v_data_type}" == 'date' ]]
        then
            echo "where ${v_period_col} >= '${MONTH_FDATE}' " >> ${v_insert_script}
            echo "  and ${v_period_col} <= '${MONTH_LDATE}';" >> ${v_insert_script}
        elif [[ ( "${v_data_type}" == 'varchar' ) || ( "${v_data_type}" == 'char' ) ]]
        then
            echo "where ${v_period_col} = '${MONTH_ID}';" >> ${v_insert_script}
        else
            v_error_message="Func_Insert_Monthly_Step() Period data type '${v_data_type}' not support, column ${v_period_col}."
            v_return_code=9
        fi

        if [[ ${v_return_code} -eq 0 ]]
        then
            #Func_SQL_Handler ${v_insert_script}
            Func_SQL_Handler_With_Label ${v_insert_script} 
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

        Func_Delete_File ${v_insert_script}
        cat ${INSERT_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Delete_Monthly_Int_Step
# Function Description : Delete daily data from target
#****************************************************************************************
Func_Delete_Monthly_Int_Step()
{
    v_error_message=''
    v_return_code=0

    v_period_col=`echo "${KEY1_COLUMN}" | sed s/' '/''/g`

    Func_Describe_Table "${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_delete_script="${PATH_TEMP_DIR}/$$_DeleteTarget.sql"
        > ${v_delete_script}

        v_data_type=`echo "${v_table_desc}" | grep " ${v_period_col} " | awk -F'|' '{print $4}' | awk -F'(' '{print $1}'`
        v_data_type=`echo ${v_data_type}` #-- trim space

        > ${DELETE_RESULT}
        echo "\o ${DELETE_RESULT}"                           >> ${v_delete_script}
        echo "delete from ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_delete_script}

        if [[ "${v_data_type}" == 'int' ]]
        then
            echo "where ${v_period_col} = (${MONTH_YEAR}-1900)*12+${MONTH_MONTH}; " >> ${v_delete_script}
        else
            v_error_message="Func_Delete_Monthly_Int_Step() Period data type '${v_data_type}' not support, column ${v_period_col}."
            v_return_code=9
        fi

        if [[ ${v_return_code} -eq 0 ]]
        then
           # Func_SQL_Handler ${v_delete_script}
            Func_SQL_Handler_With_Label ${v_delete_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

        Func_Delete_File ${v_delete_script}
        cat ${DELETE_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}


#****************************************************************************************
# Function Name        : Func_Insert_Monthly_Int_Step
# Function Description : Delete daily data from target
#****************************************************************************************
Func_Insert_Monthly_Int_Step()
{
    v_error_message=''
    v_return_code=0

    v_period_col=`echo "${KEY1_COLUMN}" | sed s/' '/''/g`

    Func_Describe_Table "${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_insert_script="${PATH_TEMP_DIR}/$$_InsertTarget.sql"
        > ${v_insert_script}

        v_data_type=`echo "${v_table_desc}" | grep " ${v_period_col} " | awk -F'|' '{print $4}' | awk -F'(' '{print $1}'`
        v_data_type=`echo ${v_data_type}` #-- trim space

        > ${INSERT_RESULT}
        echo "\o ${INSERT_RESULT}"                           >> ${v_insert_script}
        echo "insert into ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_insert_script}
        echo "select * from ${DB_STAGE}.${RTG_TABLE_NAME}  " >> ${v_insert_script}

        if [[ "${v_data_type}" == 'integer' ]]
        then
            echo "where ${v_period_col} = (${MONTH_YEAR}-1900)*12+${MONTH_MONTH}; " >> ${v_insert_script}
        else
            v_error_message="Func_Insert_Monthly_Int_Step() Period data type '${v_data_type}' not support, column ${v_period_col}."
            v_return_code=9
        fi

        if [[ ${v_return_code} -eq 0 ]]
        then
           # Func_SQL_Handler ${v_insert_script}
            Func_SQL_Handler_With_Label ${v_insert_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

        Func_Delete_File ${v_insert_script}
        cat ${INSERT_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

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
    v_update=0
    v_delete=0
    v_insert=0
    v_error=0

    if [[ "${LOAD_METHOD}" == 'INSERT_ONLY' ]]
    then
        v_input=`echo  ${TOTAL_INPUT}`
        v_insert=`echo ${TOTAL_INSERT}`

        echo "## [${v_timestamp}] -------------------------------------------------------"
        echo "## [${v_timestamp}] SUMMARY"
        echo "## [${v_timestamp}] Total Input    : ${v_input}"
        echo "## [${v_timestamp}] Total Insert   : ${v_insert}"

    elif [[ "${LOAD_METHOD}" == 'DELETE_INSERT' ]]
    then
        v_input=`echo  ${TOTAL_INPUT}`
        v_delete=`echo ${TOTAL_DELETE}`
        v_insert=`echo ${TOTAL_INSERT}`

        echo "## [${v_timestamp}] -------------------------------------------------------"
        echo "## [${v_timestamp}] SUMMARY"
        echo "## [${v_timestamp}] Total Input    : ${v_input}"
        echo "## [${v_timestamp}] Total Delete   : ${v_delete}"
        echo "## [${v_timestamp}] Total Insert   : ${v_insert}"

    elif [[ ( "${LOAD_METHOD}" == 'UPDATE_INSERT' ) || ( "${LOAD_METHOD}" == 'HISTORY_INSERT' ) || ( "${LOAD_METHOD}" == 'UPDATE_INSERT2' ) ]]
    then
        v_input=`echo  ${TOTAL_INPUT}`
        v_update=`echo ${TOTAL_UPDATE}`
        v_insert=`echo ${TOTAL_INSERT}`

        echo "## [${v_timestamp}] -------------------------------------------------------"
        echo "## [${v_timestamp}] SUMMARY"
        echo "## [${v_timestamp}] Total Input    : ${v_input}"
        echo "## [${v_timestamp}] Total Update   : ${v_update}"
        echo "## [${v_timestamp}] Total Insert   : ${v_insert}"

    elif [[ ( "${LOAD_METHOD}" == 'DAILY_SUMMARY' ) || ( "${LOAD_METHOD}" == 'MONTHLY_SUMMARY' ) || ( "${LOAD_METHOD}" == 'MONTHLY_INT' )  ]]
    then
        v_input=`echo  ${TOTAL_INPUT}`
        v_delete=`echo ${TOTAL_DELETE}`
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
# Function Name        : Func_Update_History_Step
# Function Description : Update end date of history record
#****************************************************************************************
Func_Update_History_Step()
{
    v_error_message=''
    v_return_code=0

    v_target_schema="${TARGET_SCHEMA}"
    v_target_table="${TARGET_TABLE}"
    v_staging_schema="${DB_STAGE}"
    v_staging_table="${RTG_TABLE_NAME}"

    v_observe_col=`echo "${KEY1_COLUMN}" | sed s/','/' '/g`
    v_status_col=`echo "${KEY2_COLUMN}" | sed s/','/' '/g`
    ## v_effdate_col="${KEY3_COLUMN}"
    ## v_enddate_col="${KEY4_COLUMN}"
    v_effdate_col="rcrd_strt_dt"
    v_enddate_col="rcrd_end_dt"

    Func_Describe_Table "${v_target_schema}.${v_target_table}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        > ${UPDATE_RESULT}

        v_update_script="${PATH_TEMP_DIR}/$$_UpdateHistory.sql"
        > ${v_update_script}

        v_column_script="${PATH_TEMP_DIR}/$$_column_list.txt"
        > ${v_column_script}

        v_col_list=`echo "${v_table_desc}" | grep ${v_target_table} | awk -F'|' '{print $3"|"$4}'`
        v_col_dist=`echo "${v_table_desc}" | grep 'Distributed by: (' | cut -f2 -d'(' | cut -f1 -d')'`
        
        echo "${v_table_desc}" | grep ${v_target_table} | awk -F'|' '{print $3"|"$4}' > ${v_column_script}

        {
            echo "CREATE LOCAL TEMP TABLE upd_${v_target_table}"
            echo "("
            v_first_col='Y'
            v_key_col='N'
            v_key_exist=0

            echo "${v_col_list}" | while read -r v_col
            do
                v_col_name=`echo ${v_col} | cut -f1 -d'|' | sed s/' '/''/g`
                v_col_type=`echo ${v_col} | cut -f2 -d'|'`

                v_key_col='N'
                v_key_exist=0
                for v_key in ${v_observe_col}
                do
                    if [[ ${v_key} == ${v_col_name} ]]
                    then
                        v_key_exist=1
                        break;
                    fi
                done


                if [[ ${v_key_exist} -gt 0 ]]
                then
                    v_key_col='Y'
                else
                    for v_key in ${v_status_col}
                    do
                        if [[ ${v_key} == ${v_col_name} ]]
                        then
                            v_key_exist=1
                            break;
                        fi
                    done

                    if [[ ${v_key_exist} -gt 0 ]]
                    then
                        v_key_col='Y'
                    else
                        for v_key in `echo "${v_col_dist}" | sed s/','/' '/g`
                        do
                            if [[ ${v_key} == ${v_col_name} ]]
                            then
                                v_key_exist=1
                                break;
                            fi
                        done

                        if [[ ( ${v_key_exist} -gt 0 ) || ( ${v_col_name} == ${v_effdate_col} ) ]]
                        then
                            v_key_col='Y'
                        fi
                    fi
                fi

                if [[ ( ${v_key_col} == 'Y' ) || ( ${v_col_name} == ${v_enddate_col} ) || ( ${v_col_name} == 'execution_id' ) ]]
                then
                    if [[ ${v_first_col} == 'Y' ]]
                    then
                        echo "  ${v_col_name} ${v_col_type}"
                        v_first_col='N'
                    else
                        echo " ,${v_col_name} ${v_col_type}"
                    fi
                fi
            done
            echo ") on commit preserve rows;"

            echo ""
            echo "INSERT INTO upd_${v_target_table}"
            echo "("
            v_first_col='Y'
            v_key_col='N'
            v_key_exist=0

            echo "${v_col_list}" | while read -r v_col
            do
                v_col_name=`echo ${v_col} | cut -f1 -d'|' | sed s/' '/''/g`
                v_col_type=`echo ${v_col} | cut -f2 -d'|'`

                v_key_col='N'
                v_key_exist=0
                for v_key in ${v_observe_col}
                do
                    if [[ ${v_key} == ${v_col_name} ]]
                    then
                        v_key_exist=1
                        break;
                    fi
                done


                if [[ ${v_key_exist} -gt 0 ]]
                then
                    v_key_col='Y'
                else
                    for v_key in ${v_status_col}
                    do
                        if [[ ${v_key} == ${v_col_name} ]]
                        then
                            v_key_exist=1
                            break;
                        fi
                    done

                    if [[ ${v_key_exist} -gt 0 ]]
                    then
                        v_key_col='Y'
                    else
                        for v_key in `echo "${v_col_dist}" | sed s/','/' '/g`
                        do
                            if [[ ${v_key} == ${v_col_name} ]]
                            then
                                v_key_exist=1
                                break;
                            fi
                        done

                        if [[ ( ${v_key_exist} -gt 0 ) || ( ${v_col_name} == ${v_effdate_col} ) ]]
                        then
                            v_key_col='Y'
                        fi
                    fi
                fi

                if [[ ( ${v_key_col} == 'Y' ) || ( ${v_col_name} == ${v_enddate_col} ) || ( ${v_col_name} == 'execution_id' ) ]]
                then
                    if [[ ${v_first_col} == 'Y' ]]
                    then
                        echo "  ${v_col_name}"
                        v_first_col='N'
                    else
                        echo " ,${v_col_name}"
                    fi
                fi
            done

            echo ")"
            echo "SELECT"
            v_first_col='Y'
            v_key_col='N'
            v_key_exist=0

            echo "${v_col_list}" | while read -r v_col
            do
                v_col_name=`echo ${v_col} | cut -f1 -d'|' | sed s/' '/''/g`
                v_col_type=`echo ${v_col} | cut -f2 -d'|'`

                v_key_col='N'
                v_key_exist=0
                for v_key in ${v_observe_col}
                do
                    if [[ ${v_key} == ${v_col_name} ]]
                    then
                        v_key_exist=1
                        break;
                    fi
                done


                if [[ ${v_key_exist} -gt 0 ]]
                then
                    v_key_col='Y'
                else
                    for v_key in ${v_status_col}
                    do
                        if [[ ${v_key} == ${v_col_name} ]]
                        then
                            v_key_exist=1
                            break;
                        fi
                    done

                    if [[ ${v_key_exist} -gt 0 ]]
                    then
                        v_key_col='Y'
                    else
                        for v_key in `echo "${v_col_dist}" | sed s/','/' '/g`
                        do
                            if [[ ${v_key} == ${v_col_name} ]]
                            then
                                v_key_exist=1
                                break;
                            fi
                        done;

                        if [[ ( ${v_key_exist} -gt 0 ) || ( ${v_col_name} == ${v_effdate_col} ) ]]
                        then
                            v_key_col='Y'
                        fi
                    fi
                fi

                if [[ ${v_key_col} == 'Y' ]]
                then
                    if [[ ${v_first_col} == 'Y' ]]
                    then
                        echo "  tg.${v_col_name}"
                        v_first_col='N'
                    else
                        echo " ,tg.${v_col_name}"
                    fi
                else
                    if [[ ${v_col_name} == ${v_enddate_col} ]]
                    then
                        if [[ ${v_first_col} == 'Y' ]]
                        then
                            echo "  rtg.${v_effdate_col} - (interval '1 second')"
                            v_first_col='N'
                        else
                            echo " ,rtg.${v_effdate_col} - (interval '1 second')"
                        fi
                    elif [[ ${v_col_name} == 'execution_id' ]]
                    then
                        if [[ ${v_first_col} == 'Y' ]]
                        then
                            echo "  ${EXECUTION_ID}"
                            v_first_col='N'
                        else
                            echo " ,${EXECUTION_ID}"
                        fi
                    fi
                fi
            done

            echo "FROM  ${v_staging_schema}.${v_staging_table} rtg"
            echo "     ,${v_target_schema}.${v_target_table} tg"
            echo "WHERE"

            v_first_col='Y'
            for v_col_name in ${v_observe_col}
            do
                if [[ ${v_first_col} == 'Y' ]]
                then
                    echo "    tg.${v_col_name} <=> rtg.${v_col_name}"
                    v_first_col='N'
                else
                    echo "and tg.${v_col_name} <=> rtg.${v_col_name}"
                fi
            done

            echo "and tg.${v_effdate_col} < rtg.${v_effdate_col}"
            echo "and tg.${v_enddate_col} = '9999-12-31 23:59:59'"

###############################################################
## 4-Jan-21 modified support null values.
###############################################################

            echo "and ("
            v_first_col='Y'
            for v_col_name in ${v_status_col}
            do
                v_col_type=`grep " ${v_col_name} " ${v_column_script} |awk -F'|' '{print $2}' |awk -F'(' '{print $1}' | sed s/' '//g `
                #echo "v_col_type:$v_col_type" >> /gfs_landing1/dtac/OLAP/engine/gun.txt

                if [[ ${v_first_col} == 'Y' ]]
                then
                    if [[ "${v_col_type}" == "timestamp" ]]
                    then
                        echo "    coalesce(tg.${v_col_name},'1900-01-01 00:00:00') <> coalesce(rtg.${v_col_name},'1900-01-01 00:00:00')"
                    elif [[ "${v_col_type}" == "date" ]]
                    then
                        echo "    coalesce(tg.${v_col_name},'1900-01-01') <> coalesce(rtg.${v_col_name},'1900-01-01')"
                    elif [[ "${v_col_type}" == "numeric" ]]
                    then
                        echo "    coalesce(tg.${v_col_name},-1) <> coalesce(rtg.${v_col_name},-1)"
                    elif [[ "${v_col_type}" == "int" ]]
                    then
                        echo "    coalesce(tg.${v_col_name},-1) <> coalesce(rtg.${v_col_name},-1)"
                    else
                        echo "    coalesce(tg.${v_col_name},'-') <> coalesce(rtg.${v_col_name},'-')"
                    fi
                    v_first_col='N'
                else
                    if [[ "${v_col_type}" == "timestamp" ]]
                    then
                        echo " or  coalesce(tg.${v_col_name},'1900-01-01 00:00:00') <> coalesce(rtg.${v_col_name},'1900-01-01 00:00:00')"
                    elif [[ "${v_col_type}" == "date" ]]
                    then
                        echo " or  coalesce(tg.${v_col_name},'1900-01-01') <> coalesce(rtg.${v_col_name},'1900-01-01')"
                    elif [[ "${v_col_type}" == "numeric" ]]
                    then
                        echo " or  coalesce(tg.${v_col_name},-1) <> coalesce(rtg.${v_col_name},-1)"
                    elif [[ "${v_col_type}" == "int" ]]
                    then
                        echo " or  coalesce(tg.${v_col_name},-1) <> coalesce(rtg.${v_col_name},-1)"
                    else
                        echo " or  coalesce(tg.${v_col_name},'-') <> coalesce(rtg.${v_col_name},'-')"
                    fi
                fi
            done
            echo "    );"
###############################################################
##
##            echo "and ("
##            v_first_col='Y'
##            for v_col_name in ${v_status_col}
##            do
##                if [[ ${v_first_col} == 'Y' ]]
##                then
##                    echo "    tg.${v_col_name} <> rtg.${v_col_name}"
##                    v_first_col='N'
##                else
##                    echo "or  tg.${v_col_name} <> rtg.${v_col_name}"
##                fi
##            done
##            echo "    );"
###############################################################

            echo ""
            echo "\o ${UPDATE_RESULT}"
            echo "UPDATE ${v_target_schema}.${v_target_table}"
            echo "set"
            echo "   ${v_enddate_col} = upd.${v_enddate_col}"
            echo "  ,execution_id = ${EXECUTION_ID}"
            echo "FROM upd_${v_target_table} upd"
            echo "WHERE"

            v_first_col='Y'
            v_key_col='N'
            v_key_exist=0

            echo "${v_col_list}" | while read -r v_col
            do
                v_col_name=`echo ${v_col} | cut -f1 -d'|' | sed s/' '/''/g`
                v_col_type=`echo ${v_col} | cut -f2 -d'|'`

                v_key_col='N'
                v_key_exist=0
                for v_key in ${v_observe_col}
                do
                    if [[ ${v_key} == ${v_col_name} ]]
                    then
                        v_key_exist=1
                        break;
                    fi
                done;


                if [[ ${v_key_exist} -gt 0 ]]
                then
                    v_key_col='Y'
                else
                    for v_key in ${v_status_col}
                    do
                        if [[ ${v_key} == ${v_col_name} ]]
                        then
                            v_key_exist=1
                            break;
                        fi
                    done;

                    if [[ ${v_key_exist} -gt 0 ]]
                    then
                        v_key_col='Y'
                    else
                        for v_key in `echo "${v_col_dist}" | sed s/','/' '/g`
                        do
                            if [[ ${v_key} == ${v_col_name} ]]
                            then
                                v_key_exist=1
                                break;
                            fi
                        done;

                        if [[ ( ${v_key_exist} -gt 0 ) || ( ${v_col_name} == ${v_effdate_col} ) ]]
                        then
                            v_key_col='Y'
                        fi
                    fi
                fi

                if [[ ${v_key_col} == 'Y' ]]
                then
                    if [[ ${v_first_col} == 'Y' ]]
                    then
                        echo "    ${v_target_schema}.${v_target_table}.${v_col_name} <=> upd.${v_col_name}"
                        v_first_col='N'
                    else
                        echo "and ${v_target_schema}.${v_target_table}.${v_col_name} <=> upd.${v_col_name}"
                    fi
                fi
            done;

            echo "and ${v_target_schema}.${v_target_table}.${v_enddate_col} = '9999-12-31 23:59:59';"
            echo ""
        } > ${v_update_script}

       # Func_SQL_Handler ${v_update_script}
        Func_SQL_Handler_With_Label ${v_update_script}
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        Func_Delete_File ${v_update_script}
        Func_Delete_File ${v_column_script}

        cat ${UPDATE_RESULT} >> ${LOG_FILE}
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Insert_History_Step
# Function Description : Insert data to history table
#****************************************************************************************
Func_Insert_History_Step()
{
    v_error_message=''
    v_return_code=0

    v_target_schema="${TARGET_SCHEMA}"
    v_target_table="${TARGET_TABLE}"
    v_staging_schema="${DB_STAGE}"
    v_staging_table="${RTG_TABLE_NAME}"

    v_temp_dist=`echo "${KEY1_COLUMN}"`
    v_observe_col=`echo "${KEY1_COLUMN}" | sed s/','/' '/g`
    v_status_col=`echo "${KEY2_COLUMN}" | sed s/','/' '/g`
    # v_effdate_col="${KEY3_COLUMN}"
    # v_enddate_col="${KEY4_COLUMN}"
    v_effdate_col="rcrd_strt_dt"
    v_enddate_col="rcrd_end_dt"

    Func_Describe_Table "${v_target_schema}.${v_target_table}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_insert_script="${PATH_TEMP_DIR}/$$_InsertHistory.sql"
        > ${v_insert_script}

        v_col_list=$(echo "${v_table_desc}" | grep ${v_target_table} | awk -F'|' '{print $3"|"$4}')
        v_col_dist=`echo "${v_table_desc}" | grep 'Distributed by: (' | cut -f2 -d'(' | cut -f1 -d')'`

        echo "CREATE LOCAL TEMP TABLE tmp_${v_target_table} (" >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo "${v_col_list}" | sed s/' '/'~'/g`
        do
            v_col=`echo "${v_col}" | sed s/'~'/' '/g`

            v_col_name=`echo ${v_col} | cut -f1 -d'|' | sed s/' '//g`
            v_col_type=`echo ${v_col} | cut -f2 -d'|'`
            v_obs_col='N'
            for v_obs in `echo ${v_observe_col}`
            do
                if [[ "${v_obs}" == "${v_col_name}" ]]
                then
                    v_obs_col='Y'
                    break
                fi
            done

            if [[ ${v_obs_col} == 'Y' ]]
            then
                if [[ "${v_first_col}" == "Y" ]]
                then
                    echo "  ${v_col_name} ${v_col_type}" >> ${v_insert_script}
                    v_first_col='N'
                else
                    echo " ,${v_col_name} ${v_col_type}" >> ${v_insert_script}
                fi
            fi
        done

        echo " ,${v_enddate_col} timestamp(0)"    >> ${v_insert_script}
        echo ") on commit preserve rows"          >> ${v_insert_script}
        echo "; "                                 >> ${v_insert_script}

        v_col_list=$(echo "${v_table_desc}" | grep ${v_target_table} | awk -F'|' '{print $3}')

        echo "insert into tmp_${v_target_table} " >> ${v_insert_script}
        echo "select " >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            v_obs_col='N'
            for v_obs in `echo ${v_observe_col}`
            do
                if [[ "${v_obs}" == "${v_col}" ]]
                then
                    v_obs_col='Y'
                    break
                fi
            done

            if [[ ${v_obs_col} == 'Y' ]]
            then
                if [[ "${v_first_col}" == "Y" ]]
                then
                    echo "  trg.${v_col}" >> ${v_insert_script}
                    v_first_col='N'
                else
                    echo " ,trg.${v_col}" >> ${v_insert_script}
                fi
            fi
        done

        echo " ,max(trg.${v_enddate_col}) "                           >> ${v_insert_script}
        echo "from ${v_target_schema}.${v_target_table} trg "         >> ${v_insert_script}
        echo "    ,${v_staging_schema}.${v_staging_table} rtg " >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            v_obs_col='N'
            for v_obs in `echo ${v_observe_col}`
            do
                if [[ "${v_obs}" == "${v_col}" ]]
                then
                    v_obs_col='Y'
                    break
                fi
            done

            if [[ "${v_obs_col}" == 'Y' ]]
            then
                if [[ "${v_first_col}" == "Y" ]]
                then
                    echo "WHERE trg.${v_col}=rtg.${v_col}" >> ${v_insert_script}
                    v_first_col='N'
                else
                    echo "and   trg.${v_col}=rtg.${v_col}" >> ${v_insert_script}
                fi
            fi
        done

        echo "and trg.${v_enddate_col} is not null"        >> ${v_insert_script}
        echo "group by "                                   >> ${v_insert_script}
        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            v_obs_col='N'
            for v_obs in `echo ${v_observe_col}`
            do
                if [[ "${v_obs}" == "${v_col}" ]]
                then
                    v_obs_col='Y'
                    break
                fi
            done

            if [[ ${v_obs_col} == 'Y' ]]
            then
                if [[ "${v_first_col}" == "Y" ]]
                then
                    echo "  trg.${v_col}" >> ${v_insert_script}
                    v_first_col='N'
                else
                    echo " ,trg.${v_col}" >> ${v_insert_script}
                fi
            fi
        done

        echo ";" >> ${v_insert_script}

        > ${INSERT_RESULT}
        echo "\o ${INSERT_RESULT}"                                >> ${v_insert_script}
        echo "insert into ${v_target_schema}.${v_target_table} (" >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "  ${v_col}" >> ${v_insert_script}
                v_first_col='N'
            else
                echo " ,${v_col}" >> ${v_insert_script}
            fi
        done

        echo ") "       >> ${v_insert_script}
        echo "select "  >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "  rtg.${v_col}" >> ${v_insert_script}
                v_first_col='N'
            elif [[ "${v_col}" == "execution_id" ]]
            then
                echo " ,${EXECUTION_ID}::INT as execution_id" >> ${v_insert_script}
            elif [[ "${v_col}" == "process_name" ]]
            then
                echo " ,'${SUMMARY_NAME}'::varchar(200) as process_name"    >> ${v_insert_script}
            elif [[ "${v_col}" == "rcrd_end_dt" ]]
            then
                echo " ,'9999-12-31 23:59:59'::timestamp(0) as rcrd_end_dt" >> ${v_insert_script}
            else
                echo " ,rtg.${v_col}" >> ${v_insert_script}
            fi
        done

        echo "from ${v_staging_schema}.${v_staging_table} rtg"    >> ${v_insert_script}
        echo "left join tmp_${v_target_table} tmp"                >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            v_obs_col='N'
            for v_obs in `echo ${v_observe_col}`
            do
                if [[ "${v_obs}" == "${v_col}" ]]
                then
                    v_obs_col='Y'
                    break
                fi
            done

            if [[ "${v_obs_col}" == 'Y' ]]
            then
                if [[ "${v_first_col}" == "Y" ]]
                then
                    echo "on  rtg.${v_col}=tmp.${v_col}" >> ${v_insert_script}
                    v_first_col='N'
                else
                    echo "and rtg.${v_col}=tmp.${v_col}" >> ${v_insert_script}
                fi
            fi
        done

        echo "where " >> ${v_insert_script}
        echo " (    " >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            v_obs_col='N'
            for v_obs in `echo ${v_observe_col}`
            do
                if [[ "${v_obs}" == "${v_col}" ]]
                then
                    v_obs_col='Y'
                    break
                fi
            done

            if [[ "${v_obs_col}" == 'Y' ]]
            then
                if [[ "${v_first_col}" == "Y" ]]
                then
                    echo "      tmp.${v_col} is null" >> ${v_insert_script}
                    v_first_col='N'
                else
                    echo "  and tmp.${v_col} is null" >> ${v_insert_script}
                fi
            fi
        done

        echo " )    " >> ${v_insert_script}
        echo "or  rtg.${v_effdate_col} > tmp.${v_enddate_col}; " >> ${v_insert_script}

       # Func_SQL_Handler ${v_insert_script}
        Func_SQL_Handler_With_Label ${v_insert_script}
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        # Func_Delete_File ${v_insert_script}
        cat ${INSERT_RESULT} >> ${LOG_FILE}
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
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
                0) Func_Insert_Target_Step ;;
            esac
        elif [[ "${LOAD_METHOD}" == 'DELETE_INSERT' ]]
        then
            case ${v_exec_step} in
                0) Func_Delete_Target_Step ;;
                1) Func_Insert_Target_Step ;;
            esac
        elif [[ "${LOAD_METHOD}" == 'TRUNCATE_INSERT' ]]
        then
            case ${v_exec_step} in
                0) Func_Truncate_Target_Step ;;
                1) Func_Insert_Target_Step ;;
            esac
        elif [[ "${LOAD_METHOD}" == 'UPDATE_INSERT' ]]
        then
            case ${v_exec_step} in
                0) Func_Update_Exist_Step    ;;
                1) Func_Insert_NotExist_Step ;;
            esac
        elif [[ "${LOAD_METHOD}" == 'UPDATE_INSERT2' ]]
        then
            case ${v_exec_step} in
                0) Func_Update_Type2_Step ;;
                1) Func_Insert_Type2_Step ;;
            esac
        elif [[ "${LOAD_METHOD}" == 'DAILY_SUMMARY' ]]
        then
            case ${v_exec_step} in
                0) Func_Delete_Daily_Step ;;
                1) Func_Insert_Daily_Step ;;
            esac
        elif [[ "${LOAD_METHOD}" == 'MONTHLY_SUMMARY' ]]
        then
            case ${v_exec_step} in
                0) Func_Delete_Monthly_Step  ;;
                1) Func_Insert_Monthly_Step  ;;
            esac
        elif [[ "${LOAD_METHOD}" == "HISTORY_INSERT" ]]
        then
            case ${v_exec_step} in
                0) Func_Update_History_Step ;;
                1) Func_Insert_History_Step ;;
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
#    MC_ERROR_MESSAGE="${ERROR_MESSAGE}"
#    MC_RETURN_CODE="${RETURN_CODE}"

    if [[ ${RETURN_CODE} -ne 9 ]]
    then
        Func_Get_Table_Record "${DB_STAGE}.${RTG_TABLE_NAME}"
        TOTAL_INPUT="${RESULT_VALUE}"

        Func_Get_Effective_Record ${INSERT_RESULT}
        TOTAL_INSERT="${RESULT_VALUE}"

        Func_Get_Effective_Record ${UPDATE_RESULT}
        TOTAL_UPDATE="${RESULT_VALUE}"

        Func_Get_Effective_Record ${DELETE_RESULT}
        TOTAL_DELETE="${RESULT_VALUE}"

        ERROR_MESSAGE="${MC_ERROR_MESSAGE}"
        RETURN_CODE="${MC_RETURN_CODE}"

        Func_Truncate_ReadyToTarget_temp_Table
        if [[ ${RETURN_CODE} -ne 0 ]]
        then
           Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
        else
           Func_PrintLog_End_Step "C"
        fi 
        
        if [[ "${HOUR_KEY}" != "" ]]
        then
            sPROCESS_NAME="${SUMMARY_NAME}_${HOUR_KEY}"
        else
            sPROCESS_NAME="${SUMMARY_NAME}"
        fi

        Func_Insert_Process_Load_Summary_Info "${sPROCESS_NAME}" "${TARGET_SCHEMA}" "${TARGET_TABLE}" "${TOTAL_INPUT}" "${TOTAL_INSERT}" "${TOTAL_UPDATE}" "${TOTAL_DELETE}" "${FRMWRK_DATE_DATE}"
        if [[ ${RETURN_CODE} -ne 0 ]]
        then
           Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
        else
           Func_PrintLog_End_Step "C"
        fi

        Func_Delete_File ${INSERT_RESULT}
        Func_Delete_File ${UPDATE_RESULT}
        Func_Delete_File ${DELETE_RESULT}
        Func_Delete_File ${TRUNCATE_READY_TEMP_RESULT}
    fi
    
    MC_ERROR_MESSAGE="${ERROR_MESSAGE}"
    MC_RETURN_CODE="${RETURN_CODE}"

fi

case ${RETURN_CODE} in
    0) JOB_STATUS='C' ;;
    5) JOB_STATUS='W' ;;
    9) JOB_STATUS='F' ;;
esac

if [[ ${RETURN_CODE} == 0 ]]
then
   Func_Loading_Summary
fi

Func_Update_End_Job "${EXECUTION_ID}" "${JOB_NAME}" "${MODULE_NAME}" "N/A" "${JOB_STATUS}"

ERROR_MESSAGE="${MC_ERROR_MESSAGE}"
RETURN_CODE="${MC_RETURN_CODE}"

return ${RETURN_CODE}

