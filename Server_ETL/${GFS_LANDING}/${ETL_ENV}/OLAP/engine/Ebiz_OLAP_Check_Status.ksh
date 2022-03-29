#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Check_Status.ksh
# Description    : Check existence of status file
# Parameter      : 1. Script name
#                  2. Script parameter if available
# Create Date    : 12-FEB-2020                                                           #
# Author         : Gun Thep-injai                                                        #
# Usage          : Ebiz_OLAP_Check_Status.ksh <SCRIPT_NAME> <PERIOD_ID>                  #
##########################################################################################
script="${1}"
param="${2}"

return_code=0
project_path="${PROJECT_PATH}"

ctrl_path="${project_path}/script/control"
status_path="${project_path}/status"
temp_path="${project_path}/temp"
check_script="${ctrl_path}/${script}"
check_temp="${temp_path}/check_${script}.tmp"

if [[ "${param}" != "" ]]
then
    check_temp="${temp_path}/check_${script}_${param}.tmp"
fi

> ${check_temp}

if [[ -f ${check_script} ]]
then
    cat ${check_script} | grep '.cfg' | awk -F'#' '{print $1}' | grep 'Ebiz_OLAP_Master_Control.ksh' | awk '{print $2}' > ${check_temp}
fi

while read -r config_file
do
    return_code=0
    config_name=`echo ${config_file} | sed s/'.cfg'//g`

    if [[ "${param}" != "" ]]
    then
        status_file="${status_path}/Ebiz_OLAP_${config_name}_${param}.status"
    else
        status_file="${status_path}/Ebiz_OLAP_${config_name}.status"
    fi
    
    if [[ -f ${status_file} ]]
    then
        return_code=9
    fi
    
    if [[ ${return_code} -ne 0 ]]
    then
        break;
    fi
done < ${check_temp}

[[ -f ${check_temp} ]] && rm ${check_temp}

return ${return_code}

