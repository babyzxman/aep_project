#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_VCDM_Loading_Vertica_Mc.ksh
# Description    : Loading module control
# Parameter      : 1. AREA_CODE
#                  2. SUMMARY_NAME
#                  3. PERIOD_ID
# Create Date    : 18-JUL-2024                                                           #
# Author         : Apipa                                                     #
# Usage          : N/A
##########################################################################################


#***************************************************************************************
#  Input argument
#***************************************************************************************
AREA_CODE="${1}"
SUMMARY_NAME="${2}"
PERIOD_ID="${3}"
BUSINESS_DATE=$(echo "${PERIOD_ID}" |awk '{print substr($1,1,4)"-"substr($1,5,2)"-"substr($1,7,2)}')
SUBFFIX_AREA= `echo "${AREA_CODE}" | grep "VCDM"`
V_ENV=""
#SOURCE_SCHEMA= `echo "${SOURCE_TABLE}" | grep "EDWTMP"`
DB_STAGE=${VCDM_DBTMP}

if [[ "${AREA_CODE}" == "VC2VCDM" ]]
then
	v_source_table=`echo "${SOURCE_TABLE}"`
    v_target_table=`echo "${TARGET_SCHEMA}.${TARGET_TABLE}"`
	
    if [[ "${LOAD_METHOD}" == "TRUNCATE_INSERT" ]] 
	  then     
	     LOAD_METHOD="TRUNCATE_EXPORT"
		 
	elif [[ "${LOAD_METHOD}" == "UPDATE_INSERT" ]] 
	  then 
	     LOAD_METHOD="TRUNCATE_EXPORT_UPDATE_INSERT" 

	fi
elif [[ "${AREA_CODE}" == "ORA2VCDM" ]]
then
    if [[ "${LOAD_METHOD}" == "DAILY_SUMMARY" ]] 
	  then     
	     LOAD_METHOD="DAILY_SUMMARY2"
		 
	elif [[ "${LOAD_METHOD}" == "MONTHLY_SUMMARY" ]] 
	  then 
	     LOAD_METHOD="MONTHLY_SUMMARY2" 

	fi
fi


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

elif [[ "${LOAD_METHOD}" == 'UPDATE_INSERT' ]]
then
    MODULE_STEP[0]="Update_Table_${SUMMARY_NAME}"
    MODULE_STEP[1]="Insert_Table_${SUMMARY_NAME}"

elif [[ "${LOAD_METHOD}" == 'DELETE_INSERT' ]]
then
    MODULE_STEP[0]="Delete_Table_${SUMMARY_NAME}"
    MODULE_STEP[1]="Insert_Table_${SUMMARY_NAME}"
    
elif [[ "${LOAD_METHOD}" == 'TRUNCATE_INSERT' ]]
then
    MODULE_STEP[0]="Truncate_Table_${SUMMARY_NAME}"
    MODULE_STEP[1]="Insert_Table_${SUMMARY_NAME}"

elif [[ "${LOAD_METHOD}" == 'DAILY_SUMMARY' ]]
then
    MODULE_STEP[0]="Truncate_Table_${SUMMARY_NAME}_DateID[${PERIOD_ID}]"
    MODULE_STEP[1]="Insert_Table_${SUMMARY_NAME}_DateID[${PERIOD_ID}]"

elif [[ "${LOAD_METHOD}" == 'MONTHLY_SUMMARY' ]]
then
    MODULE_STEP[0]="Truncate_Table_${SUMMARY_NAME}_MonthID[${PERIOD_ID}]"
    MODULE_STEP[1]="Insert_Table_${SUMMARY_NAME}_MonthID[${PERIOD_ID}]"
	
elif [[ "${LOAD_METHOD}" == 'TRUNCATE_EXPORT_UPDATE_INSERT' ]]
then
    MODULE_STEP[0]="Truncate_${SUMMARY_NAME}"
    MODULE_STEP[1]="Export_${SUMMARY_NAME}"
    MODULE_STEP[2]="Update_${SUMMARY_NAME}"
	MODULE_STEP[3]="Insert_${SUMMARY_NAME}"

elif [[ "${LOAD_METHOD}" == 'DELTA_UPDATE_INSERT' ]]
then
    MODULE_STEP[0]="Delete_${SUMMARY_NAME}"
    MODULE_STEP[1]="Delta_${SUMMARY_NAME}"
    MODULE_STEP[2]="Update_${SUMMARY_NAME}"
	MODULE_STEP[3]="Insert_${SUMMARY_NAME}"
	
elif [[ "${LOAD_METHOD}" == 'TRUNCATE_EXPORT' ]]
then
    MODULE_STEP[0]="Truncate_Table_${SUMMARY_NAME}"
    MODULE_STEP[1]="Insert_Table_${SUMMARY_NAME}"

elif [[ "${LOAD_METHOD}" == 'DAILY_SUMMARY2' ]]
then
    MODULE_STEP[0]="Delete_Table_${SUMMARY_NAME}_DateID[${PERIOD_ID}]"
    MODULE_STEP[1]="Insert_Table_${SUMMARY_NAME}_DateID[${PERIOD_ID}]"
elif [[ "${LOAD_METHOD}" == 'MONTHLY_SUMMARY2' ]]
then
    MODULE_STEP[0]="Delete_Table_${SUMMARY_NAME}_MonthID[${PERIOD_ID}]"
    MODULE_STEP[1]="Insert_Table_${SUMMARY_NAME}_MonthID[${PERIOD_ID}]"
fi

NUM_OF_STEP="${#MODULE_STEP[*]}"
START_STEP_INDEX=0

PATH_TEMP_DIR="${PATH_TEMP}/Loading_Mc"
INSERT_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${SUMMARY_NAME}_Loading_InsertResult.log"
UPDATE_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${SUMMARY_NAME}_Loading_UpdateResult.log"
DELETE_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${SUMMARY_NAME}_Loading_DeleteResult.log"
TRUNCATE_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${SUMMARY_NAME}_Loading_TruncateResult.log"
#TRUNCATE_READY_TEMP_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${SUMMARY_NAME}_Loading_Truncate_ReadyToTargetResult.log"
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
# Function Name        : Func_Insert_Target_Step
# Function Description : Insert data to target table
#****************************************************************************************
Func_Insert_Target_Step()
{   echo "Starting....Func_Insert_Target_Step"
    v_error_message=''
    v_return_code=0
    #v_target_table=$(echo "${TARGET_TABLE}" |tr '[A-Z]' '[a-z]')

    #v_source_table="${1}"
    #v_target_table="${2}"
	
    Func_Is_Table_Exist_VCDM "${v_target_table}"
    v_table_exist="${RESULT_VALUE}"
	
	Func_Describe_TableVCDM "${TARGET_SCHEMA}.${TARGET_TABLE}"
	v_table_desc="${RESULT_VALUE}"

	
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_insert_script="${PATH_TEMP_DIR}/$$_VCDMInsertTarget.sql"
        > ${v_insert_script}
		
		> ${INSERT_RESULT}
        if  [[ "${AREA_CODE}" == 'ORA2VCDM' ]]
		then
			echo "ALTER SESSION SET S3BucketCredentials='" >> ${v_insert_script}
			echo "[" >> ${v_insert_script}
			echo '    {"bucket": "datamart-landing1","accessKey":"'${S3ACCESSKEY}'","secretAccessKey": "'${S3SECRETKEY}'"}' >> ${v_insert_script}
			echo "]';" >> ${v_insert_script}
		fi  
		  
        echo "BEGIN;" >> ${v_insert_script}

        # get list-columns
        v_get_col_list=$(echo "${v_table_desc}" | awk -F'|' '{print $3}') 
		v_col_list=$(echo "${v_get_col_list}" | tail -n +3)
		

        echo "\o ${INSERT_RESULT}"                           >> ${v_insert_script}
        echo "INSERT INTO ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_insert_script}
        echo "("                                             >> ${v_insert_script}

       v_first_col='Y'
       for v_col in `echo ${v_col_list}`
       do
           if [[ "${v_first_col}" == "Y" ]]
           then
               echo "    ${v_col}"  >> ${v_insert_script}
               v_first_col='N'
           else
               echo "   ,${v_col}" >> ${v_insert_script}
           fi
       done
	 
       echo ") "                                                 >> ${v_insert_script}
       echo "SELECT "                                            >> ${v_insert_script}
	 
       v_first_col='Y'
       for v_col in `echo ${v_col_list}`
       do
           if [[ "${v_first_col}" == "Y" ]]
           then
               echo "    rtg.${v_col}" >> ${v_insert_script}
               v_first_col='N'
           elif [[ "${v_col}" == "vc_par_key" ]]
           then
               echo "   ,DATE'${BUSINESS_DATE}'" >> ${v_insert_script}
           elif [[ "${v_col}" == "vc_syn_date" ]]
           then
               echo "   ,CURRENT_TIMESTAMP " >> ${v_insert_script}
           else
               echo "   ,rtg.${v_col}" >> ${v_insert_script}
           fi
       done
	   
       echo "FROM ${DB_STAGE}.${TARGET_TABLE} rtg;"    >> ${v_insert_script}
	   echo 'END;'>> ${v_insert_script}
	   

       Func_SQL_Handler_VCDM ${v_insert_script}

        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

       Func_Delete_File ${v_insert_script}
        cat ${INSERT_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Load table not exist, ${DB_STAGE}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}
#****************************************************************************************
# Function Name        : Func_Update_Target_Step
# Function Description : Update data to target table
#****************************************************************************************
Func_Update_Exist_Step()
{
    echo "Starting....Func_Update_Target_Step"
    v_error_message=''
    v_return_code=0
	v_primary_key=`echo "${KEY1_COLUMN}" | sed s/','/' '/g`

    v_target_schema="${TARGET_SCHEMA}"
    v_target_table="${TARGET_TABLE}"
    v_staging_schema="${DB_STAGE}"
    v_staging_table="${RTG_TABLE_NAME}"

    Func_Describe_TableVCDM "${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_update_script="${PATH_TEMP_DIR}/$$_VCDMUpdateExist.sql"   

		if  [[ "${AREA_CODE}" == 'ORA2VCDM' ]]
		then
			echo "ALTER SESSION SET S3BucketCredentials='" >> ${v_update_script}
			echo "[" >> ${v_update_script}
			echo '    {"bucket": "datamart-landing1","accessKey":"'${S3ACCESSKEY}'","secretAccessKey": "'${S3SECRETKEY}'"}' >> ${v_update_script}
			echo "]';" >> ${v_update_script}
			
		fi
		
        echo "BEGIN;" >> ${v_update_script}
        # get list-columns
        v_get_col_list=$(echo "${v_table_desc}" | awk -F'|' '{print $3}') 
		v_col_list=$(echo "${v_get_col_list}" | tail -n +3) 
		
        echo "UPDATE ${v_target_schema}.${v_target_table}"  >> ${v_update_script}
        echo "SET "                                         >> ${v_update_script}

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
                elif [[ "${v_col}" == "vc_syn_date" ]]
                then
                    echo ",${v_col} = CURRENT_TIMESTAMP" >> ${v_update_script}
                else
                    echo ",${v_col} = rtg.${v_col}" >> ${v_update_script}
                fi
            fi
        done

        echo "FROM ${v_staging_schema}.${TARGET_TABLE} rtg" >> ${v_update_script}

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
                    echo "WHERE ${v_target_schema}.${v_target_table}.${v_col} = rtg.${v_col}" >> ${v_update_script}
                    v_first_col='N'
                else
                    echo "AND   ${v_target_schema}.${v_target_table}.${v_col} = rtg.${v_col}" >> ${v_update_script}
                fi
            fi
        done

        echo "; " >> ${v_update_script}
		echo 'END;'>> ${v_update_script}
		
       Func_SQL_Handler_VCDM ${v_update_script}
	   
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

         Func_Delete_File ${v_update_script}
        #cat ${UPDATE_RESULT} >> ${LOG_FILE}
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
    echo "Starting....Func_Insert_NotExist_Step"
    v_error_message=''
    v_return_code=0

    v_target_schema="${TARGET_SCHEMA}"
    v_target_table="${TARGET_TABLE}"
    v_staging_schema="${DB_STAGE}"
    v_staging_table="${RTG_TABLE_NAME}"

    v_primary_key=`echo "${KEY1_COLUMN}" | sed s/','/' '/g`

    Func_Describe_TableVCDM "${v_target_schema}.${v_target_table}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"



    if [[ ${v_return_code} -eq 0 ]]
    then
		v_insert_script="${PATH_TEMP_DIR}/$$_VCDMInsertNotExist.sql"

        if  [[ "${AREA_CODE}" == 'ORA2VCDM' ]]
        then		
			echo "ALTER SESSION SET S3BucketCredentials='" >> ${v_insert_script}
			echo "[" >> ${v_insert_script}
			echo '    {"bucket": "datamart-landing1","accessKey":"'${S3ACCESSKEY}'","secretAccessKey": "'${S3SECRETKEY}'"}' >> ${v_insert_script}
			echo "]';" >> ${v_insert_script}
		fi
		
        echo "BEGIN;" >> ${v_insert_script}

        # get list-columns
        v_get_col_list=$(echo "${v_table_desc}" | awk -F'|' '{print $3}') 
		v_col_list=$(echo "${v_get_col_list}" | tail -n +3)

        echo "INSERT INTO ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_insert_script}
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
        echo "SELECT "                                            >> ${v_insert_script}

        v_first_col='Y'
        for v_col in `echo ${v_col_list}`
        do
            if [[ "${v_first_col}" == "Y" ]]
           then
               echo "    rtg.${v_col}" >> ${v_insert_script}
               v_first_col='N'
           elif [[ "${v_col}" == "vc_par_key" ]]
           then
               echo "   ,DATE'${BUSINESS_DATE}'" >> ${v_insert_script}
           elif [[ "${v_col}" == "vc_syn_date" ]]
           then
               echo "   ,CURRENT_TIMESTAMP " >> ${v_insert_script}
           else
               echo "   ,rtg.${v_col}" >> ${v_insert_script}
           fi
        done

        echo "FROM ${v_staging_schema}.${v_target_table} rtg"    		>> ${v_insert_script}
        echo "LEFT JOIN ${v_target_schema}.${v_target_table} trg" 		>> ${v_insert_script}
        echo "ON "                                                		>> ${v_insert_script}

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
                    echo "WHERE trg.${v_col} is null" >> ${v_insert_script}
                    v_first_col='N'
                else
                    echo "AND   trg.${v_col} is null" >> ${v_insert_script}
                fi
            fi
        done
        echo "; "  >> ${v_insert_script}
        echo "END; "  >> ${v_insert_script}

       Func_SQL_Handler_VCDM ${v_insert_script}
	   
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

         Func_Delete_File ${v_insert_script}
        #cat ${INSERT_RESULT} >> ${LOG_FILE}
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}
#****************************************************************************************
# Function Name        : Func_Delete_Target_Step
# Function Description : Insert data to target table
#****************************************************************************************
Func_Delete_Target_Step()
{   echo "Starting....Func_Delete_Target_Step"
    v_error_message=''
    v_return_code=0
	v_primary_key=''

    v_source_table="${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_target_table="${TARGET_SCHEMA}.${TARGET_TABLE}"

	Func_Describe_TableVCDM "${v_target_table}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"
	
	
	tmp_primary_key=`echo "${KEY1_COLUMN}" | sed s/','/' '/g`
	v_primary_key="${tmp_primary_key}"
	
	if  [[ "${AREA_CODE}" == 'VC2VCDM' ]]
   then
      v_primary_key=''
	  
   fi
	echo "v_primary_key=${v_primary_key}"
	

    if [[ ${v_return_code} -eq 0 ]]
    then
       v_delete_script="${PATH_TEMP_DIR}/$$_VCDMDeleteTarget.sql"
        #> ${v_delete_script}
		

        #echo "\o ${DELETE_RESULT}"                            >> ${v_delete_script}
		
		if [[ "${v_primary_key}" != "" ]]
		then
		    if  [[ "${AREA_CODE}" == 'ORA2VCDM' ]]
			then
			echo "ALTER SESSION SET S3BucketCredentials='" >> ${v_delete_script}
			echo "[" >> ${v_delete_script}
			echo '    {"bucket": "datamart-landing1","accessKey":"'${S3ACCESSKEY}'","secretAccessKey": "'${S3SECRETKEY}'"}' >> ${v_delete_script}
			echo "]';" >> ${v_delete_script}
			fi
			
			echo "BEGIN;" >> ${v_delete_script}
			
		    echo "DELETE AS SELECT ${v_target_table} " >> ${v_delete_script}
			echo "where ${v_primary_key} in (SELECT ${v_primary_key} FROM ${v_source_table});" >> ${v_delete_script}
			
			echo "END;" >> ${v_delete_script}
		
		else
			echo "BEGIN;" >> ${v_delete_script}
			echo "DELETE FROM ${v_target_table}; " >> ${v_delete_script}
			echo "END;" >> ${v_delete_script}
		fi


        if [[ ${v_return_code} -eq 0 ]]
        then
           
            Func_SQL_Handler_VCDM ${v_delete_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

        #cat ${DELETE_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}
#****************************************************************************************
# Function Name        : Func_Transfer_Target_Step
# Function Description : Insert data to target table
#****************************************************************************************
Func_Transfer_Target_Step()
{   echo "Starting....Func_Transfer_Target_Step"
    v_error_message=''
    v_return_code=0
    #v_target_table=$(echo "${TARGET_TABLE}" |tr '[A-Z]' '[a-z]')
	
	
    Func_Is_Table_Exist_VCDM "${v_target_table}"
    v_table_exist="${RESULT_VALUE}"
	
	Func_Describe_TableVCDM "${TARGET_SCHEMA}.${TARGET_TABLE}"
	v_table_desc="${RESULT_VALUE}"
	v_data_type=`echo "${v_table_desc}" | grep "| ${v_period_col} " | awk -F'|' '{print $4}' | sed 's/ //g' `
    v_period_col=`echo "${KEY1_COLUMN}" | sed s/' '/''/g`
	
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

	v_primary_key=''
	
	tmp_primary_key=`echo "${KEY1_COLUMN}" | sed s/','/' '/g`
	v_primary_key="${tmp_primary_key}"

	echo "SOURCE_TABLE=${SOURCE_TABLE}"	
	echo "v_primary_key=${v_primary_key}"
	echo "KEY1_COLUMN=${KEY1_COLUMN}"
	echo "KEY2_COLUMN=${KEY2_COLUMN}"
	echo "KEY3_COLUMN=${KEY3_COLUMN}"
	echo "KEY4_COLUMN=${KEY4_COLUMN}"
	
	
   if [[ ${v_return_code} -eq 0 ]]
   then

		v_transfer_script="${PATH_TEMP_DIR}/$$_VCDMTransferTarget.sql"
   
       echo "CONNECT TO VERTICA ${VCDMSQL_DATABASE} USER ${VCDMSQL_USER} PASSWORD '${VCDMSQL_PASSWORD}' ON '${VCDMSQL_HOST}', ${VCDMSQL_PORT};" >> ${v_transfer_script}
       echo "EXPORT TO VERTICA ${VCDMSQL_DATABASE}.${v_target_table}" >> ${v_transfer_script}
       echo " AS SELECT " >> ${v_transfer_script}
		
       # get list-columns
        v_get_col_list=$(echo "${v_table_desc}" | awk -F'|' '{print $3}') 
		v_col_list=$(echo "${v_get_col_list}" | tail -n +3)
   
      v_first_col='Y'
   
      v_first_col='Y'
      for v_col in `echo ${v_col_list}`
      do
          if [[ "${v_first_col}" == "Y" ]]
          then
              echo "    rtg.${v_col}" >> ${v_transfer_script}
              v_first_col='N'
          elif [[ "${v_col}" == "vc_par_key" ]]
          then
              echo "   ,${v_primary_key}  as vc_par_key " >> ${v_transfer_script}
          elif [[ "${v_col}" == "vc_syn_date" ]]
          then
              echo "   ,CURRENT_TIMESTAMP " >> ${v_transfer_script}
          else
              echo "   ,rtg.${v_col}" >> ${v_transfer_script}
          fi
      done
   
      echo "FROM ${SOURCE_TABLE} rtg"    >> ${v_transfer_script}
  
   if [[ ( "${v_primary_key}" != "" ) && ( "${LOAD_METHOD}" == 'DAILY_SUMMARY' ) ]]
   then
     echo "WHERE rtg.${v_primary_key}=DATE'${BUSINESS_DATE}' " >> ${v_transfer_script}
   elif  [[ ( "${v_primary_key}" != "" ) && ( "${LOAD_METHOD}" == 'MONTHLY_SUMMARY' ) ]]
   then
     if [[ "${v_data_type}" == 'int' ]]
        then
            echo "WHERE ${v_period_col} = ${MONTH_ID}; " >> ${v_transfer_script}

        elif [[ "${v_data_type}" == 'timestamp' ]]
        then
            echo "WHERE ${v_period_col} >= '${MONTH_FDATE} 00:00:00' " >> ${v_transfer_script}
            echo "  AND ${v_period_col} <= '${MONTH_LDATE} 23:59:59';" >> ${v_transfer_script}

        elif [[ "${v_data_type}" == 'date' ]]
        then
            echo "WHERE ${v_period_col} >= '${MONTH_FDATE}' " >> ${v_transfer_script}
            echo "  AND ${v_period_col} <= '${MONTH_LDATE}';" >> ${v_transfer_script}

        elif [[ ( "${v_data_type}" == 'varchar' ) || ( "${v_data_type}" == 'char' ) ]]
        then
            echo "WHERE ${v_period_col} = '${MONTH_ID}';" >> ${v_transfer_script}

        else
            v_error_message="'${v_data_type}' not support, column ${v_period_col}."
            v_return_code=9
      fi
   fi
	
   echo ";"	 >> ${v_transfer_script}
   echo "DISCONNECT ${VCDMSQL_DATABASE};"	 >> ${v_transfer_script}   
   

       Func_SQL_Handler_VCDM ${v_transfer_script} 'AEP'


        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        Func_Delete_File ${v_transfer_script}

    else
        v_error_message="Load table not exist, ${DB_STAGE}.${TARGET_TABLE}"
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
    echo "Starting....Func_Truncate_Target_Step"
    v_error_message=''
    v_return_code=0

    v_truncate_table="${1}"

    Func_Describe_TableVCDM "${v_truncate_table}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_truncate_script="${PATH_TEMP_DIR}/$$_VCDMTruncateTarget.sql"
       # > ${v_truncate_script}


       # > ${TRUNCATE_RESULT}
       # echo "\o ${TRUNCATE_RESULT}"                            >> ${v_truncate_script}
        echo "TRUNCATE TABLE ${v_truncate_table}; " >> ${v_truncate_script} 

        if [[ ${v_return_code} -eq 0 ]]
        then
            Func_SQL_Handler_VCDM ${v_truncate_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi
     Func_Delete_File ${v_truncate_script}
       # cat ${TRUNCATE_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Table not exist, ${v_truncate_table}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Delta_Target_Step
# Function Description : Insert data to target table
#****************************************************************************************
Func_Delta_Target_Step()
{   echo "Starting....Func_Delta_Target_Step"
    v_error_message=''
    v_return_code=0
    #v_target_table=$(echo "${TARGET_TABLE}" |tr '[A-Z]' '[a-z]')

    v_source_table="${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_target_table="${TARGET_SCHEMA}.${TARGET_TABLE}"
	v_delta_col="${KEY2_COLUMN}"
	
    Func_Is_Table_Exist_VCDM "${v_target_table}"
    v_table_exist="${RESULT_VALUE}"
	
	Func_Describe_TableVCDM "${v_target_table}"
	v_table_desc="${RESULT_VALUE}"


    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
		v_delta_script="${PATH_TEMP_DIR}/$$_VCDMDeltaTarget.sql"
		


        # get list-columns
        v_get_col_list=$(echo "${v_table_desc}" | awk -F'|' '{print $3}') 
		v_col_list=$(echo "${v_get_col_list}" | tail -n +3)
		


	   echo "CONNECT TO VERTICA ${VCDMSQL_DATABASE} USER ${VCDMSQL_USER} PASSWORD '${VCDMSQL_PASSWORD}' ON '${VCDMSQL_HOST}', ${VCDMSQL_PORT};" >> ${v_delta_script}
       echo "BEGIN;" >> ${v_delta_script}
	   echo "EXPORT TO VERTICA ${VCDMSQL_DATABASE}.${v_target_table}" >> ${v_delta_script}
       echo "AS SELECT "                                 >> ${v_delta_script}
	 
       v_first_col='Y'
       for v_col in `echo ${v_col_list}`
       do
           if [[ "${v_first_col}" == "Y" ]]
           then
               echo "    rtg.${v_col}" >> ${v_delta_script}
               v_first_col='N'
           elif [[ "${v_col}" == "vc_par_key" ]]
           then
               echo "   ,date'${BUSINESS_DATE}'" >> ${v_delta_script}
           elif [[ "${v_col}" == "vc_syn_date" ]]
           then
               echo "   ,CURRENT_TIMESTAMP " >> ${v_delta_script}
           else
               echo "   ,rtg.${v_col}" >> ${v_delta_script}
           fi
       done

       echo "FROM ${v_source_table} rtg"    >> ${v_delta_script}
       echo "WHERE ${v_delta_col}::date = date'${BUSINESS_DATE}' ;"    >> ${v_delta_script}
	   echo 'END;'>> ${v_delta_script}
	   

       Func_SQL_Handler_VCDM ${v_delta_script} 'AEP'

        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

       Func_Delete_File ${v_delta_script}
# #       cat ${INSERT_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Load table not exist, ${DB_STAGE}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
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
    echo "Starting....Func_Delete_Daily_Step"
    v_error_message=''
    v_return_code=0
	v_primary_key=''

    #v_target_table=$(echo "${TARGET_TABLE}" |tr '[A-Z]' '[a-z]')

	Func_Describe_TableVCDM "${v_target_table}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"
	
	
	tmp_primary_key=`echo "${KEY1_COLUMN}" | sed s/','/' '/g`
	v_primary_key="${tmp_primary_key}"
	
	echo "v_primary_key=${v_primary_key}"
	

    if [[ ${v_return_code} -eq 0 ]]
    then

		v_delete_script="${PATH_TEMP_DIR}/$$_VCDMDeleteTarget.sql"
		
			echo "BEGIN;" >> ${v_delete_script}
			 echo "SELECT DROP_PARTITIONS ('${v_target_table}', '${BUSINESS_DATE}', '${BUSINESS_DATE}');" >> ${v_delete_script}
			echo "END;" >> ${v_delete_script}
	


        if [[ ${v_return_code} -eq 0 ]]
        then
           
            Func_SQL_Handler_VCDM ${v_delete_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

        #cat ${DELETE_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Table not exist, ${TARGET_SCHEMA}.${TARGET_TABLE}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}


#****************************************************************************************
# Function Name        : Func_ExportTo_Target_Step
# Function Description : Insert data to target table
#****************************************************************************************
Func_ExportTo_Target_Step()
{   echo "Starting....Func_ExportTo_Target_Step"
    v_error_message=''
    v_return_code=0

    v_ExportTo_table="${1}"
	
    Func_Is_Table_Exist_VCDM "${v_ExportTo_table}"
    v_table_exist="${RESULT_VALUE}"
	
	Func_Describe_TableVCDM "${v_ExportTo_table}"
	v_table_desc="${RESULT_VALUE}"


        echo "SUMMARY_NAME=${SUMMARY_NAME}"
        echo "TARGET_TABLE=${TARGET_TABLE}"
	echo "SOURCE_TABLE=${SOURCE_TABLE}"	
	echo "v_primary_key=${v_primary_key}"
	echo "KEY1_COLUMN=${KEY1_COLUMN}"
	echo "KEY2_COLUMN=${KEY2_COLUMN}"
	echo "KEY3_COLUMN=${KEY3_COLUMN}"
	echo "KEY4_COLUMN=${KEY4_COLUMN}"
	
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_insert_script="${PATH_TEMP_DIR}/$$_VCDMExportToTarget.sql"
        > ${v_insert_script}
		> ${INSERT_RESULT}

        echo "CONNECT TO VERTICA ${VCDMSQL_DATABASE} USER ${VCDMSQL_USER} PASSWORD '${VCDMSQL_PASSWORD}' ON '${VCDMSQL_HOST}', ${VCDMSQL_PORT};" >> ${v_insert_script}
        		  
        echo "BEGIN;" >> ${v_insert_script}

        # get list-columns
        v_get_col_list=$(echo "${v_table_desc}" | awk -F'|' '{print $3}') 
		v_col_list=$(echo "${v_get_col_list}" | tail -n +3)
		

        echo "EXPORT TO VERTICA ${VCDMSQL_DATABASE}.${v_ExportTo_table}"   >> ${v_insert_script}
        echo "AS "                                                         >> ${v_insert_script}
                                                >> ${v_insert_script}
        echo "SELECT "                          >> ${v_insert_script}
	 
       v_first_col='Y'
       for v_col in `echo ${v_col_list}`
       do
           if [[ "${v_first_col}" == "Y" ]]
           then
               echo "    rtg.${v_col}" >> ${v_insert_script}
               v_first_col='N'
           elif [[ "${v_col}" == "vc_par_key" ]]
           then
               echo "   ,DATE'${BUSINESS_DATE}'" >> ${v_insert_script}
           elif [[ "${v_col}" == "vc_syn_date" ]]
           then
               echo "   ,CURRENT_TIMESTAMP " >> ${v_insert_script}
           else
               echo "   ,rtg.${v_col}" >> ${v_insert_script}
           fi
       done

       echo "FROM ${SOURCE_TABLE} rtg"    >> ${v_insert_script}
	   
        if [[ "${LOAD_METHOD}" != "TRUNCATE_EXPORT_UPDATE_INSERT" ]] 
        then
		    if [[ "${KEY1_COLUMN}" != "" ]] 
            then
		    echo "WHERE ${KEY1_COLUMN}::DATE = DATE'${BUSINESS_DATE}' "    >> ${v_insert_script}
            fi	
        fi	   
	   
	   
	   echo ';'>> ${v_insert_script}
	   echo 'END;'>> ${v_insert_script}
	  echo "DISCONNECT ${VCDMSQL_DATABASE};"	 >> ${v_insert_script}   

       Func_SQL_Handler_VCDM ${v_insert_script} 'AEP'

        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

		Func_Delete_File ${v_insert_script}
        cat ${INSERT_RESULT} >> ${LOG_FILE}
    else
        v_error_message="Load table not exist, ${DB_STAGE}.${TARGET_TABLE}"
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

#    Func_Is_Table_Partition "${TARGET_SCHEMA}.${TARGET_TABLE}"
#	 v_flag_yes="${RESULT_VALUE}"
    v_flag_yes=1

##
## Case table partition.
##
   if [[ ${v_flag_yes} -gt 0 ]]
   then
    Func_Describe_TableVCDM "${TARGET_SCHEMA}.${TARGET_TABLE}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_delete_script="${PATH_TEMP_DIR}/$$_VCDMDeleteTarget.sql"
        > ${v_delete_script}

        v_data_type=`echo "${v_table_desc}" | grep "| ${v_period_col} " | awk -F'|' '{print $4}' | sed 's/ //g' `

        # check timestamp(0),timestamp(6)
        v_data_type_ts=$(echo ${v_data_type} | cut -c1-9)
        [[ "${v_data_type_ts}" == "timestamp" ]] && v_data_type="timestamp"

        > ${DELETE_RESULT}
        echo "\o ${DELETE_RESULT}"                           >> ${v_delete_script}
        echo "SELECT count(1) FROM ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_delete_script}

        if [[ "${v_data_type}" == 'int' ]]
        then
            echo "WHERE ${v_period_col} = ${MONTH_ID}; " >> ${v_delete_script}
            echo "SELECT DROP_PARTITIONS ('${TARGET_SCHEMA}.${TARGET_TABLE}', ${MONTH_ID}, ${MONTH_ID});" >> ${v_delete_script}

        elif [[ "${v_data_type}" == 'timestamp' ]]
        then
            echo "WHERE ${v_period_col} >= '${MONTH_FDATE} 00:00:00' " >> ${v_delete_script}
            echo "  AND ${v_period_col} <= '${MONTH_LDATE} 23:59:59';" >> ${v_delete_script}
            echo "SELECT DROP_PARTITIONS ('${TARGET_SCHEMA}.${TARGET_TABLE}', '${MONTH_FDATE} 00:00:00', '${MONTH_LDATE} 23:59:59', 'true');" >> ${v_delete_script}

        elif [[ "${v_data_type}" == 'date' ]]
        then
            echo "WHERE ${v_period_col} >= '${MONTH_FDATE}' " >> ${v_delete_script}
            echo "  AND ${v_period_col} <= '${MONTH_LDATE}';" >> ${v_delete_script}
            echo "SELECT DROP_PARTITIONS ('${TARGET_SCHEMA}.${TARGET_TABLE}', '${MONTH_FDATE}', '${MONTH_LDATE}','true');" >> ${v_delete_script}

        elif [[ ( "${v_data_type}" == 'varchar' ) || ( "${v_data_type}" == 'char' ) ]]
        then
            echo "WHERE ${v_period_col} = '${MONTH_ID}';" >> ${v_delete_script}
            echo "SELECT DROP_PARTITIONS ('${TARGET_SCHEMA}.${TARGET_TABLE}', '${MONTH_ID}', '${MONTH_ID}');" >> ${v_delete_script}

        else
            v_error_message="Func_Delete_Monthly_Step() Period data type '${v_data_type}' not support, column ${v_period_col}."
            v_return_code=9
        fi

        if [[ ${v_return_code} -eq 0 ]]
        then
            Func_SQL_Handler_VCDM ${v_delete_script}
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
    Func_Describe_TableVCDM "${TARGET_SCHEMA}.${TARGET_TABLE}"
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
        echo "DELETE FROM  ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_delete_script}

        if [[ "${v_data_type}" == 'int' ]]
        then
            echo "WHERE ${v_period_col} = ${MONTH_ID}; " >> ${v_delete_script}
        elif [[ "${v_data_type}" == 'timestamp' ]]
        then
            echo "WHERE ${v_period_col} >= '${MONTH_FDATE} 00:00:00' " >> ${v_delete_script}
            echo "  AND ${v_period_col} <= '${MONTH_LDATE} 23:59:59';" >> ${v_delete_script}
        elif [[ "${v_data_type}" == 'date' ]]
        then
            echo "WHERE ${v_period_col} >= '${MONTH_FDATE}' " >> ${v_delete_script}
            echo "  AND ${v_period_col} <= '${MONTH_LDATE}';" >> ${v_delete_script}
        elif [[ ( "${v_data_type}" == 'varchar' ) || ( "${v_data_type}" == 'char' ) ]]
        then
            echo "WHERE ${v_period_col} = '${MONTH_ID}';" >> ${v_delete_script}
        else
            v_error_message="Func_Delete_Monthly_Step() Period data type '${v_data_type}' not support, column ${v_period_col}."
            v_return_code=9
        fi

        if [[ ${v_return_code} -eq 0 ]]
        then
            Func_SQL_Handler_VCDM ${v_delete_script}
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"
        fi

       Func_Delete_File ${v_delete_script}
       # cat ${DELETE_RESULT} >> ${LOG_FILE}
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
        v_insert_script="${PATH_TEMP_DIR}/$$_VCDMInsertTarget.sql"
        > ${v_insert_script}

        v_data_type=`echo "${v_table_desc}" | grep "| ${v_period_col} " | awk -F'|' '{print $4}' | sed 's/ //g' `
        v_col_list=$(echo "${v_table_desc}" | grep ${v_target_table} | awk -F'|' '{print $3}')

        # check timestamp(0),timestamp(6)
        v_data_type_ts=$(echo ${v_data_type} | cut -c1-9)
        [[ "${v_data_type_ts}" == "timestamp" ]] && v_data_type="timestamp"

        > ${INSERT_RESULT}
        echo "\o ${INSERT_RESULT}"                           >> ${v_insert_script}
        echo "INSERT INTO ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_insert_script}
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
        echo "SELECT "                                       >> ${v_insert_script}
	 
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
                echo "   ,CURRENT_TIMESTAMP as dw_last_update_time" >> ${v_insert_script}
            else
                echo "   ,${v_col}" >> ${v_insert_script}
            fi
        done
        
        echo "FROM ${DB_STAGE}.${RTG_TABLE_NAME}"    >> ${v_insert_script}

        if [[ "${v_data_type}" == 'int' ]]
        then
            echo "WHERE ${v_period_col} = ${MONTH_ID}; " >> ${v_insert_script}
        elif [[ "${v_data_type}" == 'timestamp' ]]
        then
            echo "WHERE ${v_period_col} >= '${MONTH_FDATE} 00:00:00' " >> ${v_insert_script}
            echo "  AND ${v_period_col} <= '${MONTH_LDATE} 23:59:59';" >> ${v_insert_script}
        elif [[ "${v_data_type}" == 'date' ]]
        then
            echo "WHERE ${v_period_col} >= '${MONTH_FDATE}' " >> ${v_insert_script}
            echo "  AND ${v_period_col} <= '${MONTH_LDATE}';" >> ${v_insert_script}
        elif [[ ( "${v_data_type}" == 'varchar' ) || ( "${v_data_type}" == 'char' ) ]]
        then
            echo "WHERE ${v_period_col} = '${MONTH_ID}';" >> ${v_insert_script}
        else
            v_error_message="Func_Insert_Monthly_Step() Period data type '${v_data_type}' not support, column ${v_period_col}."
            v_return_code=9
        fi

        if [[ ${v_return_code} -eq 0 ]]
        then
            Func_SQL_Handler_VCDM ${v_insert_script} 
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
# Function Name        : Func_Insert_Summary_Target_Step
# Function Description : Insert data to target table
#****************************************************************************************
Func_Insert_Summary_Target_Step()
{   echo "Starting....Func_Insert_Summary_Target_Step"
    v_error_message=''
    v_return_code=0
    #v_target_table=$(echo "${TARGET_TABLE}" |tr '[A-Z]' '[a-z]')
	
	
    Func_Is_Table_Exist_VCDM "${v_target_table}"
    v_table_exist="${RESULT_VALUE}"
	
	Func_Describe_TableVCDM "${TARGET_SCHEMA}.${TARGET_TABLE}"
	v_table_desc="${RESULT_VALUE}"
	v_data_type=`echo "${v_table_desc}" | grep "| ${v_period_col} " | awk -F'|' '{print $4}' | sed 's/ //g' `
    v_period_col=`echo "${KEY1_COLUMN}" | sed s/' '/''/g`
	
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

	v_primary_key=''
	
	tmp_primary_key=`echo "${KEY1_COLUMN}" | sed s/','/' '/g`
	v_primary_key="${tmp_primary_key}"

	echo "SOURCE_TABLE=${SOURCE_TABLE}"	
	echo "v_primary_key=${v_primary_key}"
	echo "KEY1_COLUMN=${KEY1_COLUMN}"
	echo "KEY2_COLUMN=${KEY2_COLUMN}"
	echo "KEY3_COLUMN=${KEY3_COLUMN}"
	echo "KEY4_COLUMN=${KEY4_COLUMN}"
	echo "TARGET_TABLE=${TARGET_SCHEMA}.${TARGET_TABLE}"
	
   if [[ ${v_return_code} -eq 0 ]]
   then

		v_insert_script="${PATH_TEMP_DIR}/$$_VCDMInsertTarget.sql" > ${v_insert_script}
	
        echo "ALTER SESSION SET S3BucketCredentials='" >> ${v_insert_script}
        echo "[" >> ${v_insert_script}
        echo '    {"bucket": "datamart-landing1","accessKey": "'${S3ACCESS_KEY}'","secretAccessKey": "'${S3SECRET_KEY}'"}' >> ${v_insert_script}
        echo "]';" >> ${v_insert_script}
	
        echo "BEGIN;" >> ${v_insert_script}
		
       # get list-columns
        v_get_col_list=$(echo "${v_table_desc}" | awk -F'|' '{print $3}') 
		v_col_list=$(echo "${v_get_col_list}" | tail -n +3)
	
        echo "\o ${INSERT_RESULT}"                           >> ${v_insert_script}
        echo "INSERT INTO ${TARGET_SCHEMA}.${TARGET_TABLE} " >> ${v_insert_script}
        echo "("                                             >> ${v_insert_script}
	
       v_first_col='Y'
       for v_col in `echo ${v_col_list}`
       do
           if [[ "${v_first_col}" == "Y" ]]
           then
               echo "    ${v_col}"  >> ${v_insert_script}
               v_first_col='N'
           else
               echo "   ,${v_col}" >> ${v_insert_script}
           fi
       done
	 
       echo ") "                                                 >> ${v_insert_script}
       echo "SELECT "                                            >> ${v_insert_script}
	 
       v_first_col='Y'
       for v_col in `echo ${v_col_list}`
       do
           if [[ "${v_first_col}" == "Y" ]]
           then
               echo "    rtg.${v_col}" >> ${v_insert_script}
               v_first_col='N'
           elif [[ "${v_col}" == "vc_par_key" ]]
           then
		       if  [[ "${LOAD_METHOD}" == 'MONTHLY_SUMMARY2' ]]
			   then  
			       echo "   ,${MONTH_ID}"  >> ${v_insert_script}
			   else	   
			       echo "   ,DATE'${BUSINESS_DATE}'" >> ${v_insert_script}
			   fi
			
           elif [[ "${v_col}" == "vc_syn_date" ]]
           then
               echo "   ,CURRENT_TIMESTAMP " >> ${v_insert_script}
           else
               echo "   ,rtg.${v_col}" >> ${v_insert_script}
           fi
       done
	
       echo "FROM ${DB_STAGE}.${TARGET_TABLE} rtg"    >> ${v_insert_script}

  #######################################
  # if [[ ( "${v_primary_key}" != "" ) && ( "${LOAD_METHOD}" == 'DAILY_SUMMARY' ) ]]
  # then
  #   echo "where rtg.${v_primary_key}=DATE'${BUSINESS_DATE}' " >> ${v_insert_script}
  # elif  [[ ( "${v_primary_key}" != "" ) && ( "${LOAD_METHOD}" == 'MONTHLY_SUMMARY' ) ]]
  # then
  #   if [[ "${v_data_type}" == 'int' ]]
  #      then
  #          echo "where ${v_period_col} = ${MONTH_ID}; " >> ${v_insert_script}
  #
  #      elif [[ "${v_data_type}" == 'timestamp' ]]
  #      then
  #          echo "where ${v_period_col} >= '${MONTH_FDATE} 00:00:00' " >> ${v_insert_script}
  #          echo "  and ${v_period_col} <= '${MONTH_LDATE} 23:59:59';" >> ${v_insert_script}
  #
  #      elif [[ "${v_data_type}" == 'date' ]]
  #      then
  #          echo "where ${v_period_col} >= '${MONTH_FDATE}' " >> ${v_insert_script}
  #          echo "  and ${v_period_col} <= '${MONTH_LDATE}';" >> ${v_insert_script}
  #
  #      elif [[ ( "${v_data_type}" == 'varchar' ) || ( "${v_data_type}" == 'char' ) ]]
  #      then
  #          echo "where ${v_period_col} = '${MONTH_ID}';" >> ${v_insert_script}
  #
  #      else
  #          v_error_message="'${v_data_type}' not support, column ${v_period_col}."
  #          v_return_code=9
  #    fi
  # fi
	
   echo ";"	 >> ${v_insert_script}
   echo 'END;'>> ${v_insert_script}
   

       Func_SQL_Handler_VCDM ${v_insert_script}


        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        Func_Delete_File ${v_insert_script}

    else
        v_error_message="Load table not exist, ${DB_STAGE}.${TARGET_TABLE}"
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
    v_error_message=''



echo "DB_STAGE=${DB_STAGE}"
echo "LOAD_METHOD=${LOAD_METHOD}"
echo "AREA_CODE=${AREA_CODE}"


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
           elif [[ "${LOAD_METHOD}" == 'UPDATE_INSERT' ]]
           then
               case ${v_exec_step} in
                   0) Func_Update_Exist_Step ;;
                   1) Func_Insert_NotExist_Step ;;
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
					0) Func_Truncate_Target_Step "${TARGET_SCHEMA}.${TARGET_TABLE}" ;;
					1) Func_Insert_Target_Step ;;
				esac
			elif [[ "${LOAD_METHOD}" == 'DAILY_SUMMARY' ]]
			then
				case ${v_exec_step} in
				    0) Func_Delete_Daily_Step ;;
					1) Func_Transfer_Target_Step ;;
				esac	
            elif [[ "${LOAD_METHOD}" == 'DELTA_UPDATE_INSERT' ]]
            then
               case ${v_exec_step} in
			       0) Func_Delete_Target_Step   ;;
			       1) Func_Delta_Target_Step    ;;
                   2) Func_Update_Exist_Step    ;;
                   3) Func_Insert_NotExist_Step ;;
               esac
		    elif [[ "${LOAD_METHOD}" == 'TRUNCATE_EXPORT_UPDATE_INSERT' ]]
            then
               case ${v_exec_step} in
			       0) Func_Truncate_Target_Step "${DB_STAGE}.${TARGET_TABLE}" ;;
			       1) Func_ExportTo_Target_Step "${DB_STAGE}.${TARGET_TABLE}"  ;;
                   2) Func_Update_Exist_Step    ;;
                   3) Func_Insert_NotExist_Step ;;
               esac
           elif [[ "${LOAD_METHOD}" == 'TRUNCATE_EXPORT' ]]
            then
               case ${v_exec_step} in
					0) Func_Truncate_Target_Step "${TARGET_SCHEMA}.${TARGET_TABLE}";;
					1) Func_ExportTo_Target_Step "${TARGET_SCHEMA}.${TARGET_TABLE}";;
               esac
           elif [[ "${LOAD_METHOD}" == 'MONTHLY_SUMMARY' ]]
            then
               case ${v_exec_step} in
                   0) Func_Delete_Monthly_Step  ;;
                   1) Func_Transfer_Target_Step  ;;
              esac
           elif [[ "${LOAD_METHOD}" == 'DAILY_SUMMARY2' ]]
            then
               case ${v_exec_step} in
                   0) Func_Delete_Daily_Step  ;;
                   1) Func_Insert_Summary_Target_Step  ;;
              esac	
           elif [[ "${LOAD_METHOD}" == 'MONTHLY_SUMMARY2' ]]
            then
               case ${v_exec_step} in
                   0) Func_Delete_Monthly_Step  ;;
                   1) Func_Insert_Summary_Target_Step  ;;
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

   v_error_message="`grep -e 'Error' -e 'ERROR ' ${ETL_SCREEN_LOG}`"
   if [[ "${v_error_message}" != "" ]]
   then
       RETURN_CODE=9
	   ERROR_MESSAGE=${v_error_message}
   fi	

    if [[ ${RETURN_CODE} -ne 9 ]]
    then
        #Func_Get_Table_Record "${DB_STAGE}.${RTG_TABLE_NAME}"
        #TOTAL_INPUT="${RESULT_VALUE}"
		#
        #Func_Get_Effective_Record ${INSERT_RESULT}
        #TOTAL_INSERT="${RESULT_VALUE}"
		#
        #Func_Get_Effective_Record ${UPDATE_RESULT}
        #TOTAL_UPDATE="${RESULT_VALUE}"
		#
        #Func_Get_Effective_Record ${DELETE_RESULT}
        #TOTAL_DELETE="${RESULT_VALUE}"
		#
        #ERROR_MESSAGE="${MC_ERROR_MESSAGE}"
        #RETURN_CODE="${MC_RETURN_CODE}"
		#
        #Func_Truncate_ReadyToTarget_temp_Table
		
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

        #Func_Insert_Process_Load_Summary_Info "${sPROCESS_NAME}" "${TARGET_SCHEMA}" "${TARGET_TABLE}" "${TOTAL_INPUT}" "${TOTAL_INSERT}" "${TOTAL_UPDATE}" "${TOTAL_DELETE}" "${FRMWRK_DATE_DATE}"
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