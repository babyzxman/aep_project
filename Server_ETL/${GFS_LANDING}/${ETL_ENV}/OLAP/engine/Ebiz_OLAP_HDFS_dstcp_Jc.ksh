#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_HDFS_dstcp_Jc.ksh
# Description    : Transform script control
# Parameter      : 1. AREA_CODE
#                  2. SUMMARY_NAME(PROCESS_NAME)
#                  3. PERIOD_ID
#                  4. DB_CONN
# Create Date    : 12-Aug-2025                                                           #
# Author         : Naruebej H.                                                          #
# Usage          : Ebiz_OLAP_HDFS_dstcp_Jc.ksh <AREA_CODE> <SUMMARY_NAME> <PERIOD_ID>
##########################################################################################

#***************************************************************************************
#  Input argument
#***************************************************************************************
exec_mode=$0
AREA_CODE="${1}"
SUMMARY_NAME=`echo "${2}" | awk -F':' '{print $1}' | sed s/' '//g`
SUMMARY_EXT=`echo "${2}"  | awk -F':' '{print $2}' | sed s/' '//g`
PERIOD_ID="${3}"
DB_CONN="${4}"

case ${DB_CONN} in
  'I') DB_RUNNING="IMPALA"  ;;
  'V') DB_RUNNING="VERTICA" ;;
esac

#echo "DB_RUNNING=${DB_RUNNING}"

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
JOB_NAME="HDFS_dstcp_Jc_${AREA_CODE}_${SUMMARY_NAME}"

unset PROCESS_NAME
PROCESS_NAME="${SUMMARY_NAME}"

unset MODULE_CTRL
MODULE_CTRL[0]="Transform_Mc_${AREA_CODE}_${SUMMARY_NAME}"

unset CYCLE_NO

unset BC_MTH_ID
unset BC_MTH_YEAR
unset MTH_ID
unset MONTH_ID
unset MONTH_YEAR
unset MONTH_MONTH
unset MONTH_LDAY
unset MONTH_LDATE
unset MONTH_FDATE

unset BC_PREV_MTH_ID
unset BC_PREV_MTH_YEAR
unset PREV_MTH_ID
unset PREV_MONTH_ID
unset PREV_MONTH_YEAR
unset PREV_MONTH_MONTH
unset PREV_MONTH_LDAY
unset PREV_MONTH_LDATE
unset PREV_MONTH_FDATE

unset BC_NEXT_MTH_ID
unset BC_NEXT_MTH_YEAR
unset NEXT_MTH_ID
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
    MODULE_CTRL[0]="Transform_Mc_${AREA_CODE}_${SUMMARY_NAME}:${SUMMARY_EXT}"
fi

NUM_OF_MODULE="${#MODULE_CTRL[*]}"
START_MODULE_INDEX=0
EXECUTION_ID="$$"

PATH_TEMP_DIR="${PATH_TEMP}/HDFS_dstcp_Jc"
FILE_TRANSFORM_CONFIG="${PATH_CONFIG}/Ebiz_${PROJECT_CODE}_${AREA_CODE}_Transfer.cfg"
LOG_FILE="${PATH_LOG}/${AREA_CODE}/${EXECUTION_ID}_${JOB_NAME}.log"

LAST_JOB_STATUS=''
FAIL_MODULE_NAME=''
JC_ERROR_MESSAGE=''
JC_RETURN_CODE=0
ERROR_MESSAGE=''
RETURN_CODE=0

#***************************************************************************************
#  Transform configuration variable
#***************************************************************************************
COPY_OPTION=''
TARGET_SCHEMA=''
TARGET_TABLE=''
STAGING_TABLE=''
RTG_TABLE_NAME=''

Func_Create_Directory "${PATH_TEMP_DIR}"
Func_Create_Directory "${PATH_LOG}/${AREA_CODE}"

#****************************************************************************************
# Function Name        : Func_Set_Transform_Property
# Function Description : Setup transform step
#****************************************************************************************
Func_Set_Transform_Property()
{
    v_error_message=''
    v_return_code=0
    v_config_record=''
    v_file=${PATH_TEMP_DIR}/tmpOLAP.$$

    if [[ -f ${FILE_TRANSFORM_CONFIG} ]]
    then
        cat ${FILE_TRANSFORM_CONFIG} | cut -f1 -d'#' | grep ^"${SUMMARY_NAME}|" > ${v_file}
        while read -r v_file_record
        do
            v_config_record="${v_file_record}"
            break;
        done < ${v_file}

        rm -f ${v_file}

        if [[ "${v_config_record}" == "" ]]
        then
            v_error_message="Cannot find configuration for transforming ${SUMMARY_NAME}, Please check ${FILE_TRANSFORM_CONFIG}"
            v_return_code=9
        fi
    else
        v_error_message="Transform configuration file not exist, ${FILE_TRANSFORM_CONFIG}"
        v_return_code=9
    fi

    if [[ ${v_return_code} -eq 0 ]]
    then
        COPY_OPTION=$(echo "${v_config_record}"  | cut -f2 -d'|' | tr  '[:lower:]' '[:upper:]')
        SOURCE_TYPE=$(echo "${v_config_record}" | cut -f3 -d'|' | tr  '[:lower:]' '[:upper:]')
        SOURCE_PATH=$(echo "${v_config_record}" | cut -f4 -d'|' | sed 's/\/$//g')
        SOURCE_NAME=$(echo "${v_config_record}"  | cut -f5 -d'|' | sed 's/^\///g')
        SOURCE_DB_NM=$(echo "${v_config_record}" | cut -f6 -d'|' | tr  '[:lower:]' '[:upper:]')
        SOURCE_TB_NM=$(echo "${v_config_record}" | cut -f7 -d'|' | tr  '[:lower:]' '[:upper:]')
        SOURCE_CONDI=$(echo "${v_config_record}" | cut -f8 -d'|' )
        TARGET_TYPE=$(echo "${v_config_record}" | cut -f9 -d'|' | tr  '[:lower:]' '[:upper:]')
        TARGET_PATH=$(echo "${v_config_record}" | cut -f10 -d'|' | sed 's/\/$//g')
        TARGET_NAME=$(echo "${v_config_record}" | cut -f11 -d'|' | sed 's/^\///g')
    fi

    if [[ ${v_return_code} -eq 0 ]]
    then
        if [[ ( ${COPY_OPTION} != 'OVERWRITE' ) && ( ${COPY_OPTION} != 'UPDATE' ) ]]
        then
            v_error_message="Unknow copy option '${COPY_OPTION}', Please check ${FILE_TRANSFORM_CONFIG}"
            v_return_code=9
        else
            case ${COPY_OPTION} in
                'DAILY_SUMMARY') Func_Validate_DateID ${PERIOD_ID} ;;
                'MONTHLY_SUMMARY') Func_Validate_MonthID ${PERIOD_ID} ;;
            esac
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"

            if [[ ${v_return_code} -eq 0 ]]
            then
                if [[ ${COPY_OPTION} == 'OVERWRITE' ]]
                then
                    DATE_ID="${PERIOD_ID}"
                    MONTH_ID=`echo "${PERIOD_ID}" | cut -c1-6`
             DISTCP_OPTION="-overwrite"
                elif [[ ${COPY_OPTION} == 'UPDATE' ]]
                then
                    DATE_ID="${PERIOD_ID}01"
                    MONTH_ID=`echo "${PERIOD_ID}" | cut -c1-6`
            DISTCP_OPTION="-update"
                else
                    DATE_ID=$(date +'%Y%m%d')
                    MONTH_ID=$(date +'%Y%m')
                    DISTCP_OPTION=""
                fi

                Func_Update_PMonth_List ${MONTH_ID}
                Func_Update_NMonth_List ${MONTH_ID}
                Func_Update_PDate_List ${DATE_ID}
                Func_Update_NDate_List ${DATE_ID}
                Func_Bill_Cycle ${DATE_ID}

                CYCLE_NO="${BC_CYCLE_NO}"

            ## Current month
                MONTH_YEAR="${PREV_MONTH_YEAR[0]}"
                MONTH_MONTH="${PREV_MONTH_MONTH[0]}"
                MONTH_LDAY="${PREV_MONTH_LDAY[0]}"
                MONTH_LDATE="${PREV_MONTH_LDATE[0]}"
                MONTH_FDATE="${PREV_MONTH_FDATE[0]}"

            ## Current date
                DATE_YEAR="${PREV_DATE_YEAR[0]}"
                DATE_MONTH="${PREV_DATE_MONTH[0]}"
                DATE_DAY="${PREV_DATE_DAY[0]}"
                DATE_DATE="${PREV_DATE_DATE[0]}"

            # Previous date
                PREV_DATE_ID="${PREV_DATE_ID[1]}"
                PREV_DATE_DAY="${PREV_DATE_DAY[1]}"
                PREV_DATE_MONTH="${PREV_DATE_MONTH[1]}"
                PREV_DATE_YEAR="${PREV_DATE_YEAR[1]}"
                PREV_DATE_DATE="${PREV_DATE_DATE[1]}"
            # Next date
                NEXT_DATE_ID="${NEXT_DATE_ID[1]}"
                NEXT_DATE_DAY="${NEXT_DATE_DAY[1]}"
                NEXT_DATE_MONTH="${NEXT_DATE_MONTH[1]}"
                NEXT_DATE_YEAR="${NEXT_DATE_YEAR[1]}"
                NEXT_DATE_DATE="${NEXT_DATE_DATE[1]}"
            
            # Previous Month.
                PREV_MONTH_ID="${PREV_MONTH_ID[1]}"
                PREV_MONTH_YEAR="${PREV_MONTH_YEAR[1]}"
                PREV_MONTH_MONTH="${PREV_MONTH_MONTH[1]}"
                PREV_MONTH_LDAY="${PREV_MONTH_LDAY[1]}"
                PREV_MONTH_LDATE="${PREV_MONTH_LDATE[1]}"
            # Next Month.
                NEXT_MONTH_ID="${NEXT_MONTH_ID[1]}"
                NEXT_MONTH_YEAR="${NEXT_MONTH_YEAR[1]}"
                NEXT_MONTH_MONTH="${NEXT_MONTH_MONTH[1]}"
                NEXT_MONTH_LDAY="${NEXT_MONTH_LDAY[1]}"
                NEXT_MONTH_LDATE="${NEXT_MONTH_LDATE[1]}"

            fi
        fi
    fi
    
    if [[ "${SOURCE_TYPE}" == "TABLE" ]]
    then
        if [[ ( "${SOURCE_DB_NM}" == "" ) && ( ${v_return_code} -eq 0 ) ]]
        then
            v_error_message="No source database name set, Please check ${FILE_TRANSFORM_CONFIG}"
            v_return_code=9
        fi
        
        if [[ ( "${SOURCE_TB_NM}" == "" ) && ( ${v_return_code} -eq 0 ) ]]
        then
            v_error_message="No source Table name set, Please check ${FILE_TRANSFORM_CONFIG}"
            v_return_code=9
        fi
    else
        if [[ ( "${SOURCE_PATH}" == "" ) && ( ${v_return_code} -eq 0 ) ]]
        then
            v_error_message="No source file set, Please check ${FILE_TRANSFORM_CONFIG}"
            v_return_code=9
        fi
        
        if [[ ( "${SOURCE_NAME}" == "" ) && ( ${v_return_code} -eq 0 ) ]]
        then
            v_error_message="No source path set, Please check ${FILE_TRANSFORM_CONFIG}"
            v_return_code=9
        fi
    fi
    
    if [[ ( "${TARGET_NAME}" == "" ) && ( ${v_return_code} -eq 0 ) ]]
    then
        v_error_message="No target file set, Please check ${FILE_TRANSFORM_CONFIG}"
        v_return_code=9
    fi

    if [[ ( "${TARGET_PATH}" == "" ) && ( ${v_return_code} -eq 0 ) ]]
    then
        v_error_message="No target path set, Please check ${FILE_TRANSFORM_CONFIG}"
        v_return_code=9
    fi
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}


#*****************************************************************************************
# Function Name        : Func_DISTCP_ModuleFunc_EST_TMOUT_Module
# Function Description : Transform module
# Parameter            : N/A
#*****************************************************************************************
Func_EST_TMOUT_Module()
{
    ERROR_MESSAGE=''
    RETURN_CODE=0
    SizeList="$1"
    
    #echo "Func_EST_TMOUT_Module:SizeList: ${SizeList}" >> ${LOG_FILE}
    Ttl_Size=$(echo "${SizeList}" | awk '{
                    # Regular Expression "0"
                    match($0, /^ *([0-9.]+)([KMGTP]?B)/, arr);
                    num = arr[1];
                    unit = arr[2];
                    
                    if (num == 0) {
                        print 0;
                        next; 
                    }
                    
                    switch (unit) {
                        case "B":
                            print num / 1024 / 1024;
                            break;
                        case "KB":
                            print num / 1024;
                            break;
                        case "MB":
                            print num;
                            break;
                        case "GB":
                            print num * 1024;
                            break;
                        case "TB":
                            print num * 1024 * 1024;
                            break;
                        case "PB":
                            print num * 1024 * 1024 * 1024;
                            break;
                        default:
                            print 0;
                            break;
                    }
                    }' | paste -sd+ | bc -l)

    echo "## [${v_timestamp}] Total size hdfs  : ${Ttl_Size}   "              >> ${LOG_FILE}
            
    array_length=${#AR_SIZE_TM[@]}

    TIMEOUT=""
    
    for ((i = 0; i < array_length; i++)); do
        read size time <<< $(echo "${AR_SIZE_TM[i]}" | awk '{print $1, $3}')
        
        if ((Ttl_Size >= size)); then
            TIMEOUT=$time
            if ((i+1 < array_length)); then
                next_size=$(echo "${AR_SIZE_TM[i+1]}" | awk '{print $1}')
                if ((Ttl_Size < next_size)); then
                    break
                fi
            fi
        else
            break
        fi
    done
    
    if [ -z "$TIMEOUT" ]; then
        echo "Warnning: Could not find a matching timeout. set to default value." >> ${LOG_FILE}
        TIMEOUT=60
    else
        echo "## [${v_timestamp}] Timeout for ${Ttl_Size}MB is: ${TIMEOUT}s" >> ${LOG_FILE}
    fi
}


#*****************************************************************************************
# Function Name        : Func_Prep_SRC_Path_Module
# Function Description : Transform module
# Parameter            : N/A
#*****************************************************************************************
Func_Prep_SRC_Path_Module() {
    if [ "$#" -eq 0 ]; then
        echo "Error: No paths provided." >&2
        return 1
    fi

    printf "%s\n" "$@" | awk '
        BEGIN {
            FS = "/";
            OFS = "/";
        }

        # Store each path and its components in a 2D array
        {
            for (i = 1; i <= NF; i++) {
                paths[NR][i] = $i;
            }
            num_fields = NF;
        }

        END {
            # Build the final path string
            result = "";
            
            # Loop through each field (column)
            for (i = 1; i <= num_fields; i++) {
                is_common = 1;
                
                # Compare the current field across all paths
                for (j = 2; j <= NR; j++) {
                    if (paths[j][i] != paths[1][i]) {
                        is_common = 0;
                        break;
                    }
                }
                
                # Append the common part or a wildcard to the final path
                if (is_common == 1) {
                    result = (result == "" ? "" : result OFS) paths[1][i];
                } else {
                    result = (result == "" ? "" : result OFS) "*";
                }
            }
            
            # Print the final result
            print result;
        }
    '
}



#*****************************************************************************************
# Function Name        : Func_Prepair_SRC_Table_Module
# Function Description : Transform module
# Parameter            : N/A
#*****************************************************************************************
Func_Prepair_SRC_Table_Module()
{
    ERROR_MESSAGE=''
    RETURN_CODE=0
    SOURCE=""
    HDFS_SIZE_LIST=""
    
    v_tmp_pre_src_script="${PATH_TEMP_DIR}/get_par_tbl_${AREA_CODE}_${SUMMARY_NAME}_$(date +%H%m%s).sql"
    v_tmp_pre_src_log=${PATH_TEMP_DIR}/temp_log_${AREA_CODE}_${SUMMARY_NAME}_${DATE_DATE}_$(date +%H%m%s).$$
    v_tmp_imp_result=${PATH_TEMP_DIR}/temp_imp_result_log_${AREA_CODE}_${SUMMARY_NAME}_${DATE_DATE}_$(date +%H%m%s).$$
    
    cat ${LOG_FILE} > ${v_tmp_pre_src_log}
    > ${LOG_FILE}
    
    TMP_PRESRC_TBL_NM=$(echo "${DB_STAGE}.${SOURCE_TB_NM}_TEMP_PRESRC_DISTCP")
    
    echo "## [${v_timestamp}] Info: Get partition of ${SOURCE_DB_NM}.${SOURCE_TB_NM} table." >> ${LOG_FILE}
    /bin/impala-shell -i rs-aep-hmn-403:21000 -u aepuser -d dtphtt -k -q "SHOW PARTITIONS ${SOURCE_DB_NM}.${SOURCE_TB_NM};" > ${v_tmp_imp_result}


    RETURN_CODE=$?
    if [[ ${RETURN_CODE} -eq 0 ]]
    then
        #Func_IMP_SQL_Handler ${v_tmp_pre_src_script}

        #SOURCE=$(grep -i "hdfs://" ${LOG_FILE} | awk -F"'" '{print $2}')
        #CHK_ROW_SRC_CNT=$(grep -i "ROW_CNT_PRESRC_CHK" ${LOG_FILE} | awk -F"'" '{print $2}')
        #CHK_ROW_SRC_CNT=$(awk -F'|' 'toupper($0) ~ /ROW_CNT_PRESRC_CHK/ { getline; getline; print $2 }' ${LOG_FILE})
        
        dt_grp=$(echo ${DATE_DATE} | sed 's/\-/\\-/g')
        LOWER_CONDI=$(echo "${SOURCE_CONDI}" | tr '[:upper:]' '[:lower:]')
        
        if [[ "${LOWER_CONDI}" == *','* && "${LOWER_CONDI}" == *'yyyy'* ]]
        then
            echo "## [${v_timestamp}] Info: Set date on partition column: ${SOURCE_CONDI}." >> ${LOG_FILE}
            par_col=$(echo ${SOURCE_CONDI} | tr '[:lower:]' '[:upper:]' | sed  "s/YYYY/${vYear}/g" | sed "s/MM/$vMonth/g" | sed "s/DD/$vDay/g" | sed "s/,/\.\*/g" | sed 's/\-/\\-/g' | tr '[:upper:]' '[:lower:]')
        elif [[ "${LOWER_CONDI}" == *','* && "${LOWER_CONDI}" != *'yyyy'* ]]
        then
            echo "## [${v_timestamp}] Warning: Invalid config partition column, Missing yyyy-mm-dd exp:column=YYYY-MM-DD. Force to using single column." >> ${LOG_FILE}
            par_col="$(echo ${SOURCE_CONDI} | awk -F',' '{print $1}' | tr '[:upper:]' '[:lower:]')=${dt_grp}"
        elif [[ "${LOWER_CONDI}" == *'yyyy'* ]]
        then
            par_col=$(echo ${SOURCE_CONDI} | tr '[:lower:]' '[:upper:]' | sed  "s/YYYY/${vYear}/g" | sed "s/MM/$vMonth/g" | sed "s/DD/$vDay/g" | sed "s/,/\.\*/g" | sed 's/\-/\\-/g' | tr '[:upper:]' '[:lower:]')
        else
            par_col="$(echo ${SOURCE_CONDI} | awk '{print $1}' | tr '[:upper:]' '[:lower:]')=${dt_grp}"
        fi
        
        echo "## [${v_timestamp}] Info: Partition pattern set to ${par_col}." >> ${LOG_FILE}
        HDFS_SRC_PATH=$(egrep -io -e "hdfs.*${SOURCE_TB_NM}.*${dt_grp}.* " ${v_tmp_imp_result} | tail -1)
        HDFS_SRC_PATH_WPCOL=$(egrep -io -e "hdfs.*${SOURCE_TB_NM}.*${par_col}.* " ${v_tmp_imp_result} | tail -1)
        HDFS_SRC_PATH_LST=$(egrep -io -e "hdfs.*${SOURCE_TB_NM}.*${dt_grp}.* " ${v_tmp_imp_result})
        HDFS_SRC_PATH_WPCOL_LST=$(egrep -io -e "hdfs.*${SOURCE_TB_NM}.*${par_col}.* " ${v_tmp_imp_result})
        
        if [[ -z "${HDFS_SRC_PATH}" ]]
        then
            ERROR_MESSAGE="Not found hdfs on ${DATE_DATE} of ${SOURCE_DB_NM}.${SOURCE_TB_NM} table"
            echo "## [${v_timestamp}] ${ERROR_MESSAGE}" >> ${LOG_FILE}
            echo "## [${v_timestamp}] Please check data." >> ${LOG_FILE}
            RETURN_CODE=9
        #else
        #    SRC_PATH_TMP=${HDFS_SRC_PATH}
        fi
                    
        if [[ -z "${HDFS_SRC_PATH_WPCOL}" && -n "${SOURCE_CONDI}" ]]
        then
            ERROR_MESSAGE="Not found hdfs by ${par_col}=${DATE_DATE} column of ${SOURCE_DB_NM}.${SOURCE_TB_NM} table."
            echo "## [${v_timestamp}] ${ERROR_MESSAGE}" >> ${LOG_FILE}
            echo "## [${v_timestamp}] Please check partition column." >> ${LOG_FILE}
            echo "## [${v_timestamp}] That partition column not found in ${HDFS_SRC_PATH}" >> ${LOG_FILE}
            echo "## [${v_timestamp}] See more detail ${v_tmp_imp_result}" >> ${LOG_FILE}
            echo "## [${v_timestamp}] and log ${v_tmp_pre_src_script}" >> ${LOG_FILE}
            RETURN_CODE=9
        else
            #SRC_PATH_TMP=${HDFS_SRC_PATH_WPCOL}
            rm -f ${v_tmp_imp_result} ${v_tmp_pre_src_script}
        fi

        COMBINED_SRC_PATH_TMP=$(printf "%s\n%s" "$HDFS_SRC_PATH_LST" "$HDFS_SRC_PATH_WPCOL_LST" | sort | uniq | tr '\n' ' ')
                
        if [[ -z ${COMBINED_SRC_PATH_TMP} ]]
        then
            echo "## [${v_timestamp}] Invalid partition column, Please check configuration file." | tee -a ${LOG_FILE}
            return 9
        fi
        
        # Read the lines from the COMBINED_SRC_PATH_TMP variable into an array
        echo "Func_Prep_SRC_Path_Module" | tee -a ${LOG_FILE}
        #SRC_PATH_TEMP=$(Func_Prep_SRC_Path_Module "${paths_to_copy[@]}")
        SRC_PATH_TEMP=$(Func_Prep_SRC_Path_Module $(printf "%s\n%s" "$HDFS_SRC_PATH_LST" "$HDFS_SRC_PATH_WPCOL_LST" | sort | uniq))
	    echo "SRC_PATH_TEMP=$SRC_PATH_TEMP" | tee -a ${LOG_FILE}
		SRC_PATH="${SRC_PATH_TEMP}"

        #if [[ -n "${par_col}" && -n "${SOURCE_CONDI}" && -n "${SRC_PATH_TEMP}" ]]
        #then
        #    src_tbl_nm=$(echo "${par_col}" | sed 's/\\//g' | sed 's/\*//g' | awk -F'.' '{print $NF}')
        #    SRC_PATH=$(echo "${SRC_PATH_TEMP}" |
        #    awk -v obj_tbl="$src_tbl_nm" -F'/' '{
        #        output = $1"//"$3;
        #        for (i = 4; i <= NF; i++) {
        #            output = output "/" $i;
        #            if ($i == obj_tbl) {
        #                print output;
        #                exit;
        #            }
        #        }
        #    }')
        #elif [[ -n "${dt_grp}" && -n "${SRC_PATH}" ]]
        #then
        #    src_tbl_nm=$(echo $SOURCE_TB_NM | tr '[:upper:]' '[:lower:]')
        #    SRC_PATH=$(echo "${SRC_PATH_TEMP}" |
        #    awk -v obj_tbl="$src_tbl_nm" -F'/' '{
        #        output = $1"//"$3;
        #        for (i = 4; i <= NF; i++) {
        #            output = output "/" $i;
        #            if ($i == obj_tbl) {
        #                output = output "/" $(i+1);
        #                print output;
        #                exit;
        #            }
        #        }
        #    }')
        #else
        #    echo "## [${v_timestamp}] Error: Could not setting Source HDFS path." >> ${LOG_FILE}
        #    RETURN_CODE=9
        #fi
        
        # Estimate timeout from size 
        # echo "##########################################################################################" >> ${LOG_FILE}
        # echo "## [${v_timestamp}] Matching Timeout with size      : hadoop"                               >> ${LOG_FILE}
        # grpPthstr=$(echo $SRC_PATH | sed 's/\*/\.\*/g')
        # HDFS_SIZE_LIST=$(grep "${grpPthstr}" ${LOG_FILE} | awk -F"|" '{print $(NF-6) }')
        # Func_EST_TMOUT_Module "${HDFS_SIZE_LIST}"
        #SUB_TGT_PATH=$(echo "${SRC_PATH}" | awk -F"/" '{print $NF}')
        #DEST_PATH_TMP=${DESTINATION}
        SOURCE=${SRC_PATH}
        #DESTINATION=$(echo "${DEST_PATH_TMP}/${SUB_TGT_PATH}")
    else
        echo "Cannot get partition info from table." | tee -a ${LOG_FILE}
        grep -i error ${v_tmp_imp_result} | tee -a ${LOG_FILE}
        RETURN_CODE=9
    fi
    
    rm -f ${v_tmp_pre_src_log} 
    
    return ${RETURN_CODE}
}

#*****************************************************************************************
# Function Name        : Func_DISTCP_Module
# Function Description : Transform module
# Parameter            : N/A
#*****************************************************************************************
Func_DISTCP_Module()
{
    p_src="$1"
    p_tgt="$2"
    ERROR_MESSAGE=''
    RETURN_CODE=0

    v_tmp_pre_src_script=${PATH_TEMP_DIR}/Pre_DISTCP_module_${AREA_CODE}_${SUMMARY_NAME}_${DATE_DATE}_$(date +%H%m%s).$$
    v_tmp_pre_src_log=${PATH_TEMP_DIR}/temp_DISTCP_log_${AREA_CODE}_${SUMMARY_NAME}_${DATE_DATE}_$(date +%H%m%s).$$
    
    export HADOOP_OPTS="$HADOOP_OPTS -Dcom.amazonaws.sdk.disableCertChecking=true"
    hadoop distcp \
     $S3_ACCSS_OPTION \
    -Dfs.s3a.path.style.access=true \
    -Dfs.s3a.connection.ssl.enabled=true \
    -Dfs.s3a.endpoint="$S3_ENDPOINT" \
    -Dfs.s3a.connection.request.timeout=${TIMEOUT} \
    -Dfs.s3a.connection.timeout=${TIMEOUT} \
    -Dmapreduce.map.java.opts=" -Dcom.amazonaws.sdk.disableCertChecking=true" \
    -Dfs.s3a.attempts.maximum=2 \
    -skipcrccheck \
    "$DISTCP_OPTION" \
    "$p_src" "$p_tgt" 2>&1 | tee ${v_tmp_pre_src_log} | grep -E "job_id|map|Copying"

    RETURN_CODE=$?
    if [[ ${RETURN_CODE} -ne 0 ]]
    then
    StrtERRLNO=$(egrep -in -e 'error' -e 'failed' ${v_tmp_pre_src_log} | head -1 | cut -d: -f1)
    EndERRLNO=$(awk "NR>=${StrtERRLNO}" ${v_tmp_pre_src_log} | egrep -in -e 'error' -e 'failed' -e 'TimeoutException' | tail -1 | cut -d: -f1)
    echo "StrtERRLNO=${StrtERRLNO}, EndERRLNO=${EndERRLNO}" >> ${LOG_FILE}

    ERROR_MESSAGE=$(awk "NR>=${StrtERRLNO}&&NR<=${EndERRLNO}" ${v_tmp_pre_src_log})
    cat ${v_tmp_pre_src_log} >> ${LOG_FILE}
    rm -f ${v_tmp_pre_src_log} 
    RETURN_CODE=9
    fi
    return ${RETURN_CODE}
}

#*****************************************************************************************
# Function Name        : Func_VERIFYCP_Module
# Function Description : Transform module
# Parameter            : N/A
#*****************************************************************************************
Func_CLEAR_TGT_PATH_Module()
{
    ERROR_MESSAGE=''
    RETURN_CODE=0
    TEMP_TGT_CLRPATH=${PATH_TEMP_DIR}/Clear_target_path_${AREA_CODE}_${SUMMARY_NAME}_${DATE_DATE}_$(date +%H%m%s).$$
    echo "##########################################################################################" >> ${LOG_FILE}
    echo "## [${v_timestamp}] Operation         : clear target path"                                  >> ${LOG_FILE}
    echo "## [${v_timestamp}] Execution By      : $USER"                                              >> ${LOG_FILE}
    export HADOOP_OPTS="$HADOOP_OPTS -Dcom.amazonaws.sdk.disableCertChecking=true"
    hdfs dfs \
    -Dmapreduce.map.java.opts=" -Dcom.amazonaws.sdk.disableCertChecking=true" \
     $S3_ACCSS_OPTION \
    -Dfs.s3a.path.style.access=true \
    -Dfs.s3a.connection.ssl.enabled=true \
    -Dfs.s3a.endpoint=$S3_ENDPOINT \
    -Dfs.s3a.connection.request.timeout=${TIMEOUT} \
    -Dfs.s3a.connection.timeout=${TIMEOUT} \
    -rm -R "$DESTINATION" 2>&1 | tee -a ${LOG_FILE} >> ${TEMP_TGT_CLRPATH} 

    RETURN_CODE=$?
    if [[ ${RETURN_CODE} -ne 0 ]]
    then
        StrtERRLNO=$(egrep -in -e 'error' -e 'failed' ${TEMP_TGT_CLRPATH} | head -1 | cut -d: -f1)
        EndERRLNO=$(awk "NR>${StrtERRLNO}" ${TEMP_TGT_CLRPATH} | egrep -in -e 'error' -e 'failed' -e 'TimeoutException' | tail -1 | cut -d: -f1)
        ERROR_MESSAGE="$(awk NR>=${StrtERRLNO}&&NR<=${EndERRLNO} ${TEMP_TGT_CLRPATH})"
        RETURN_CODE=9
        return 9
    else
        rm -f ${TEMP_TGT_CLRPATH}
    fi
}

#*****************************************************************************************
# Function Name        : Func_VERIFYCP_Module
# Function Description : Transform module
# Parameter            : N/A
#*****************************************************************************************
Func_VERIFYCP_Module()
{
    ERROR_MESSAGE=''
    RETURN_CODE=0

    echo "##########################################################################################" >> ${LOG_FILE}
    echo "## [${v_timestamp}] Operation         : copy verification"                                  >> ${LOG_FILE}
    echo "## [${v_timestamp}] Execution By      : $USER"                                              >> ${LOG_FILE}
    echo "## [${v_timestamp}] List Source info  : "                                                   >> ${LOG_FILE}
    TEMP_SRC_VERPATH=${PATH_TEMP_DIR}/Source_verify_${AREA_CODE}_${SUMMARY_NAME}_${DATE_DATE}_$(date +%H%m%s).$$
    hdfs dfs -ls -R ${SOURCE} >> ${TEMP_SRC_VERPATH} 2>&1
    
    RETURN_CODE=$?
    cat ${TEMP_SRC_VERPATH} >> ${LOG_FILE}
    if [[ ${RETURN_CODE} -ne 0 ]]
    then
        StrtERRLNO=$(egrep -in -e 'error' -e 'failed' ${TEMP_SRC_VERPATH} | head -1 | cut -d: -f1)
        EndERRLNO=$(awk "NR>${StrtERRLNO}" ${LOG_FILE} | egrep -in -e 'error' -e 'failed' -e 'TimeoutException' | tail -1 | cut -d: -f1)
        ERROR_MESSAGE="$(awk NR>=${StrtERRLNO}&&NR<=${EndERRLNO} ${TEMP_SRC_VERPATH})"
        RETURN_CODE=9
        rm -f ${TEMP_SRC_VERPATH}
        return ${RETURN_CODE}
    else
        # get total copy size
        hdfs_total_size=$(grep -i ${SOURCE} ${TEMP_SRC_VERPATH} | awk '{s+=$5} END {print s}')
        rm -f ${TEMP_SRC_VERPATH}
    fi
    
    echo "## [${v_timestamp}] List Target Info  : "                                                   >> ${LOG_FILE}
    TEMP_TGT_VERPATH=${PATH_TEMP_DIR}/Target_verify_${AREA_CODE}_${SUMMARY_NAME}_${DATE_DATE}_$(date +%H%m%s).$$
    export HADOOP_OPTS="$HADOOP_OPTS -Dcom.amazonaws.sdk.disableCertChecking=true"
    hdfs dfs \
    -Dmapreduce.map.java.opts=" -Dcom.amazonaws.sdk.disableCertChecking=true" \
     $S3_ACCSS_OPTION \
    -Dfs.s3a.path.style.access=true \
    -Dfs.s3a.connection.ssl.enabled=true \
    -Dfs.s3a.endpoint=$S3_ENDPOINT \
    -Dfs.s3a.connection.request.timeout=${TIMEOUT} \
    -Dfs.s3a.connection.timeout=${TIMEOUT} \
    -ls -R "$DESTINATION" >> ${TEMP_TGT_VERPATH} 2>&1

    RETURN_CODE=$?
    cat ${TEMP_TGT_VERPATH} >> ${LOG_FILE}
    if [[ ${RETURN_CODE} -ne 0 ]]
    then
        StrtERRLNO=$(egrep -in -e 'error' -e 'failed' ${TEMP_TGT_VERPATH} | head -1 | cut -d: -f1)
        EndERRLNO=$(awk "NR>${StrtERRLNO}" ${LOG_FILE} | egrep -in -e 'error' -e 'failed' -e 'TimeoutException' | tail -1 | cut -d: -f1)
        ERROR_MESSAGE="$(awk NR>=${StrtERRLNO}&&NR<=${EndERRLNO} ${TEMP_TGT_VERPATH})"
        RETURN_CODE=9
        rm -f ${TEMP_TGT_VERPATH}
        return ${RETURN_CODE}
    else
        # get total copy size
        s3_total_size=$(grep -i $DESTINATION ${TEMP_TGT_VERPATH} | awk '{s+=$5} END {print s}')
        rm -f ${TEMP_TGT_VERPATH}
    fi
    
    if [[ $s3_total_size -ne $hdfs_total_size ]]
    then
        cmp_str="Not PASS"
            ERROR_MESSAGE="Source and target verification failed, source $hdfs_total_size Byte <> target $s3_total_size Byte."
        RETURN_CODE=9
    else
        cmp_str="PASSED"
        RETURN_CODE=0
    fi
    
    echo "##########################################################################################" >> ${LOG_FILE}
    echo "## [${v_timestamp}] HDFS Source       : $SOURCE"                                               >> ${LOG_FILE}
    echo "## [${v_timestamp}] HDFS Total size   : $hdfs_total_size Byte"                                      >> ${LOG_FILE}
    echo "## [${v_timestamp}] S3 Target         : $DESTINATION"                                          >> ${LOG_FILE}
    echo "## [${v_timestamp}] S3 Total size     : $s3_total_size Byte"                                      >> ${LOG_FILE}
    echo "## [${v_timestamp}] Copy verification : $cmp_str"                                      >> ${LOG_FILE}
    echo "##########################################################################################" >> ${LOG_FILE}
    
    return ${RETURN_CODE}
}


#*****************************************************************************************
# Function Name        : Func_Func_DISTCP_Control
# Function Description : Copy control.
# Parameter            : N/A
#*****************************************************************************************
Func_DISTCP_Control()
{
    HDFS_SIZE_LIST=""
    if [[ "${SOURCE_TYPE}" == "TABLE" ]]
    then
        Func_Prepair_SRC_Table_Module
        if [[ ${RETURN_CODE} -ne 0 ]]
        then
            return ${RETURN_CODE}
        fi
    fi
    
    if [[ -z "$SOURCE" || -z "$DESTINATION" ]]
    then
        ERROR_MESSAGE="Source or Destination path are empty. Src: $SOURCE, Dest: $DESTINATION."
        return 9
    else
        if [[ ${COPY_OPTION} == 'OVERWRITE' ]]
        then
            Func_CLEAR_TGT_PATH_Module
        fi
        
        echo "##########################################################################################" >> ${LOG_FILE}
        echo "## [${v_timestamp}] Operation      : hadoop distcp"                                         >> ${LOG_FILE}
        echo "## [${v_timestamp}] Execution By   : $USER"                                                 >> ${LOG_FILE}
        echo "## [${v_timestamp}] Unix user      : `whoami`"                                              >> ${LOG_FILE}
        echo "## [${v_timestamp}] Copy Mode      : $DISTCP_OPTION"                                      >> ${LOG_FILE}
        
        for pthsrc in ${COMBINED_SRC_PATH_TMP}
        do 
            pathsrc="${pthsrc}/*"
            # Estimate timeout from size 
            echo "##########################################################################################" >> ${LOG_FILE}
            echo "## [${v_timestamp}] Matching Timeout with size      : hadoop"                               >> ${LOG_FILE}
            
            HDFS_SIZE_LIST=$(hdfs dfs -ls "$pathsrc" | awk '{print $5"B" }')
            Func_EST_TMOUT_Module "${HDFS_SIZE_LIST}"
            
            src_tbl_str=$(echo "${SOURCE_TB_NM}" | tr '[:upper:]' '[:lower:]')
            tgt_dirstr=$(echo "${pthsrc}" | sed "s/${src_tbl_str}/ /g" | awk '{print $2}')
            pathtgt=${DESTINATION}${tgt_dirstr}
            echo "## [${v_timestamp}] HDFS Source    : $pthsrc"                                               >> ${LOG_FILE}
            echo "## [${v_timestamp}] S3 Target      : $pathtgt"                                          >> ${LOG_FILE}
            # echo "## [${v_timestamp}] Vertica Login  : ${VSQL_USER}"                                          >> ${LOG_FILE}
            # echo "## [${v_timestamp}] Log File       : ${5}"                                                  >> ${LOG_FILE}
            
            Func_DISTCP_Module ${pathsrc} ${pathtgt}
            
            if [[ ${RETURN_CODE} -ne 0 ]]
            then
                return ${RETURN_CODE}
            else
                #Func_VERIFYCP_Module
                if [[ ${RETURN_CODE} -ne 0 ]]
                then
                    return ${RETURN_CODE}
                fi
            fi
        done
        echo "##########################################################################################" >> ${LOG_FILE}
    fi
    
    return ${RETURN_CODE}
}

#*****************************************************************************************
# Function Name        : Func_Transform_Job_Control
# Function Description : Transform transition control.
# Parameter            : N/A
#*****************************************************************************************
Func_Transform_Job_Control()
{
    v_module_error=''
    v_module_return=0
    v_exec_module=${START_MODULE_INDEX}

    while [[ ${v_exec_module} -lt ${NUM_OF_MODULE} ]]
    do
        v_module_error=''
        v_module_return=0

        case ${v_exec_module} in
            0) Func_DISTCP_Control ;;
        esac

        v_module_error="${ERROR_MESSAGE}"
        v_module_return="${RETURN_CODE}"

        if [[ ${v_module_return} -eq 9 ]]
        then
            break;
        fi

        v_exec_module=`expr ${v_exec_module} + 1`

        PATH_TEMP_DIR="${PATH_TEMP}/HDFS_dstcp_Jc"
    done

    PATH_TEMP_DIR="${PATH_TEMP}/HDFS_dstcp_Jc"
    ERROR_MESSAGE="${v_module_error}"
    RETURN_CODE="${v_module_return}"
    return ${v_module_return}
}

#***************************************************************************************
#  Main Program
#***************************************************************************************
Func_Set_Transform_Property
if [[ ${RETURN_CODE} -eq 9 ]]
then
    Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "N/A" "N/A" "${LOG_FILE}" "${DB_RUNNING}"
    Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
    return ${RETURN_CODE}
else
    vYear=$(echo ${DATE_DATE} | awk -F"-" '{print $1}')
    vMonth=$(echo ${DATE_DATE} | awk -F"-" '{print $2}')
    vDay=$(echo ${DATE_DATE} | awk -F"-" '{print $3}')
    SOURCE=${SOURCE_PATH}"/"${SOURCE_NAME}
    DESTINATION=${TARGET_PATH}"/"${TARGET_NAME}
    DESTINATION_LOW=$(echo "${TARGET_NAME}" | awk -F"=" '{print $2}' | tr '[:upper:]' '[:lower:]')
    if [[ "${DESTINATION_LOW}" == *'yyyy'* || "${DESTINATION_LOW}" == *'mm'* || "${DESTINATION_LOW}" == *'dd'* ]]
    then
        echo "## [${v_timestamp}] Info: Set date on taget path: ${TARGET_NAME}." | tee -a ${LOG_FILE}
        tgt_rt_part=$(echo "${DESTINATION}" | awk -F"=" '{print $1}')
        tgt_dt_part=$(echo "${DESTINATION}" | awk -F"=" '{print $2}' | tr '[:lower:]' '[:upper:]' | sed  "s/YYYY/${vYear}/g" | sed "s/MM/$vMonth/g" | sed "s/DD/$vDay/g")
        DESTINATION="${tgt_rt_part}=${tgt_dt_part}"
    fi
fi


Func_Initial_Job_Control "${AREA_CODE}" "${JOB_NAME}"
if [[ ${RETURN_CODE} -eq 9 ]]
then
    EXECUTION_ID=`echo "${RESULT_VALUE}" | cut -f1 -d','`
    if [[ "${SUMMARY_EXT}" != '' ]]
    then
        Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "${SOURCE_PATH}/${SOURCE_NAME}" "${TARGET_PATH}/${TARGET_NAME}:${SUMMARY_EXT}" "${LOG_FILE}" "${DB_RUNNING}"
    else
        Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "${SOURCE_PATH}/${SOURCE_NAME}" "${TARGET_PATH}/${TARGET_NAME}" "${LOG_FILE}" "${DB_RUNNING}"
    fi
    Func_PrintAlert_Log "F" "${ERROR_MESSAGE}"
    return ${RETURN_CODE}
else
    EXECUTION_ID=`echo "${RESULT_VALUE}" | cut -f1 -d','`
    LAST_JOB_STATUS=`echo "${RESULT_VALUE}" | cut -f2 -d','`
    TMP_LOG="${LOG_FILE}"
    LOG_FILE="${PATH_LOG}/${AREA_CODE}/${EXECUTION_ID}_${JOB_NAME}.log"

    Func_Rename_File "${TMP_LOG}" "${LOG_FILE}"
    > ${LOG_FILE}

    if [[ "${SUMMARY_EXT}" != '' ]]
    then
        Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "${SOURCE_PATH}/${SOURCE_NAME}" "${TARGET_PATH}/${TARGET_NAME}:${SUMMARY_EXT}" "${LOG_FILE}" "${DB_RUNNING}"
    else
        Func_PrintHeader_JobInfo "${JOB_NAME}" "${EXECUTION_ID}" "${SOURCE_PATH}/${SOURCE_NAME}" "${TARGET_PATH}/${TARGET_NAME}" "${LOG_FILE}" "${DB_RUNNING}"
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
    Func_Transform_Job_Control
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

echo "ERROR_MESSAGE: ${ERROR_MESSAGE}" >> ${LOG_FILE}
echo "RETURN_CODE: ${RETURN_CODE}"     >> ${LOG_FILE}
echo "JOB_STATUS: ${JOB_STATUS}"       >> ${LOG_FILE}


return ${RETURN_CODE}

