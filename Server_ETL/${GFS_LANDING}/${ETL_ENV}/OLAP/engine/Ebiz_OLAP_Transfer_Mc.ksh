#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Transfer_Mc.ksh
# Description    : Transfer file module control
# Parameter      : 1. COMMON
#                  2. SOURCE
#                  3. TARGET
#                  4. TRANSFER_TO (VERTICA,IMPALA)
# Create Date    : 10 Dec 2015
# Author         : Gun T.
# Usage          : Ebiz_OLAP_Transfer_Mc.ksh <COMMON> <SOURCE> <TARGET> <TRANSFER_TO>
##########################################################################################

#***************************************************************************************
#  Input argument
#***************************************************************************************
#Pattern config file.
#<PROCESS_NAME>|TXF_TYPE<DAILY,MONTHLY,FULLTABLE>|Tranfer To:<IMPALA,VERTICA>|<SRC_SCHEMA>.<SRC_TABLE>|<TRG_SCHEMA>.<TRG_TABLE>|<PRT_KEY>
#
# v_common="${AREA_CODE}:${FILE_PATTERN}:${TXF_TYPE}:${PERIOD_ID}:${PRT_KEY}"
# v_source="${SOURCE_SCHEMA}.${SOURCE_TABLE}"
# v_target="${TARGET_SCHEMA}.${TARGET_TABLE}"

T_COMMON="${1}"
T_SOURCE="${2}"
T_TARGET="${3}"
TRANSFER_TO="${4}"

AREA_CODE=`echo "${T_COMMON}"    | cut -f1 -d':'`
FILE_PATTERN=`echo "${T_COMMON}" | cut -f2 -d':'`
TXF_TYPE=`echo "${T_COMMON}"     | cut -f3 -d':'`
PERIOD_ID=`echo "${T_COMMON}"    | cut -f4 -d':'`
PRT_KEY=`echo "${T_COMMON}"     | cut -f5 -d':'`

#SOURCE_HOST=""
#SOURCE_USER=""

#v_SOURCE_HOST=`echo "${T_SOURCE}" | cut -f1 -d':'`
#v_SOURCE_USER=`echo "${T_SOURCE}" | cut -f2 -d':'`

SOURCE_SCHEMA=`echo "${T_SOURCE}" | cut -f1 -d'.'`
SOURCE_TABLE=`echo  "${T_SOURCE}" | cut -f2 -d'.'`

#eval SOURCE_HOST='$'${v_SOURCE_HOST}
#eval SOURCE_USER='$'${V_SOURCE_USER}

#TARGET_HOST=""
#TARGET_DBNAME=""
#TARGET_USER=""

#v_TARGET_HOST=`echo "${T_TARGET}" | cut -f1 -d':'`
#v_TARGET_DBNAME=`echo "${T_TARGET}" | cut -f2 -d':'`
#v_TARGET_USER=`echo "${T_TARGET}" | cut -f3 -d':'`

TARGET_SCHEMA=`echo "${T_TARGET}" | cut -f1 -d'.'`
TARGET_TABLE=`echo  "${T_TARGET}" | cut -f2 -d'.'`

#eval TARGET_HOST='$'${v_TARGET_HOST}
#eval TARGET_DBNAME='$'${v_TARGET_DBNAME}
#eval TARGET_USER='$'${v_TARGET_USER}

#***************************************************************************************
#  Initialize variable
#***************************************************************************************
## HDFS_EXPORT_PATH="hdfs://dtacprodnamenode/user/aepvuser/ext_table" # configure in Global.

MODULE_NAME="Transfer_Mc_${AREA_CODE}_${FILE_PATTERN}"
MODULE_START="$(date +'%Y-%m-%d %H:%M:%S')"

unset MODULE_STEP
if [[ "${TRANSFER_TO}" == "IMPALA" ]]
then
  MODULE_STEP[0]="Export_To_Parquet_${AREA_CODE}_${FILE_PATTERN}"
  MODULE_STEP[1]="Import_To_Impala_${AREA_CODE}_${FILE_PATTERN}"
  MODULE_STEP[2]="Clean_HDFS_File_${AREA_CODE}_${FILE_PATTERN}"
fi

if [[ "${TRANSFER_TO}" == "VERTICA" ]]
then
  MODULE_STEP[0]="Export_To_Temp_${AREA_CODE}_${FILE_PATTERN}"
  MODULE_STEP[1]="Import_To_Vertica_${AREA_CODE}_${FILE_PATTERN}"
  MODULE_STEP[2]="Clean_HDFS_File_${AREA_CODE}_${FILE_PATTERN}"
fi

NUM_OF_STEP="${#MODULE_STEP[*]}"

START_STEP_INDEX=0

PATH_TEMP_DIR="${PATH_TEMP}/Transfer_Mc"
LOG_FILE="${PATH_LOG}/${AREA_CODE}/${EXECUTION_ID}_${JOB_NAME}.log"

INPUT_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${FILE_PATTERN}_Transfer_InputResult.log"
OUTPUT_RESULT="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${FILE_PATTERN}_Transfer_OutputResult.log"

VC2IM_COLUMNS="${PATH_TEMP_DIR}/${EXECUTION_ID}_${AREA_CODE}_${FILE_PATTERN}_Transfer_Columns.txt"

TOTAL_INPUT=0
TOTAL_OUTPUT=0
FAIL_STEP_NAME=''
MC_ERROR_MESSAGE=''
MC_RETURN_CODE=0
ERROR_MESSAGE=''
RETURN_CODE=0

if [[ "${PERIOD_ID}" == "" ]]
then
 OUTPUT_FILE_NAME="${FILE_PATTERN}_FULL"
else
 OUTPUT_FILE_NAME="${FILE_PATTERN}_${PERIOD_ID}"
fi

Func_Create_Directory "${PATH_TEMP_DIR}/${AREA_CODE}"

#*********************************************************************************
# Function Name : Func_Export_To_Parquet
# Description   : Execute export file.
# Parameter     : 1. source_table (schema.table)
#                 2. period_id <yyyymmdd>
#                 3. prt_key (cols partition)
#                 4. hdfs_ext_path
#*********************************************************************************
Func_Export_To_Parquet()
{
    v_error_message=''
    v_return_code=0

    v_schema_name=`echo "${1}" | tr '[A-Z]' '[a-z]' |cut -d'.' -f1`
    v_table_name=`echo  "${1}" | tr '[A-Z]' '[a-z]' |cut -d'.' -f2`
    v_period_id="${2}"
    v_prt_key="${3}"
    v_hdfs_ext_path="${4}"

    v_temp_script=""

    Func_Describe_Table_View "${v_schema_name}.${v_table_name}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    Func_Write_Log_Header "VC2IM-Export table : ${v_schema_name}.${v_table_name}, v_return_code : ${v_return_code}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_temp_script="${PATH_TEMP_DIR}/$$_Export.sql"
        > ${v_temp_script}
        > ${INPUT_RESULT}

        v_col_list=$(echo "${v_table_desc}" | grep "| ${v_table_name}" | awk -F'|' '{print $3":"$4}' |sed s/" "//g ) # get list-cols and datatype
        echo ${v_col_list} > ${VC2IM_COLUMNS}

        #Clear temporary path in hadoop.
        Func_HDFS_Delete_Path "${v_hdfs_ext_path}"

        #Generate command export data.
       {
        echo "\o ${INPUT_RESULT}"
        echo "EXPORT TO PARQUET(directory = '${v_hdfs_ext_path}',fileMode='777',dirMode='777') "
        echo "AS SELECT "

        v_first_col='Y'
        for v_cols in `echo ${v_col_list}`
        do
            v_col=$(echo  "${v_cols}" | cut -d':' -f1)
            v_type=$(echo "${v_cols}" | cut -d':' -f2)

            # check timestamp(0),timestamp(6)
            v_type_ts=$(echo ${v_type} | cut -c1-9)
            [[ "${v_type_ts}" == "timestamp" ]] && v_type="timestamp"

            if [[ "${v_first_col}" == "Y" ]]
            then
                if [[ "${v_type}" ==  "date" ]]
                then
                    echo "    to_char(${v_col},'YYYY-MM-DD')::varchar(10) as ${v_col}"
                elif [[ "${v_type}" ==  "timestamp" ]]
                then
                    echo "    to_char(${v_col},'YYYY-MM-DD HH24:MI:SS')::varchar(19) as ${v_col}"
                else
                    echo "    ${v_col}"
               fi
                v_first_col='N'
            else
                if [[ "${v_type}" ==  "date" ]]
                then
                    echo "    ,to_char(${v_col},'YYYY-MM-DD')::varchar(10) as ${v_col}"
                elif [[ "${v_type}" ==  "timestamp" ]]
                then
                    echo "    ,to_char(${v_col},'YYYY-MM-DD HH24:MI:SS')::varchar(19) as ${v_col}"
                else
                    echo "    ,${v_col}"
               fi
            fi
        done
        
        if [[ "${TXF_TYPE}" == "DAILY" ]] || [[ "${TXF_TYPE}" == "MONTHLY" ]]
        then
            echo "FROM ${v_schema_name}.${v_table_name} WHERE ${v_prt_key} = '${v_period_id}';"
        else
            echo "FROM ${v_schema_name}.${v_table_name};"
        fi
        } > ${v_temp_script}

        #cat ${v_temp_script} > /gfs_landing1/dtac/OLAP/script/control/gun_ext_vc2im_step1.txt
		
        Func_SQL_Handler ${v_temp_script}
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        Func_Delete_File ${v_temp_script}

        cat ${INPUT_RESULT} >> ${LOG_FILE}

    else
        v_error_message="Source table does not exist, ${v_schema_name}.${v_table_name}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*********************************************************************************
# Function Name : Func_Import_To_Impala
# Description   : Execute import to Impala.
# Parameter     : 1. source_table (schema.table)
#                 2. period_id <yyyymmdd>
#                 3. prt_key (cols partition)
#                 4. hdfs_ext_path
#*********************************************************************************
Func_Import_To_Impala()
{
    v_error_message=''
    v_return_code=0

    v_schema_name=`echo "${1}" | tr '[A-Z]' '[a-z]' |cut -d'.' -f1`
    v_table_name=`echo  "${1}" | tr '[A-Z]' '[a-z]' |cut -d'.' -f2`
    v_period_id="${2}"
    v_prt_key="${3}"
    v_hdfs_ext_path="${4}"

    v_temp_script=""

    Func_IMP_Describe_Table "${v_schema_name}.${v_table_name}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    Func_Write_Log_Header "VC2IM-Import table : ${v_schema_name}.${v_table_name}, v_return_code : ${v_return_code}"
 
    echo "Retrun code: ${v_return_code}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_temp_script="${PATH_TEMP_DIR}/$$_IMP_Import.sql"
        > ${v_temp_script}
        > ${OUTPUT_RESULT}

        # get list columns for generate target table in impala.
        v_col_list=$(echo "${v_table_desc}" | awk -F'|' 'BEGIN {OFS=":"}{print $2,$3}' |sed s/" "//g )

        # get list columns for create external sync with vertica external table.
        v_col_list2=$(cat ${VC2IM_COLUMNS})

       #Generate command external table for read file on hdfs.
       {
        echo "DROP TABLE IF EXISTS  dtphtt.ext_${v_table_name};"
        echo "CREATE EXTERNAL TABLE dtphtt.ext_${v_table_name}"
        echo "("

        v_first_col='Y'
        for v_cols in `echo ${v_col_list2}`
        do
            v_col=$(echo  "${v_cols}" | cut -d':' -f1)
            v_type=$(echo "${v_cols}" | cut -d':' -f2 |sed s/numeric/decimal/g )

            # check timestamp(0),timestamp(6)
            v_type_ts=$(echo ${v_type} | cut -c1-9)
            [[ "${v_type_ts}" == "timestamp" ]] && v_type="timestamp"

            if [[ "${v_first_col}" == "Y" ]]
            then
                if [[ "${v_type}" ==  "date" ]]
                then
                    echo "    ${v_col}    varchar(10)"
                elif [[ "${v_type}" ==  "timestamp" ]]
                then
                    echo "    ${v_col}    varchar(19)"
                elif [[ "${v_type}" ==  "int" ]]
                then
                    echo "    ${v_col}    bigint"
                else
                    echo "    ${v_col}    ${v_type}"
               fi
                v_first_col='N'
            else
                if [[ "${v_type}" ==  "date" ]]
                then
                    echo "    ,${v_col}    varchar(10)"
                elif [[ "${v_type}" ==  "timestamp" ]]
                then
                    echo "    ,${v_col}    varchar(19)"
                elif [[ "${v_type}" ==  "int" ]]
                then
                    echo "    ,${v_col}    bigint"
                else
                    echo "    ,${v_col}    ${v_type}"
               fi
            fi
        done

        echo ")"
        echo "STORED AS PARQUET"
        echo "LOCATION '${v_hdfs_ext_path}';"

        ## Generate command insert target table in impala.
        if [[ "${TXF_TYPE}" == "DAILY" ]] || [[ "${TXF_TYPE}" == "MONTHLY" ]]
        then
            v_period_id=$(echo "${v_period_id}" |awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')
            echo "ALTER TABLE ${v_schema_name}.${v_table_name} DROP IF EXISTS PARTITION (${v_prt_key}='${v_period_id}');"
            echo ""
            echo "INSERT INTO ${v_schema_name}.${v_table_name} PARTITION(${v_prt_key})"
            echo "SELECT"

            v_first_col='Y'
            for v_cols in `echo ${v_col_list}`
            do
                v_col=$(echo  "${v_cols}" | cut -d':' -f1)
                v_type=$(echo "${v_cols}" | cut -d':' -f2)
                
                if [[ "${v_first_col}" == "Y" ]]
                then
                    if [[ "${v_type}" ==  "date" ]]
                    then
                        echo "    ${v_col}"
                    elif [[ "${v_type}" ==  "timestamp" ]]
                    then
                        echo "    cast(${v_col} as timestamp) as  ${v_col}"
                    elif [[ "${v_type}" ==  "int" ]]
                    then
                        echo "    cast(${v_col} as int) as  ${v_col}"
                    else
                        echo "    ${v_col}"
                   fi
                    v_first_col='N'
                else
                    if [[ "${v_type}" ==  "date" ]]
                    then
                        echo "    ,${v_col}"
                    elif [[ "${v_type}" ==  "timestamp" ]]
                    then
                        echo "    ,cast(${v_col} as timestamp) as  ${v_col}"
                    elif [[ "${v_type}" ==  "int" ]]
                    then
                        echo "    ,cast(${v_col} as int) as  ${v_col}"
                    else
                        echo "    ,${v_col}"
                   fi
                fi
            done
            echo "FROM dtphtt.ext_${v_table_name};"

        else
	    echo "TRUNCATE TABLE ${v_schema_name}.${v_table_name};"
            echo ""
            echo "INSERT INTO ${v_schema_name}.${v_table_name}"
            echo "SELECT"

            v_first_col='Y'
            for v_cols in `echo ${v_col_list}`
            do
                v_col=$(echo  "${v_cols}" | cut -d':' -f1)
                v_type=$(echo "${v_cols}" | cut -d':' -f2)
                
                if [[ "${v_first_col}" == "Y" ]]
                then
                    if [[ "${v_type}" ==  "date" ]]
                    then
                        echo "    ${v_col}"
                    elif [[ "${v_type}" ==  "timestamp" ]]
                    then
                        echo "    cast(${v_col} as timestamp) as  ${v_col}"
                    elif [[ "${v_type}" ==  "int" ]]
                    then
                        echo "    cast(${v_col} as int) as  ${v_col}"
                    else
                        echo "    ${v_col}"
                   fi
                    v_first_col='N'
                else
                    if [[ "${v_type}" ==  "date" ]]
                    then
                        echo "    ,${v_col}"
                    elif [[ "${v_type}" ==  "timestamp" ]]
                    then
                        echo "    ,cast(${v_col} as timestamp) as  ${v_col}"
                    elif [[ "${v_type}" ==  "int" ]]
                    then
                        echo "    ,cast(${v_col} as int) as  ${v_col}"
                    else
                        echo "    ,${v_col}"
                   fi
                fi
            done

            echo "FROM dtphtt.ext_${v_table_name};"
        fi
        
        } > ${v_temp_script}
    
        #cat ${v_temp_script} > /gfs_landing1/dtac/OLAP/script/control/gun_im2vc_step2.txt

        Func_IMP_SQL_Handler ${v_temp_script}
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        ## Get Log step Insert_to_Target to INSERT_RESULT's file ##
        tail -4 ${LOG_FILE} > ${OUTPUT_RESULT}
			
        Func_IMP_Refresh_Table "${v_schema_name}.${v_table_name}"

        Func_Delete_File ${v_temp_script}
    else
        v_error_message="IMPALA:- Target table does not exist, ${v_schema_name}.${v_table_name}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*********************************************************************************
# Function Name : Func_Convert_Encoding
# Description   : Execute export file.
# Parameter     : 1. source_file <output_file>
#                 2. source's file encoding type
#                 3. target's file encoding type
#*********************************************************************************
Func_Convert_Encoding()
{
    v_src_file_name="${1}"
    v_src_file_enc="${2}"
    v_trg_file_enc="${3}"
    
    echo "## $(date +'[%Y-%m-%d %H:%M:%S]') Convert Type   : ${v_src_file_enc} => ${v_trg_file_enc}"
    Func_Write_Log_Header "Convert Encoding File : ${v_src_file_name}"

    Func_Convert_Encoding_File "${v_src_file_name}" "${v_src_file_enc}" "${v_trg_file_enc}"

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*********************************************************************************
# Function Name : Func_Export_To_Temp #im2vc#
# Description   : Execute prepare data before sent to Vertica.
# Parameter     : 1. source_table (schema.table)
#                 2. period_id <yyyymmdd>
#                 3. prt_key (cols partition)
#                 4. hdfs_ext_path
#                 5. imp_temp_table
#*********************************************************************************
Func_Export_To_Temp()
{
 ## create temporay table type parquet no partition.
    v_error_message=''
    v_return_code=0

    v_schema_name=`echo "${1}" | tr '[A-Z]' '[a-z]' |cut -d'.' -f1`
    v_table_name=`echo  "${1}" | tr '[A-Z]' '[a-z]' |cut -d'.' -f2`
    v_period_id="${2}"
    v_prt_key="${3}"
    v_hdfs_ext_path="${4}"
    v_temp_table_name="${5}"

    v_temp_script=""

    v_temp_script="${PATH_TEMP_DIR}/$$_impexp.sql"
    > ${v_temp_script}

    Func_IMP_Describe_Table "${v_schema_name}.${v_table_name}"
    #Func_IMP_Describe_Table "${v_temp_table_name}"
    v_table_desc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    Func_Write_Log_Header "IM2VC-Export table : ${v_schema_name}.${v_table_name}, v_return_code : ${v_return_code}"

    if [[ ${v_return_code} -eq 0 ]]
    then
	    
        v_col_list=$(echo "${v_table_desc}" | awk -F'|' 'BEGIN {OFS=":"}{print $2,$3}' | sed s/" "//g ) # get list-cols and datatype

        > ${INPUT_RESULT}
        #Create empty file for sol : No files match in vertica external table. 
        #hadoop fs -touchz "${v_hdfs_ext_path}/empty_file.parq"

       {
        ## Create temp table and change timestamp columns to varchar(19).
        echo "DROP TABLE IF EXISTS ${v_temp_table_name}; "
        echo "CREATE TABLE ${v_temp_table_name} "
        echo " ROW FORMAT DELIMITED FIELDS TERMINATED BY '|' LINES TERMINATED BY '\n' "
        echo " WITH SERDEPROPERTIES ('field.delim'='|', 'line.delim'='\n', 'serialization.format'='|') "
        echo " STORED AS PARQUET "
        echo " LOCATION '${v_hdfs_ext_path}'"
        echo " AS "
        echo " ( SELECT "

        v_first_col='Y'
        for v_cols in `echo ${v_col_list}`
        do
            v_col=$(echo  "${v_cols}" | cut -d':' -f1)
            v_type=$(echo "${v_cols}" | cut -d':' -f2)
               
            if [[ "${v_first_col}" == "Y" ]]
            then
                if [[ "${v_type}" == "timestamp" ]]
                then
                    echo "     cast(from_timestamp(${v_col},'yyyy-MM-dd HH:mm:ss') as varchar(19)) as ${v_col}"
                elif [[ "${v_type}" == "bigint" ]]
                then
                    echo "     cast(${v_col} as decimal(32,0)) as ${v_col}"
                else
                    echo "     ${v_col}"
               fi
               v_first_col='N'
            else
                if [[ "${v_type}" == "timestamp" ]]
                then
                    echo "     ,cast(from_timestamp(${v_col},'yyyy-MM-dd HH:mm:ss') as varchar(19)) as ${v_col}"
                elif [[ "${v_type}" == "bigint" ]]
                then
                    echo "     ,cast(${v_col} as decimal(32,0)) as ${v_col}"
                else
                    echo "     ,${v_col}"
               fi
            fi
        done
        echo "FROM ${v_schema_name}.${v_table_name} limit 0);"

        echo "INSERT INTO ${v_temp_table_name}"
        echo "("

        ## insert target partition table.
        v_first_col='Y'
        for v_cols in `echo ${v_col_list}`
        do
            v_col=$(echo  "${v_cols}" | cut -d':' -f1)
            v_type=$(echo "${v_cols}" | cut -d':' -f2)
               
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "     ${v_col}"
                v_first_col='N'
            else
                echo "    ,${v_col}"
            fi
        done

        echo ")"
        echo "SELECT"

        v_first_col='Y'
        for v_cols in `echo ${v_col_list}`
        do
            v_col=$(echo  "${v_cols}" | cut -d':' -f1)
            v_type=$(echo "${v_cols}" | cut -d':' -f2)
               
            if [[ "${v_first_col}" == "Y" ]]
            then
                if [[ "${v_type}" == "timestamp" ]]
                then
                    echo "     cast(from_timestamp(${v_col},'yyyy-MM-dd HH:mm:ss') as varchar(19)) as ${v_col}"
                elif [[ "${v_type}" == "bigint" ]]
                then
                    echo "     cast(${v_col} as decimal(32,0)) as ${v_col}"
                else
                    echo "     ${v_col}"
               fi
               v_first_col='N'
            else
                if [[ "${v_type}" == "timestamp" ]]
                then
                    echo "     ,cast(from_timestamp(${v_col},'yyyy-MM-dd HH:mm:ss') as varchar(19)) as ${v_col}"
                elif [[ "${v_type}" == "bigint" ]]
                then
                    echo "     ,cast(${v_col} as decimal(32,0)) as ${v_col}"
                else
                    echo "     ,${v_col}"
               fi
            fi
        done

        if [[ "${TXF_TYPE}" == "DAILY" ]] || [[ "${TXF_TYPE}" == "MONTHLY" ]]
        then
            if [[ "${TXF_TYPE}" == "DAILY" ]]
            then
             v_period_id=$(echo "${v_period_id}" |awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')
            else
             v_period_id=$(echo "${v_period_id}" |awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')
            fi

            echo "FROM  ${v_schema_name}.${v_table_name}"
            echo "WHERE ${v_prt_key} = '${v_period_id}';"
        else
           echo "FROM  ${v_schema_name}.${v_table_name};"
        fi
        } > ${v_temp_script}

     #cat ${v_temp_script} > /gfs_landing1/dtac/OLAP/script/control/gun_im2vc_step_1.txt

     Func_IMP_SQL_Handler ${v_temp_script}
     v_error_message="${ERROR_MESSAGE}"
     v_return_code="${RETURN_CODE}"

     ## Get Log step Insert_to_Target to INPUT_RESULT's file ##
     tail -4 ${LOG_FILE} > ${INPUT_RESULT}
     Func_Delete_File ${v_temp_script}
    else
      v_error_message="IMPALA:- Source table does not exist, ${v_schema_name}.${v_table_name}"
      v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}
#*********************************************************************************
# Function Name : Func_Import_To_Vertica
# Description   : Execute import to Vertica.
# Parameter     : 1. source_table (schema.table)
#                 2. period_id <yyyymmdd>
#                 3. prt_key (cols partition)
#                 4. hdfs_ext_path
#*********************************************************************************
Func_Import_To_Vertica()
{
    v_error_message=''
    v_return_code=0

    v_schema_name_vtc=$(echo "${1}" | tr '[A-Z]' '[a-z]' |cut -d'.' -f1)
    v_table_name_vtc=$(echo  "${1}" | tr '[A-Z]' '[a-z]' |cut -d'.' -f2)
    v_period_id="${2}"
    v_prt_key="${3}"
    v_hdfs_ext_path="${4}"
    v_imp_temp_table_name="${5}"

    #echo "v_schema_name_vtc: ${v_schema_name_vtc} ,v_table_name_vtc:${v_table_name_vtc}" > /gfs_landing1/dtac/OLAP/script/control/gun_im2vc_step_2.txt

    v_temp_script=""
    v_ext_table_name_vtc="dtpvtt.ext_txf_${v_table_name_vtc}"
    v_tmp_table_name_vtc="dtpvtt.tmp_txf_${v_table_name_vtc}"

    #List columns in impala temp for create external table.
    Func_IMP_Describe_Table "${v_imp_temp_table_name}"
    v_table_desc_imp="${RESULT_VALUE}"
    v_col_list_imp=$(echo "${v_table_desc_imp}" | awk -F'|' 'BEGIN{OFS=":"} {print $2,$3}' |sed s/" "//g )

    #List columns in target tables.
    Func_Describe_Table "${v_schema_name_vtc}.${v_table_name_vtc}"
    v_table_desc_vtc="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    v_col_list_vtc=$(echo "${v_table_desc_vtc}" | grep ${v_table_name_vtc} | awk -F'|' 'BEGIN{OFS=":"} {print $3,$4}' |sed s/" "//g ) # get list-cols and datatype

    Func_Write_Log_Header "IM2VC-Import table : ${v_schema_name_vtc}.${v_table_name_vtc}, v_return_code : ${v_return_code}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_temp_script="${PATH_TEMP_DIR}/$$_VTC_import.sql"

        > ${v_temp_script}
        > ${OUTPUT_RESULT}

       ## Create empty file for sol : No files match in vertica external table.
       hadoop fs -touchz "${v_hdfs_ext_path}/empty_file.parq"

       #Generate command import data.
       {
        echo "DROP TABLE IF EXISTS ${v_ext_table_name_vtc};"
        echo "CREATE EXTERNAL TABLE ${v_ext_table_name_vtc}"
        echo "("

        v_first_col='Y'
        for v_cols in `echo ${v_col_list_imp}`
        do
            v_col=$(echo  "${v_cols}" | cut -d':' -f1)
            v_type=$(echo "${v_cols}" | cut -d':' -f2)
            
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "      ${v_col}    ${v_type}"
                v_first_col='N'
            else
                echo "    ,${v_col}    ${v_type}"
            fi
        done

        echo ") AS COPY FROM '${v_hdfs_ext_path}/*.parq' PARQUET;"

        echo "DROP TABLE IF EXISTS ${v_tmp_table_name_vtc};";
        echo "CREATE TABLE ${v_tmp_table_name_vtc} "
		echo "( "
		
        v_first_col='Y'
        for v_cols in `echo ${v_col_list_imp}`
        do
            v_col=$(echo  "${v_cols}" | cut -d':' -f1)
            v_type=$(echo "${v_cols}" | cut -d':' -f2)
            
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "     ${v_col}    ${v_type}"
                v_first_col='N'
            else
                echo "    ,${v_col}    ${v_type}"
            fi
        done
		echo ") include schema privileges;"
        
        echo "INSERT INTO ${v_tmp_table_name_vtc}"
		echo "("
		v_first_col='Y'
        for v_cols in `echo ${v_col_list_imp}`
        do
            v_col=$(echo  "${v_cols}" | cut -d':' -f1)
            v_type=$(echo "${v_cols}" | cut -d':' -f2)
            
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "     ${v_col}"
                v_first_col='N'
            else
                echo "    ,${v_col}"
            fi
        done
		echo ")"
        echo "SELECT "

        v_first_col='Y'
        for v_cols in `echo ${v_col_list_imp}`
        do
            v_col=$(echo  "${v_cols}" | cut -d':' -f1)
            v_type=$(echo "${v_cols}" | cut -d':' -f2)
            
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "     ${v_col}"
                v_first_col='N'
            else
                echo "    ,${v_col}"
            fi
        done

		echo "FROM ${v_ext_table_name_vtc};"

        ## Clean target table.
        if [[ "${TXF_TYPE}" == "DAILY" ]]
        then
            v_period_id=$( echo "${v_period_id}" | awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')
            #echo "DELETE FROM ${v_schema_name_vtc}.${v_table_name_vtc} WHERE ${v_prt_key} = '${v_period_id}'::date;"
            echo "SELECT DROP_PARTITIONS('${v_schema_name_vtc}.${v_table_name_vtc}', '${v_period_id}', '${v_period_id}');" 
        elif [[ "${TXF_TYPE}" == "MONTHLY" ]]
        then
            v_period_id=$( echo "${v_period_id}" | awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')
            ##v_period_id=$( echo "${v_period_id}" | cut -c1-6)
            #echo "DELETE FROM ${v_schema_name_vtc}.${v_table_name_vtc} WHERE ${v_prt_key} = '${v_period_id}';"
            echo "SELECT DROP_PARTITIONS('${v_schema_name_vtc}.${v_table_name_vtc}', '${v_period_id}', '${v_period_id}');" 
        else
            echo "TRUNCATE TABLE ${v_schema_name_vtc}.${v_table_name_vtc};"
        fi

        echo "\o ${OUTPUT_RESULT}"
        echo "INSERT /*+ direct */ INTO ${v_schema_name_vtc}.${v_table_name_vtc}"
        echo "("

        v_first_col='Y'
        for v_cols in `echo ${v_col_list_vtc}`
        do
            v_col=$(echo  "${v_cols}" | cut -d':' -f1)
            v_type=$(echo "${v_cols}" | cut -d':' -f2)
            
            if [[ "${v_first_col}" == "Y" ]]
            then
                echo "     ${v_col}"
                v_first_col='N'
            else
                echo "    ,${v_col}"
            fi
        done

        echo ")"
        echo "SELECT "

        v_first_col='Y'
        for v_cols in `echo ${v_col_list_vtc}`
        do
            v_col=$(echo  "${v_cols}" | cut -d':' -f1)
            v_type=$(echo "${v_cols}" | cut -d':' -f2)
            v_check_ts=$(echo "${v_type}"|cut -c1-9)

            if [[ "${v_first_col}" == "Y" ]]
            then
                if [[ "${v_type}" ==  "date" ]]
                then
                    echo "     cast(${v_col} as date) as ${v_col}"
                elif [[ "${v_check_ts}" == "timestamp" ]]
                then
                    echo "     cast(${v_col} as timestamp) as ${v_col}"
                else
                    echo "     ${v_col}"
               fi
                v_first_col='N'
            else
                if [[ "${v_type}" ==  "date" ]]
                then
                    echo "    ,cast(${v_col} as date) as ${v_col}"
                elif [[ "${v_check_ts}" == "timestamp" ]]
                then
                    echo "    ,cast(${v_col} as timestamp) as ${v_col}"
                else
                    echo "    ,${v_col}"
               fi
            fi
        done
        echo "FROM ${v_tmp_table_name_vtc};"
        } > ${v_temp_script}

        #echo "===============" >> /gfs_landing1/dtac/OLAP/script/control/gun_im2vc_step_2.txt
        #cat ${v_temp_script} >> /gfs_landing1/dtac/OLAP/script/control/gun_im2vc_step_2.txt
		
        Func_SQL_Handler ${v_temp_script}
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        Func_Delete_File ${v_temp_script}

        cat ${OUTPUT_RESULT} >> ${LOG_FILE}

        # Clean temp file in HDFS by pass impala truncate table.
        # drop table v_ext_table_name_vtc="dtpvtt.ext_txf_${v_table_name_vtc}"
        # drop table v_tmp_table_name_vtc="dtpvtt.tmp_txf_${v_table_name_vtc}"
    else
        v_error_message="VERTICA:- Target table does not exist, ${v_schema_name_vtc}.${v_table_name_vtc}"
        v_return_code="${RETURN_CODE}"
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#****************************************************************************************
# Function Name        : Func_Transfer_Summary
# Function Description : Display summary
# Parameter            : N/A
#****************************************************************************************
Func_Transfer_Summary()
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
    
    v_input=`echo  ${TOTAL_INPUT}`
    v_output=`echo ${TOTAL_OUTPUT}`
    v_insert=${v_output}

    echo "## [${v_timestamp}] -------------------------------------------------------"
    echo "## [${v_timestamp}] SUMMARY"
    echo "## [${v_timestamp}] Total Input    : ${v_input}"
    echo "## [${v_timestamp}] Total Output   : ${v_output}"
    
    Func_Insert_Summary_Log "${v_start}" "${v_finish}" "${v_input}" "${v_output}" "${v_update}" "${v_insert}" "${v_error}"
}

#********************************************************************************
# Function Name            : Func_Transfer_Module_Control
# Function Description     : Transfer by utility copy command.
#********************************************************************************
Func_Transfer_Module_Control()
{
    v_step_error=''
    v_step_return=0
    v_status_code=''
    v_table_name=''
    v_exec_step=${START_STEP_INDEX}
    v_source_table="${SOURCE_SCHEMA}.${SOURCE_TABLE}"
    v_target_table="${TARGET_SCHEMA}.${TARGET_TABLE}"
    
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

        if [[ "${TRANSFER_TO}" == "IMPALA" ]]
        then
          v_table_name=`echo "${SOURCE_TABLE}" | tr '[A-Z]' '[a-z]'`
          v_hdfs_ext_path="${HDFS_EXPORT_PATH}/VC2IM/${v_table_name}"

          case ${v_exec_step} in
            0) Func_Export_To_Parquet "${v_source_table}" "${PERIOD_ID}" "${PRT_KEY}" "${v_hdfs_ext_path}";;
            1) Func_Import_To_Impala  "${v_target_table}" "${PERIOD_ID}" "${PRT_KEY}" "${v_hdfs_ext_path}";;
            2) Func_HDFS_Delete_Path  "${v_hdfs_ext_path}";;
          esac
        fi

        if [[ "${TRANSFER_TO}" == "VERTICA" ]]
        then
          v_schema_name=`echo "${SOURCE_SCHEMA}" | tr '[A-Z]' '[a-z]'`
          v_table_name=`echo  "${SOURCE_TABLE}"  | tr '[A-Z]' '[a-z]'`

          v_hdfs_ext_path="${HDFS_EXPORT_PATH}/IM2VC/${v_table_name}"
          v_imp_temp_table_name="dtphtt.im2vc_${v_schema_name}_${v_table_name}"

          case ${v_exec_step} in
            0) Func_Export_To_Temp     "${v_source_table}" "${PERIOD_ID}" "${PRT_KEY}" "${v_hdfs_ext_path}" "${v_imp_temp_table_name}";;
            1) Func_Import_To_Vertica  "${v_target_table}" "${PERIOD_ID}" "${PRT_KEY}" "${v_hdfs_ext_path}" "${v_imp_temp_table_name}";;
            2) Func_IMP_Truncate_Table "${v_imp_temp_table_name}";;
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
            Func_PrintAlert_Log "${v_status_code}" "${v_error_message}"
        fi

        Func_PrintLog_End_Step  "${v_status_code}"
        Func_Update_End_Job "${EXECUTION_ID}" "${JOB_NAME}" "${MODULE_NAME}" "${MODULE_STEP[${v_exec_step}]}" "${v_status_code}"

        if [[ "${v_status_code}" == "F" ]]
        then
            break;
        fi

        v_exec_step=`expr ${v_exec_step} + 1`
    done;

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

    Func_PrintHeader_ModuleInfo "N/A" "${MODULE_NAME}" "${TARGET_SCHEMA}.${TARGET_TABLE}"
    Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
    return ${RETURN_CODE}
fi

Func_PrintHeader_ModuleInfo "${EXECUTION_ID}" "${MODULE_NAME}" "${TARGET_SCHEMA}.${TARGET_TABLE}"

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
    Func_Transfer_Module_Control
    MC_ERROR_MESSAGE="${ERROR_MESSAGE}"
    MC_RETURN_CODE="${RETURN_CODE}"
    
    ##echo "MC_RETURN_CODE: ${RETURN_CODE}"
    if [[ ${MC_RETURN_CODE} -ne 9 ]]
    then
        Func_Get_Effective_Record ${INPUT_RESULT}
        TOTAL_INPUT="${RESULT_VALUE}"

        Func_Get_Effective_Record ${OUTPUT_RESULT}
        TOTAL_OUTPUT="${RESULT_VALUE}"

        TOTAL_UPDATE=0
        TOTAL_DELETE=0

        Func_Delete_File ${INPUT_RESULT}
        Func_Delete_File ${OUTPUT_RESULT}
    fi
fi

case ${RETURN_CODE} in
    0) JOB_STATUS='C' ;;
    5) JOB_STATUS='W' ;;
    9) JOB_STATUS='F' ;;
esac

if [[ ${RETURN_CODE} == 0 ]]
then
   Func_Transfer_Summary
fi

Func_Update_End_Job "${EXECUTION_ID}" "${JOB_NAME}" "${MODULE_NAME}" "N/A" "${JOB_STATUS}"

ERROR_MESSAGE="${MC_ERROR_MESSAGE}"
RETURN_CODE="${MC_RETURN_CODE}"
return ${RETURN_CODE}
