#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_CheckJobs_Status.ksh                                        #
# Description    : Check existence of status file                                        #
# Parameter      : 1. Table name                                                         #
#                  2. File date                                                          #
# Create Date    : 28-AUG-2020                                                           #
# Author         : Puvadee I.                                                            #
# Usage          : Ebiz_OLAP_CheckJobs_Status.ksh <TABLE_NAME> <FILE_DATE>               #
##########################################################################################

table_name="${1}"
file_date="${2}"

return_code=0
project_path="/edge1/dtac/OLAP"

status_path="${project_path}/status"
status_file=""
line_status=""
job_return_code=0

############Check parameter table_name##############
if [ "${table_name}" != "" ]
then
    if [ "${file_date}" != "" ]
    then
        status_file="${status_path}/Ebiz_OLAP_${table_name}_${file_date}.status"
        echo '##DEBUG: status_file: ' ${status_file}
    else
        status_file="${status_path}/Ebiz_OLAP_${table_name}.status"
        echo '##DEBUG: status_file: ' ${status_file}
        file_date=`date '+%Y-%m-%d'`
        echo '##DEBUG: file_date: ' ${file_date}
    fi
    ############Check existing job status file##############
    if [ -f "${status_file}" ]
    then
        echo "tail -1 ${status_file} |sed s\/-//g |grep ${file_date} |wc -l"
        line_status=`tail -1 ${status_file} |sed s\/-//g |grep ${file_date} |wc -l`
        echo '##DEBUG: line_status: ' "${line_status}"
        if [ "${line_status}" -gt 0 ]
        then
            job_return_code=`tail -1 ${status_file} |awk -F '|' '{print $9}'`
            if [ "${job_return_code}" -eq 0 ]
            then
                echo '##DEBUG job_return_code: '${job_return_code}
                return_code=0
            else
                return_code=9
            fi
        else
            return_code=9
        fi
    fi
else
    return_code=9
    break;
fi

return ${return_code}


