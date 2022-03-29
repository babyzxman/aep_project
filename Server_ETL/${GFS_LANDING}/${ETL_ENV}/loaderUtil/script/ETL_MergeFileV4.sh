#!/bin/bash
##########################################################################################
# Script Name    : ETL_MergeFile.sh                                                      #
# Description    : Merge and splite file                                                 #
# Parameter      : 1.FILE_PATTERN, 2.INPUT_PATH, 3.OUPUT_PATH, 4.FILE_EXTENSION          #
# Create Date    : 14-FEB-2020                                                           #
# Author         : Gun Thep-injai                                                        #
# Usage          : ETL_MergeFile.sh <PARAM>                                              #
##########################################################################################

#***************************************************************************************
#  Input argument
#***************************************************************************************
if [[ "$#" -ne 6 ]]
then
   #<ERROR>|<Message>
   echo "ERROR|9 - Input parameter invalid. Usage: $0 1)FILE_PATTERN, 2)INPUT_PATH, 3)OUPUT_PATH, 4)FILE_EXTENSION, 5) Row Head, 6) Row Tailer"
   exit 9 
fi

FEED_NAME="${1}";
INPUT_PATH="${2}";
OUTPUT_PATH="${3}";
FILE_EXTENSION="${4}"; # .Z, .gz, .dat, .txt
ROW_HEAD="${5}";
ROW_TAIL="${6}";


export PATH_WORKING="/edge1/dtac/loaderUtil/working"
export PATH_BIN="/gfs_landing1/dtac/loaderUtil/bin"

export PATH_TEMP_DIR="${PATH_WORKING}/merging/tmp_${FEED_NAME}"
mkdir -p "${PATH_TEMP_DIR}"

#********************************************************************************
# Function Name : Func_Delete_File
# Description   : Delete file if exist.
# Parameter     : 1. File name
#********************************************************************************
Func_Delete_File()
{
    v_file_name="${1}"

    if [[ -f ${v_file_name} ]]
    then
        rm -f ${v_file_name}
    fi
}

#********************************************************************************
# Function Name : Func_Delete_Directory
# Description   : Delete directory if exist
# Parameter     : 1. Directory path & name
#********************************************************************************
Func_Delete_Directory()
{
    v_directory_name="${1}"

    if [[ -d ${v_directory_name} ]]
    then
        rm -r ${v_directory_name}
    fi
}
#******************************************************************************
# Function Name : Func_Delete_Header_Tailer
# Description	:
# Parameter	: 1. File name
#*****************************************************************************
Func_Delete_Header_Tailer()
{
     v_file_name="${1}"

    if [[ -f ${v_file_name} ]]
    then
    	
	tail -n +$ROW_TAIL  ${v_file_name} | head -n -$ROW_HEAD   > $PATH_TEMP_DIR/tmp.dat
        mv $PATH_TEMP_DIR/tmp.dat ${v_file_name}
	#rm -r  $PATH_TEMP_DIR/tmp.dat
        
    fi


}

#****************************************************************************************
# Function Name        : Func_Merge_File_Step
# Function Description : Merge file
#****************************************************************************************
Func_Merge_File()
{
    v_error_message=''
    v_return_code=0
    v_total_record=0

    v_file_list="${PATH_TEMP_DIR}/${FEED_NAME}_merge.lst"
    > ${v_file_list}

    v_merg_log="${PATH_TEMP_DIR}/${FEED_NAME}_merge.log"
    > ${v_merg_log}

    v_count_file="${PATH_TEMP_DIR}/${FEED_NAME}_count.lst"
    find ${INPUT_PATH} -name '*' -type f | xargs wc -l | awk '{print $2"|"$1}' |grep -v 'total' > ${v_count_file}

    v_merge_sum="${PATH_TEMP_DIR}/${FEED_NAME}_merge.sum"
    > ${v_merge_sum}
	
    v_col_pattern="${FEED_NAME}"
    v_file_date="$(date +'%Y%m%d_%H%M%S')"
    v_source_system="CBS"
    v_input_path="${INPUT_PATH}"
    v_output_path="${PATH_TEMP_DIR}"
    v_prepare_date="$(date +'%Y-%m-%d %H:%M:%S')"
    v_execuction_id="$(date +'-%Y%m%d')"
    v_max_output_file=1
    v_extention_file="${FILE_EXTENSION}"
    v_position=1

    v_cnt_input=`head ${v_count_file} | wc -l`
    if [[ ${v_cnt_input} -gt 0 ]]
    then
        while read -r v_rec_list
        do
            v_col_target_file=`echo "${v_rec_list}"   | awk -F'|' '{print $1}'`
            v_col_output_record=`echo "${v_rec_list}" | awk -F'|' '{print $2}'`

            if [[ -f ${v_col_target_file} ]]
            then
                if [[ "${v_col_output_record}" != '' ]]
                then
                    echo "${v_col_target_file}" >> ${v_file_list}
                    v_total_record=`expr ${v_col_output_record} + ${v_total_record}`
                fi
            fi
        done < ${v_count_file}

        v_tmp_file=`head -1 ${v_file_list} |awk -F'/' '{print $NF}'`
        #v_position=`head -1 ${v_file_list} |sed s/"${v_tmp_file}"//g |awk '{print length($0)}'`
	### Calculate no. of record for split files.
        if [[ ${v_total_record} -lt ${v_max_output_file} ]]
        then
            if [[ ${v_total_record} -lt 1 ]]
            then
                v_total_record=1
            fi

            v_max_rec=`expr ${v_max_output_file} / ${v_total_record} + 1`
        else
            if [[ ${v_max_output_file} -lt 1 ]]
            then
                v_max_output_file=1
            fi

            v_max_rec=`expr ${v_total_record} / ${v_max_output_file} + 1`
        fi

        if [[ ${v_max_rec} -lt 1 ]]
        then
            v_max_rec=1
        fi

	
	###Remove Header Tailer
	if [[ ( $ROW_TAIL -ne 0 ) || ( $ROW_HEAD -ne 0 ) ]]
        then	  
	   ROW_TAIL=$((ROW_TAIL+1))
	   while read -r line
	   do
	       Func_Delete_Header_Tailer $line
           done < ${v_file_list}

	fi
	####

	

	## merging file.
        ## echo "${PATH_BIN}/mergefile "${FILE_PATTERN}" "${v_file_date}" "${v_file_list}" "${v_max_rec}" "${v_max_output_file}" "${v_output_path}" "${v_merg_log}" "${v_extention_file}" "${v_position}" 2>&1 | head -1 "
    	## v_error_message=`${PATH_BIN}/mergefile "${FILE_PATTERN}" "${v_file_date}" "${v_file_list}" "${v_max_rec}" "${v_max_output_file}" "${v_output_path}" "${v_merg_log}" "${v_extention_file}" "${v_position}" 2>&1 | head -1`
        #echo "${PATH_BIN}/mergefilev2 "${FEED_NAME}" "${v_file_list}" "${OUTPUT_PATH}" "${v_merg_log}" "${v_extention_file}" "
        v_error_message=`${PATH_BIN}/mergefilev3 "${FEED_NAME}" "${v_file_list}" "${OUTPUT_PATH}" "${v_merg_log}" "${v_extention_file}" "|"  2>&1 | head -1`
        
	##v_error_message=`${PATH_BIN}/mergesplit "${FILE_PATTERN}" "${v_file_date}" "${v_file_list}" "${v_max_rec}" "${v_max_output_file}" "${v_output_path}" "${v_merg_log}" 2>&1 | head -1`
        v_return_code=$?
        if [[ ${v_return_code} -ne 0 ]]
        then
            v_return_code=9
        else
         #   while read -r v_log
          #  do
		# 1.feed_name       
		# 2.file_date       
		# 3.source_system 
		# 4.source_filename 
		# 5.target_filename 
		# 6.source_path 
		# 7.target_path 
		# 8.input_record 
		# 9.output_record 
		# 10.prepare_dttm 
		# 11.execuction_id
              #  v_col_input_file=`echo "${v_log}" | cut -f1 -d'|' | awk -F'/' '{print $NF}'`
              #  v_col_output_file=`echo "${v_log}" | cut -f2 -d'|' | awk -F'/' '{print $NF}'`
              #  v_col_input_record=`cat ${v_count_file} | grep ${v_col_input_file} | cut -f2 -d'|'`
              #  v_col_output_record=`echo "${v_log}" | cut -f3 -d'|'`
              #  echo "${v_col_pattern}|${v_file_date}|${v_source_system}|${v_col_input_file}|${INPUT_PATH}|${OUTPUT_PATH}|${v_col_input_record}|${v_col_output_record}|${v_prepare_date}|${v_execuction_id}" >> ${v_merge_sum}

          #  done < ${v_merg_log}

            v_error_message=''
            v_return_code=0
        fi
    fi

   # v_target_file_dat=`head -1 ${v_merg_log} | cut -f2 -d'|'`
   # v_target_file_sum=`echo ${v_target_file_dat} | sed s/.dat$/.sum/g | awk -F'/' '{print $NF}'`

    #mv ${v_target_file_dat} ${OUTPUT_PATH}
    #mv ${v_merge_sum} ${OUTPUT_PATH}/${v_target_file_sum}

    while read -r line
    do
        fname=`echo $line | awk -F'|' '{print $1'}`
        rm $fname
    done < ${v_count_file}

    Func_Delete_File ${v_file_list}
    Func_Delete_File ${v_merg_log}
    Func_Delete_File ${v_count_file}

    #Func_Delete_File ${v_merge_sum}
    ##! Func_Delete_Directory ${PATH_TEMP_DIR}

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#***************************************************************************************
#  Main Program
#***************************************************************************************
Func_Merge_File
if [[ $? -ne 0 ]]
then
   echo "ERROR|${RETURN_CODE} - ${ERROR_MESSAGE}"
   exit ${RETURN_CODE} 
else
   echo "OK|0 - Merging file success."
   exit 0
fi

