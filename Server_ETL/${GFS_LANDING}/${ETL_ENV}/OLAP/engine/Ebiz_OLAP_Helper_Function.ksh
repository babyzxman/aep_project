#Ebiz_OLAP_Helper_Function.ksh
#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Helper_Function.ksh                                         #
# Description    : Common function collection                                            #
# Parameter      : N/A                                                                   #
# Version        : Version 1.0                                                           #
# Create Date    : 12-FEB-2020                                                           #
# Author         : Gun Thep-injai                                                        #
# Usage          : N/A                                                                   #
##########################################################################################

#*****************************************************************************************
# Initial variable
#*****************************************************************************************
export RESULT_VALUE=''

#********************************************************************************
# Function Name : Func_Create_File
# Description   : Create the file if not exist.
# Parameter     : 1. File name
#********************************************************************************
Func_Create_File()
{
    v_file_name="${1}"

    if [[ "${v_file_name}" != "" ]]
    then
        if ! [[ -f ${v_file_name} ]]
        then
            > ${v_file_name}
        fi
    fi
}

#********************************************************************************
# Function Name : Func_HDFS_Delete_Path
# Description   : Delete on HDFS path if exist.
# Parameter     : 1. File name (full path)
#********************************************************************************
Func_HDFS_Delete_Path()
{
    v_path_name="${1}"

    #Clear temporary path in hadoop.
    hadoop fs -test -d ${v_path_name}
    v_path_exists=$?
    if [[ ${v_path_exists} -eq 0 ]]
    then
      hadoop fs -rm -R -skipTrash ${v_path_name}
    fi
    Func_Write_Log_Message "## $(date +'[%Y-%m-%d %H:%M:%S]') Delete hdfs path : ${v_path_name} success."
}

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
# Function Name : Func_Move_File
# Description   : Move file to target.
# Parameter     : 1. File name
#                 2. Target directory
#********************************************************************************
Func_Move_File()
{
    v_file_name="${1}"
    v_target_dir="${2}"

    if [[ -f ${v_file_name} ]]
    then
        Func_Create_Directory "${v_target_dir}"
        mv ${v_file_name} ${v_target_dir}
    fi
}


#********************************************************************************
# Function Name : Func_Move_File
# Description   : Move file to target.
# Parameter     : 1. File name
#                 2. Target file name
#********************************************************************************
Func_Rename_File()
{
    v_file_name="${1}"
    v_target_name="${2}"

    if [[ -f ${v_file_name} ]]
    then
        mv ${v_file_name} ${v_target_name}
    fi
}

#********************************************************************************
# Function Name : Func_Create_Directory
# Description   : Create directory if not exist.
# Parameter     : 1. Directory path & name
#********************************************************************************
Func_Create_Directory()
{
    v_directory_name="${1}"

    if [[ "${v_directory_name}" != "" ]]
    then
        if ! [ -d ${v_directory_name} ] && ! [ -f ${v_directory_name} ]
        then
            mkdir -p ${v_directory_name}
        fi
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

#********************************************************************************
# Function Name : Func_File_List
# Description   : print out file name and path
#                 **shell command "ls" has problem with parameter with absolute file path
#                   for directory containing many thousand of file.
# Parameter     : 1. File path
#                 2. Search pattern
#********************************************************************************
Func_File_List()
{
    vPath="${1}"
    vPttn="${2}"

    wPath=`pwd`
    for sPath in `ls -1d ${vPath}`
    do
        if [[ "${sPath}" != '' ]]
        then
            cd ${sPath}
            if [[ "${vPttn}" == "" ]]
            then
                ls -l 2>/dev/null | grep ^'-' | awk '{print fpath"/"$NF}' fpath=${sPath}
            else
                ls -ld ${vPttn} 2>/dev/null | grep ^'-' | awk '{print fpath"/"$NF}' fpath=${sPath}
            fi
        fi
    done
    cd ${wPath}
}

#********************************************************************************
# Function Name : Func_Write_Log_Header
# Description   : Write the log header message.
# Parameter     : 1. Header message.
#********************************************************************************
Func_Write_Log_Header()
{
    echo "" >> ${LOG_FILE}
    echo "%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Log header %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%" >> ${LOG_FILE}
    echo "%% [$(date +'%Y-%m-%d %H:%M:%S')]: ${1}"                                                    >> ${LOG_FILE}
    echo "%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%" >> ${LOG_FILE}
}

#********************************************************************************
# Function Name : Func_Write_Log_Message
# Description   : Write the log message.
# Parameter     : 1. Message.
#********************************************************************************
Func_Write_Log_Message()
{
    echo " ${1}" >> ${LOG_FILE}
}

#********************************************************************************
# Function Name : Func_PrintLog_Message
# Description   : Print the message box.
# Parameter     : 1. Message Text
#                 2. Addition Information
#********************************************************************************
Func_PrintLog_Message()
{
    v_message="${1}"
    v_desc="${2}"
    v_timestamp="$(date +'%Y-%m-%d %H:%M:%S')"

    echo ""
    echo "%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%"
    echo "%% [${v_timestamp}]: ${v_message}"
    echo "%% [${v_timestamp}]: ${v_desc}"
    echo "%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%"
    echo ""
}

#********************************************************************************
# Function Name : Func_Grep_Error_Log
# Description   : Get an error massage from the log file
# Parameter     : 1. Log file.
#********************************************************************************
Func_Grep_Error_Log()
{
    v_log_file_name="${1}"
    v_error_message=''
    v_return_code=0
    v_error_count=0

    if [[ -f ${v_log_file_name} ]]
    then
        v_error_message="`tail -1000 ${1} | sed s/'\\\'//g |grep -v 'Error Count' |grep -e 'Error' -e ^'ERROR ' -e 'ROLLBACK ' -e ^'ERROR: ' | tail -1 | sed s/'ERROR '// | sed s/'ROLLBACK '// |sed s/'ERROR: '//`" 
        v_error_count="`tail -1000 ${1}   | sed s/'\\\'//g |grep -v 'Error Count' |grep -e 'Error' -e ^'ERROR ' -e 'ROLLBACK ' -e ^'ERROR: ' | wc -l`"
        
        ##! v_error_message="`tail -1000 ${1} | sed s/'\\\'//g |grep -e 'Error' -e ^'ERROR ' -e 'ROLLBACK ' -e 'ERROR: ' -e 'No matching relations found' -e 'Did not find any relation.' -e 'Invalid' -e 'Could not execute command:' | tail -1 | sed s/'ERROR '// | sed s/'ROLLBACK '// |sed s/'ERROR: '//`" 
        ##! v_error_count="`tail -1000 ${1} | sed s/'\\\'//g |grep -e 'Error' -e ^'ERROR ' -e 'ROLLBACK ' -e 'ERROR: ' -e 'No matching relations found' -e 'Did not find any relation.' -e 'Invalid' -e 'Could not execute command:' | wc -l`"

        if [[ ( "${v_error_message}" != "" ) && ( ${v_error_count} -gt 0 ) ]]
        then
            v_return_code=9
        else
            v_error_message="`tail -10 ${1} | sed s/'\\\'//g | grep -e 'WARNING:  terminating connection' -e 'connection to server was lost' -e 'could not connect to server' | sed s/'WARNING:  '//`"
            v_error_count="`tail -10 ${1}   | sed s/'\\\'//g | grep -e 'WARNING:  terminating connection' -e 'connection to server was lost' -e 'could not connect to server' | wc -l`"

            if [[ ( ${v_error_message} != "" ) && ( ${v_error_count} -gt 0 ) ]]
            then
                if [[ "${v_error_message}" == "connection to server was lost" ]]
                then
                    v_error_desc="`tail -10 ${1} | sed s/'\\\'//g | grep -e 'ERROR:  ' -e 'FATAL:  ' -e 'fatal: ' | tail -1 | sed s/'ERROR:  '// | sed s/'FATAL:  '//`"
                    if [[ "${v_error_desc}" != "" ]]
                    then
                        v_error_message="${v_error_desc}"
                    fi
                fi

                v_return_code=9
            fi
        fi

        if [[ ${v_return_code} -eq 9 ]]
        then
            v_error_count="`tail -3 ${1} | grep -e 'system is reconnected in read-write mode' | wc -l`"

            if [[ ${v_error_count} -gt 0 ]]
            then
                v_effect_row="`tail -3 ${1} | grep -e 'INSERT ' -e 'UPDATE ' -e 'DELETE ' | grep -v ';' | grep -v 'FROM' | tail -1 | awk -F' ' '{print $NF}'`"

                if [[ "${v_effect_row}" != "" ]]
                then
                    v_return_code=5
                fi
            fi
        fi
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#********************************************************************************
# Function Name        : Func_PrintHeader_JobInfo
# Function Description : Print job log header.
# Parameter            : 1. Job name.
#                        2. Execution id.
#                        3. Target.
#                        4. Log file.
#********************************************************************************
Func_PrintHeader_JobInfo()
{
    v_timestamp="$(date +'%Y-%m-%d %H:%M:%S')"

    if [[ "${6}" == 'IMPALA' ]]
    then
        echo "##########################################################################################"
        echo "## [${v_timestamp}] Job Name       : ${1}"
        echo "## [${v_timestamp}] Execution ID   : ${2}"
        echo "## [${v_timestamp}] Source         : ${3}"
        echo "## [${v_timestamp}] Target         : ${4}"
        echo "## [${v_timestamp}] Impala Host    : ${IMP_HOST}"
        echo "## [${v_timestamp}] Impala Login   : ${IMP_USER}"
        echo "## [${v_timestamp}] Unix user      : `whoami`"
        echo "## [${v_timestamp}] Log File       : ${5}"
        echo "##########################################################################################"
    elif [[ "${6}" == 'DATA_TRANSFER' ]]
    then
        echo "##########################################################################################"
        echo "## [${v_timestamp}] Job Name       : ${1}"
        echo "## [${v_timestamp}] Execution ID   : ${2}"
        echo "## [${v_timestamp}] Source         : ${3}"
        echo "## [${v_timestamp}] Target         : ${4}"
        echo "## [${v_timestamp}] Database       : ${VSQL_DATABASE}"
        echo "## [${v_timestamp}] Vertica Login  : ${VSQL_USER}"
        echo "## [${v_timestamp}] Impala Host    : ${IMP_HOST}"
        echo "## [${v_timestamp}] Impala Login   : ${IMP_USER}"
        echo "## [${v_timestamp}] User name      : `whoami`"
        echo "## [${v_timestamp}] Log File       : ${5}"
        echo "##########################################################################################"
    else
        echo "##########################################################################################"
        echo "## [${v_timestamp}] Job Name       : ${1}"
        echo "## [${v_timestamp}] Execution ID   : ${2}"
        echo "## [${v_timestamp}] Source         : ${3}"
        echo "## [${v_timestamp}] Target         : ${4}"
        echo "## [${v_timestamp}] Database       : ${VSQL_DATABASE}"
        echo "## [${v_timestamp}] Vertica Login  : ${VSQL_USER}"
        echo "## [${v_timestamp}] Unix user      : `whoami`"
        echo "## [${v_timestamp}] Log File       : ${5}"
        echo "##########################################################################################"
    fi
}

#********************************************************************************
# Function Name        : Func_PrintHeader_ModuleInfo
# Function Description : Print module log header.
# Parameter            : 1. Execution ID.
#                        2. Module name.
#                        3. Target name.
#********************************************************************************
Func_PrintHeader_ModuleInfo()
{
    v_timestamp="$(date +'%Y-%m-%d %H:%M:%S')"
    echo "##########################################################################################"
    echo "## [${v_timestamp}] Module Name    : ${2}"
    echo "## [${v_timestamp}] Target Name    : ${3}"
    echo "## [${v_timestamp}] Execution ID   : ${1}"
}

#********************************************************************************
# Function Name     : Func_PrintStep_Startup
# Description       : Print module step startup log.
# Parameter         : 1. Module step
#********************************************************************************
Func_PrintStep_Startup()
{
    v_timestamp="$(date +'%Y-%m-%d %H:%M:%S')"
    echo "## [${v_timestamp}] -------------------------------------------------------"
    echo "## [${v_timestamp}] Module step    : ${1}"
    echo "## [${v_timestamp}] Operation      : Running..."
}

#********************************************************************************
# Function Name     : Func_PrintAlert_Log
# Description       : Print alert message log
# Parameter         : 1. Status.
#                     2. Message.
#********************************************************************************
Func_PrintAlert_Log()
{
    v_alert_status="${1}"
    v_alert_message="${2}"

    v_timestamp="$(date +'%Y-%m-%d %H:%M:%S')"
    case ${v_alert_status} in
        "F") echo "## [${v_timestamp}] Error          : ${v_alert_message}" ;;
        "W") echo "## [${v_timestamp}] Warning        : ${v_alert_message}" ;;
        "N") echo "## [${v_timestamp}] Notice         : ${v_alert_message}" ;;
    esac
}

#********************************************************************************
# Function Name        : Func_PrintInfo_Failure_Step
# Function Description : Print last failure step infomation.
# Parameter            : 1. Execution id.
#                        2. Job name.
#                        3. Module name.
#                        4. Module step.
#********************************************************************************
Func_PrintInfo_Failure_Step()
{
    v_timestamp="$(date +'%Y-%m-%d %H:%M:%S')"
    echo "## ---------------------------------------------------------------------------------------"
    echo "## [${v_timestamp}] NOTICE! Last failure step found, The failure step is going to restart."
    echo "## [${v_timestamp}] Execution id   : ${1}"
    echo "## [${v_timestamp}] Job Name       : ${2}"
    echo "## [${v_timestamp}] Module Name    : ${3}"
    echo "## [${v_timestamp}] Module Step    : ${4}"
}

#********************************************************************************
# Function Name     : Func_PrintLog_End_Step
# Description       : Display end step.
# Parameter         : 1. STATUS_CODE.
#********************************************************************************
Func_PrintLog_End_Step()
{
    v_status_code="${1}"
    v_status_desc=""

    case ${v_status_code} in
        "I") v_status_desc='Information' ;;
        "W") v_status_desc='Warning'     ;;
        "C") v_status_desc='Complete'    ;;
        "F") v_status_desc='Fail'        ;;
    esac

    v_timestamp="$(date +'%Y-%m-%d %H:%M:%S')"
    echo "## [${v_timestamp}] Status code    : ${v_status_code}-${v_status_desc}"
}

#********************************************************************************
# Function Name : Func_Last_Day
# Description   : Print out the last day number
# Parameter     : 1. Month_ID (format 'YYYYMM')
#********************************************************************************
Func_Last_Day()
{
    v_month_id="${1}"
    v_year=`echo "${v_month_id}" | cut -c1-4`
    v_month=`echo "${v_month_id}" | cut -c5-6`

    v_last_day='00'
    case "${v_month}" in
        01|03|05|07|08|10|12) v_last_day='31' ;;
                 04|06|09|11) v_last_day='30' ;;
                          02) v_last_day='28' ;;
    esac

    if [[ "${v_month}" == '02' ]]
    then
        if [[ `expr ${v_year} % 4` -eq 0 ]]
        then
            v_last_day='29'
        fi
    fi

    echo "${v_last_day}"
}

#********************************************************************************
# Function Name : Func_Prev_Month
# Description   : Print out the previous month_id
# Parameter     : 1. Month_ID (format 'YYYYMM')
#********************************************************************************
Func_Prev_Month()
{
    v_month_id="${1}"
    v_year=`echo "${v_month_id}" | cut -c1-4`
    v_month=`echo "${v_month_id}" | cut -c5-6`

    v_pyear=''
    v_pmonth=''

    if [[ ${v_month} == '01' ]]
    then
        v_pyear=`expr ${v_year} - 1`
        v_pmonth=12
    else
        v_pyear=${v_year}
        v_pmonth=`expr ${v_month} - 1`

        if [[ ${v_pmonth} -lt 10 ]]
        then
            v_pmonth="0${v_pmonth}"
        fi
    fi

    echo "${v_pyear}${v_pmonth}"
}

#********************************************************************************
# Function Name : Func_Next_Month
# Description   : Print out the next month_id
# Parameter     : 1. Month_ID (format 'YYYYMM')
#********************************************************************************
Func_Next_Month()
{
    v_month_id="${1}"
    v_year=`echo "${v_month_id}" | cut -c1-4`
    v_month=`echo "${v_month_id}" | cut -c5-6`

    v_nyear=''
    v_nmonth=''

    if [[ ${v_month} == '12' ]]
    then
        v_nyear=`expr ${v_year} + 1`
        v_nmonth='01'
    else
        v_nyear=${v_year}
        v_nmonth=`expr ${v_month} + 1`

        if [[ ${v_nmonth} -lt 10 ]]
        then
            v_nmonth="0${v_nmonth}"
        fi
    fi

    echo "${v_nyear}${v_nmonth}"
}


#********************************************************************************
# Function Name : Func_Prev_Day
# Description   : Print out the previous day_id
# Parameter     : 1. Date_ID (format 'YYYYMMDD')
#********************************************************************************
Func_Prev_Day()
{
    v_date_id="${1}"
    v_year=`echo "${v_date_id}" | cut -c1-4`
    v_month=`echo "${v_date_id}" | cut -c5-6`
    v_day=`echo "${v_date_id}" | cut -c7-8`

    v_pyear=''
    v_pmonth=''
    v_pday=''

    if [[ "${v_day}" == '01' ]]
    then
        v_pmonth_id=`Func_Prev_Month "${v_year}${v_month}"`

        v_pyear=`echo "${v_pmonth_id}" | cut -c1-4`
        v_pmonth=`echo "${v_pmonth_id}" | cut -c5-6`
        v_pday=`Func_Last_Day "${v_pmonth_id}"`
    else
        v_pyear="${v_year}"
        v_pmonth="${v_month}"
        v_pday=`expr ${v_day} - 1`

        if [[ ${v_pday} -lt 10 ]]
        then
            v_pday="0${v_pday}"
        fi
    fi

    echo "${v_pyear}${v_pmonth}${v_pday}"
}


#********************************************************************************
# Function Name : Func_Next_Day
# Description   : Print out the next day_id
# Parameter     : 1. Date_ID (format 'YYYYMMDD')
#********************************************************************************
Func_Next_Day()
{
    v_date_id="${1}"
    v_year=`echo "${v_date_id}" | cut -c1-4`
    v_month=`echo "${v_date_id}" | cut -c5-6`
    v_day=`echo "${v_date_id}" | cut -c7-8`

    v_lday=`Func_Last_Day "${v_year}${v_month}"`

    v_nyear=''
    v_nmonth=''
    v_nday=''

    if [[ "${v_day}" == "${v_lday}" ]]
    then
        v_nmonth_id=`Func_Next_Month "${v_year}${v_month}"`

        v_nyear=`echo "${v_nmonth_id}" | cut -c1-4`
        v_nmonth=`echo "${v_nmonth_id}" | cut -c5-6`
        v_nday='01'
    else
        v_nyear="${v_year}"
        v_nmonth="${v_month}"
        v_nday=`expr ${v_day} + 1`

        if [[ ${v_nday} -lt 10 ]]
        then
            v_nday="0${v_nday}"
        fi
    fi

    echo "${v_nyear}${v_nmonth}${v_nday}"
}


#********************************************************************************
# Function Name : Func_Validate_MonthID
# Description   : Validate MonthID
# Parameter     : 1. Date 'YYYYMM'
#********************************************************************************
Func_Validate_MonthID()
{
    ##echo "OAT: Enter Func_Validate_MonthID() ${1}"
    v_monthid=$( echo ${1} |cut -c1-6 )
    v_return_code=0
    v_error_message=''

    #OAT#if [[ "${#v_monthid}" -ne 6 ]]
    #OAT#then
    #OAT#    echo "OAT:#v_monthid -ne 6"
    #OAT#    #input month_id value is invalid
    #OAT#    v_return_code=1
    #OAT#else
    #OAT#    v_year=`echo "${v_monthid}" | cut -c1-4`
    #OAT#    v_year1=`echo "${v_year}" | cut -c1-2`
    #OAT#    v_year2=`echo "${v_year}" | cut -c3-4`
    #OAT#
    #OAT#    v_month=`echo "${v_monthid}" | cut -c5-6`
    #OAT#    if [[ "${v_year1}" != "20" ]]
    #OAT#    then
    #OAT#        #input year value is invalid
    #OAT#        echo "OAT: v_year1 != 20"
    #OAT#        v_return_code=2
    #OAT#    else
    #OAT#        v_check=`echo "${v_year2}" | grep [0,1][0-9]`
    #OAT#        if [[ "${v_check}" != "${v_year2}" ]]
    #OAT#        then
    #OAT#            #input year value is invalid
    #OAT#            v_return_code=3
    #OAT#        else
    #OAT#            v_check='-'
    #OAT#            case "${v_month}" in
    #OAT#                01|02|03|04|05|06|07|08|09|10|11|12) v_check="${v_month}" ;;
    #OAT#                                                  *) v_check='-' ;;
    #OAT#            esac
    #OAT#
    #OAT#            if [[ "${v_check}" != "${v_month}" ]]
    #OAT#            then
    #OAT#                #input month value is invalid
    #OAT#                #OAT#v_return_code=3
    #OAT#                v_return_code=4
    #OAT#            fi
    #OAT#        fi
    #OAT#    fi
    #OAT#fi
    test_date=$(date -d "${v_monthid}01" )
    v_return_code=$?
    if [[ ${v_return_code} -gt 0 ]]
    then
        v_error_message="error(${v_return_code}) - Invalid Month ID, Input value: ${v_monthid}"
        v_return_code=9
    fi
    #echo "OAT: END Func_Validate_MonthID() ${1}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}
#********************************************************************************
# Function Name : Func_Validate_DateID
# Description   : Validate DateID
# Parameter     : 1. Date 'YYYYMMDD'
#********************************************************************************
Func_Validate_DateID()
{
    ##echo "OAT: Enter Func_Validate_DateID() ${1}"
    v_date="${1}"
    v_return_code=0
    v_error_message=''

    #OAT#if [[ "${#v_date}" -ne 8 ]]
    #OAT#then
    #OAT#    #input date value is invalid
    #OAT#    v_return_code=1
    #OAT#else
    #OAT#    v_year=`echo "${v_date}" | cut -c1-4`
    #OAT#    v_year1=`echo "${v_year}" | cut -c1-2`
    #OAT#    v_year2=`echo "${v_year}" | cut -c3-4`
    #OAT#
    #OAT#    v_month=`echo "${v_date}" | cut -c5-6`
    #OAT#    v_day=`echo "${v_date}" | cut -c7-8`
    #OAT#    v_day_int=$( expr ${v_day} + 0 ); # change text to number.
    #OAT#
    #OAT#    if [[ "${v_year1}" != "20" ]]
    #OAT#    then
    #OAT#        #input year value is invalid
    #OAT#        v_return_code=2
    #OAT#    else
    #OAT#        v_check=`echo "${v_year2}" | grep [0-2][0-9]`
    #OAT#        if [[ "${v_check}" != "${v_year2}" ]]
    #OAT#        then
    #OAT#            #input year value is invalid
    #OAT#            v_return_code=3
    #OAT#        else
    #OAT#            v_lday=`Func_Last_Day "${v_year}${v_month}"`
    #OAT#            if [[ "${v_lday}" == "00" ]]
    #OAT#            then
    #OAT#                #input month value is invalid
    #OAT#                v_return_code=3
    #OAT#            else
    #OAT#                v_check=`echo "${v_day}" | grep [0-3][0-9]`
    #OAT#                if [[ "${v_check}" != "${v_day}" ]]
    #OAT#                then
    #OAT#                    #input day value is invalid
    #OAT#                    v_return_code=4
    #OAT#                else
    #OAT#                    v_day=$(echo `expr ${v_day} + 0`)
    #OAT#                    if [[ ( ${v_day_int} -lt 1 ) || ( ${v_day_int} -gt ${v_lday} ) ]]
    #OAT#                    then
    #OAT#                        #input day value is invalid
    #OAT#                        v_return_code=5
    #OAT#                    fi
    #OAT#                fi
    #OAT#            fi
    #OAT#        fi
    #OAT#    fi
    #OAT#fi
    ##! echo "test_date=$(date -d ${v_date})"
    test_date=$(date -d "${v_date}" 2>/dev/null)
    v_return_code=$?

    if [[ ${v_return_code} -gt 0 ]]
    then
        v_error_message="error(${v_return_code}) - Invalid Date ID, Input value:${v_date}"
        v_return_code=9
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}


#********************************************************************************
# Function Name : Func_Update_PDate_List
# Description   : Update date variable list
# Parameter     : DATE_ID (format 'YYYYMMDD')
#********************************************************************************
Func_Update_PDate_List()
{
    v_date_id="${1}"
    v_error_message=''
    v_return_code=0

    unset PREV_DATE_ID
    unset PREV_DATE_DAY
    unset PREV_DATE_MONTH
    unset PREV_DATE_YEAR
    unset PREV_DATE_DATE

    v_pdate_id="${v_date_id}"
    v_max_pdate=90
    v_cur_pdate=0

    while [[ ${v_cur_pdate} -le ${v_max_pdate} ]]
    do
        PREV_DATE_ID[${v_cur_pdate}]="${v_pdate_id}"
        PREV_DATE_YEAR[${v_cur_pdate}]=`echo "${PREV_DATE_ID[${v_cur_pdate}]}" | cut -c1-4`
        PREV_DATE_MONTH[${v_cur_pdate}]=`echo "${PREV_DATE_ID[${v_cur_pdate}]}" | cut -c5-6`
        PREV_DATE_DAY[${v_cur_pdate}]=`echo "${PREV_DATE_ID[${v_cur_pdate}]}" | cut -c7-8`
        PREV_DATE_DATE[${v_cur_pdate}]="${PREV_DATE_YEAR[${v_cur_pdate}]}-${PREV_DATE_MONTH[${v_cur_pdate}]}-${PREV_DATE_DAY[${v_cur_pdate}]}"

        v_pdate_id=`Func_Prev_Day ${v_pdate_id}`
        v_cur_pdate=`expr ${v_cur_pdate} + 1`
    done
}


#********************************************************************************
# Function Name : Func_Update_NDate_List
# Description   : Update date variable list
# Parameter     : DATE_ID (format 'YYYYMMDD')
#********************************************************************************
Func_Update_NDate_List()
{
    v_date_id="${1}"
    v_error_message=''
    v_return_code=0

    unset NEXT_DATE_ID
    unset NEXT_DATE_DAY
    unset NEXT_DATE_MONTH
    unset NEXT_DATE_YEAR
    unset NEXT_DATE_DATE

    v_ndate_id="${v_date_id}"
    v_max_ndate=90
    v_cur_ndate=0

    while [[ ${v_cur_ndate} -le ${v_max_ndate} ]]
    do
        NEXT_DATE_ID[${v_cur_ndate}]="${v_ndate_id}"
        NEXT_DATE_YEAR[${v_cur_ndate}]=`echo "${NEXT_DATE_ID[${v_cur_ndate}]}" | cut -c1-4`
        NEXT_DATE_MONTH[${v_cur_ndate}]=`echo "${NEXT_DATE_ID[${v_cur_ndate}]}" | cut -c5-6`
        NEXT_DATE_DAY[${v_cur_ndate}]=`echo "${NEXT_DATE_ID[${v_cur_ndate}]}" | cut -c7-8`
        NEXT_DATE_DATE[${v_cur_ndate}]="${NEXT_DATE_YEAR[${v_cur_ndate}]}-${NEXT_DATE_MONTH[${v_cur_ndate}]}-${NEXT_DATE_DAY[${v_cur_ndate}]}"

        v_ndate_id=`Func_Next_Day ${v_ndate_id}`
        v_cur_ndate=`expr ${v_cur_ndate} + 1`
    done
}

#********************************************************************************
# Function Name : Func_Bill_Cycle
# Description   : Print out the Bill_Cycle number.
# Parameter     : 1. BUSINESS_DATE (format 'YYYYMMDD')
#********************************************************************************
Func_Bill_Cycle()
{
  v_date_id="${1}"
  
  unset BC_CYCLE_NO

  case `echo ${v_date_id} | cut -c7-8` in
    "04" ) BC_CYCLE_NO=1 ;;
    "08" ) BC_CYCLE_NO=2 ;;
    "12" ) BC_CYCLE_NO=3 ;;
    "16" ) BC_CYCLE_NO=4 ;;
    "20" ) BC_CYCLE_NO=5 ;;
    "24" ) BC_CYCLE_NO=6 ;;
    "28" ) BC_CYCLE_NO=7 ;;
       * ) BC_CYCLE_NO=0 ;;
  esac
}

#********************************************************************************
# Function Name : Func_Update_PMonth_List
# Description   : Update date variable list
# Parameter     : MONTH_ID (format 'YYYYMM')
#********************************************************************************
Func_Update_PMonth_List()
{
    v_month_id=`echo ${1} | cut -c1-6`
    v_error_message=''
    v_return_code=0

    unset PREV_MTH_ID
    unset PREV_MONTH_ID
    unset PREV_MONTH_YEAR
    unset PREV_MONTH_MONTH
    unset PREV_MONTH_LDAY
    unset PREV_MONTH_LDATE

    v_pmonth_id="${v_month_id}"
    v_max_pmonth=12
    v_cur_pmonth=0

    while [[ ${v_cur_pmonth} -le ${v_max_pmonth} ]]
    do
        PREV_MONTH_ID[${v_cur_pmonth}]="${v_pmonth_id}"
        PREV_MONTH_YEAR[${v_cur_pmonth}]=`echo "${PREV_MONTH_ID[${v_cur_pmonth}]}" | cut -c1-4`
        PREV_MONTH_MONTH[${v_cur_pmonth}]=`echo "${PREV_MONTH_ID[${v_cur_pmonth}]}" | cut -c5-6`
        PREV_MONTH_LDAY[${v_cur_pmonth}]=`Func_Last_Day "${PREV_MONTH_YEAR[${v_cur_pmonth}]}${PREV_MONTH_MONTH[${v_cur_pmonth}]}"`
        PREV_MONTH_LDATE[${v_cur_pmonth}]="${PREV_MONTH_YEAR[${v_cur_pmonth}]}-${PREV_MONTH_MONTH[${v_cur_pmonth}]}-${PREV_MONTH_LDAY[${v_cur_pmonth}]}"
        PREV_MONTH_FDATE[${v_cur_pmonth}]="${PREV_MONTH_YEAR[${v_cur_pmonth}]}-${PREV_MONTH_MONTH[${v_cur_pmonth}]}-01"

        PREV_MTH_ID[${v_cur_pmonth}]=`expr "${PREV_MONTH_YEAR[${v_cur_pmonth}]}" '-' '1900'`
        PREV_MTH_ID[${v_cur_pmonth}]=`expr "${PREV_MTH_ID[${v_cur_pmonth}]}" '*' '12'`
        PREV_MTH_ID[${v_cur_pmonth}]=`expr "${PREV_MTH_ID[${v_cur_pmonth}]}" '+' "${PREV_MONTH_MONTH[${v_cur_pmonth}]}"`

        BC_PREV_MTH_YEAR[${v_cur_pmonth}]=`expr "${PREV_MONTH_YEAR[${v_cur_pmonth}]}" '+' '543'`
        BC_PREV_MTH_ID[${v_cur_pmonth}]=`echo "${BC_PREV_MTH_YEAR[${v_cur_pmonth}]}${PREV_MONTH_MONTH[${v_cur_pmonth}]}" | cut -c3-6`

        v_pmonth_id=`Func_Prev_Month ${v_pmonth_id}`
        v_cur_pmonth=`expr ${v_cur_pmonth} + 1`
    done
}


#********************************************************************************
# Function Name : Func_Update_NMonth_List
# Description   : Update date variable list
# Parameter     : MONTH_ID (format 'YYYYMM')
#********************************************************************************
Func_Update_NMonth_List()
{
    v_month_id=`echo ${1} | cut -c1-6`
    v_error_message=''
    v_return_code=0

    unset NEXT_MTH_ID
    unset NEXT_MONTH_ID
    unset NEXT_MONTH_YEAR
    unset NEXT_MONTH_MONTH
    unset NEXT_MONTH_LDAY
    unset NEXT_MONTH_LDATE

    v_nmonth_id="${v_month_id}"
    v_max_nmonth=12
    v_cur_nmonth=0

    while [[ ${v_cur_nmonth} -le ${v_max_nmonth} ]]
    do
        NEXT_MONTH_ID[${v_cur_nmonth}]="${v_nmonth_id}"
        NEXT_MONTH_YEAR[${v_cur_nmonth}]=`echo "${NEXT_MONTH_ID[${v_cur_nmonth}]}" | cut -c1-4`
        NEXT_MONTH_MONTH[${v_cur_nmonth}]=`echo "${NEXT_MONTH_ID[${v_cur_nmonth}]}" | cut -c5-6`
        NEXT_MONTH_LDAY[${v_cur_nmonth}]=`Func_Last_Day "${NEXT_MONTH_YEAR[${v_cur_nmonth}]}${NEXT_MONTH_MONTH[${v_cur_nmonth}]}"`
        NEXT_MONTH_LDATE[${v_cur_nmonth}]="${NEXT_MONTH_YEAR[${v_cur_nmonth}]}-${NEXT_MONTH_MONTH[${v_cur_nmonth}]}-${NEXT_MONTH_LDAY[${v_cur_nmonth}]}"
        NEXT_MONTH_FDATE[${v_cur_nmonth}]="${NEXT_MONTH_YEAR[${v_cur_nmonth}]}-${NEXT_MONTH_MONTH[${v_cur_nmonth}]}-01"

        NEXT_MTH_ID[${v_cur_nmonth}]=`expr "${NEXT_MONTH_YEAR[${v_cur_nmonth}]}" '-' '1900'`
        NEXT_MTH_ID[${v_cur_nmonth}]=`expr "${NEXT_MTH_ID[${v_cur_nmonth}]}" '*' '12'`
        NEXT_MTH_ID[${v_cur_nmonth}]=`expr "${NEXT_MTH_ID[${v_cur_nmonth}]}" '+' "${NEXT_MONTH_MONTH[${v_cur_nmonth}]}"`

        BC_NEXT_MTH_YEAR[${v_cur_nmonth}]=`expr "${NEXT_MONTH_YEAR[${v_cur_nmonth}]}" '+' '543'`
        BC_NEXT_MTH_ID[${v_cur_nmonth}]=`echo "${BC_NEXT_MTH_YEAR[${v_cur_nmonth}]}${NEXT_MONTH_MONTH[${v_cur_nmonth}]}" | cut -c3-6`

        v_nmonth_id=`Func_Next_Month ${v_nmonth_id}`
        v_cur_nmonth=`expr ${v_cur_nmonth} + 1`
    done
}



#*********************************************************************************
# Function Name        : Func_Print_Area_Index
# Function Description : Get Process AREA_NO from Global Configuration
# Parameter            : 1. AREA_CODE
#*********************************************************************************
Func_Get_Area_Index()
{
    v_area_code="${1}"
    v_number_of_area="${#PROCESS_AREA[*]}"
    v_area_index=0
    v_index_found=0

    v_error_message="Area code ${v_area_code} not available."
    v_return_code=9

    while [[ ${v_area_index} -lt ${v_number_of_area} ]]
    do
        if [[ "${v_area_code}" == "${PROCESS_AREA[${v_area_index}]}" ]]
        then
            v_index_found=`expr ${v_area_index} + 1`
            v_error_message=''
            v_return_code=0
            break;
        fi

        v_area_index=`expr ${v_area_index} + 1`
    done;

    RESULT_VALUE="${v_index_found}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#********************************************************************************
# Function Name        : Func_Get_File_Record
# Function Description : Count flat file record
# Parameter            : 1. File name.
#********************************************************************************
Func_Get_File_Record()
{
    v_file_name="${1}"
    v_total_record=0
    v_error_message=''
    v_return_code=0

    Func_Write_Log_Header "Count record from file ${v_file_name}."

    if [[ -f ${v_file_name} ]]
    then
        v_total_record=`cat ${v_file_name} | wc -l | awk -F' ' '{print $NF}'`
        Func_Write_Log_Message "Total record count: ${v_total_record}"
    else
        v_error_message="File does not exist - ${v_file_name}"
        v_return_code=9

        Func_Write_Log_Message "${v_error_message}"
    fi

    RESULT_VALUE="${v_total_record}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#********************************************************************************
# Function Name        : Func_IMP_Get_Table_Record
# Function Description : Count record from the table
# Parameter            : 1. <TABLE_SCHEMA>.<TABLE_NAME>
#                        2. <FILTER_CONDITION> [optional parameter]
#********************************************************************************
Func_IMP_Get_Table_Record()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo  "${1}" | cut -f2 -d'.'`
    v_filter_condition="${2}"
    v_error_message=''
    v_return_code=0
    v_total_record=0

    Func_Write_Log_Header "Count record from table ${v_schema_name}.${v_table_name}"

    if [[ "${v_filter_condition}" != "" ]]
    then
        v_filter_condition="WHERE ${v_filter_condition}"
    fi

    #v_total_record=`impala-shell -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k -q "select count(1) from ${v_schema_name}.${v_table_name} ${v_filter_condition};" --quiet 2>>${LOG_FILE} | tail -2 | head -1 | awk -F' ' '{print $2}'`
	v_total_record=`impala -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k -q "select count(1) from ${v_schema_name}.${v_table_name} ${v_filter_condition};" --quiet 2>>${LOG_FILE} | tail -2 | head -1 | awk -F' ' '{print $2}'`
    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        Func_Write_Log_Message "Total record found: ${v_total_record}"
    fi

    RESULT_VALUE="${v_total_record}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#********************************************************************************
# Function Name        : Func_Get_Table_Record
# Function Description : Count record from the table
# Parameter            : 1. <TABLE_SCHEMA>.<TABLE_NAME>
#                        2. <FILTER_CONDITION> [optional parameter]
#********************************************************************************
Func_Get_Table_Record()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo "${1}" | cut -f2 -d'.'`
    v_filter_condition="${2}"
    v_error_message=''
    v_return_code=0
    v_total_record=0

    Func_Write_Log_Header "Count record from table ${v_schema_name}.${v_table_name}"

    if [[ "${v_filter_condition}" != "" ]]
    then
        v_filter_condition="WHERE ${v_filter_condition}"
    fi

    v_total_record=`vsql -qtc "select count(1) from ${v_schema_name}.${v_table_name} ${v_filter_condition};" 2>> ${LOG_FILE} | head -1 | awk -F' ' '{print $NF}'`
    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        Func_Write_Log_Message "Total record found: ${v_total_record}"
    fi

    RESULT_VALUE="${v_total_record}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#********************************************************************************
# Function Name : Func_Grant_Schema_Object
# Description   : Grant table premission
# Parameter     : 1. <DATABASE_SCHEMA>.<OBJECT_NAME>
#********************************************************************************
Func_Grant_Schema_Object()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_object_name=`echo "${1}" | cut -f2 -d'.'`
    v_error_message=''
    v_return_code=0

    Func_Write_Log_Header "Set permission of object ${1}"

    vsql -a -c "
        grant select on table ${v_schema_name}.${v_object_name} to ${v_schema_name}_query ;
        grant all extend on table ${v_schema_name}.${v_object_name} to ${v_schema_name}_admin ;
        grant select,insert,delete,update on table ${v_schema_name}.${v_object_name} to ${v_schema_name}_manage;
        "  >> ${LOG_FILE} 2>&1

    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    return ${v_return_code}
}

#********************************************************************************
# Function Name : Func_IMP_Is_Table_Exist
# Description   : Check is the table exist.
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
#********************************************************************************
Func_IMP_Is_Table_Exist()
{
    v_object_table=`echo "${1}" | tr '[A-Z]' '[a-z]'`
    v_schema_name=`echo "${v_object_table}" | cut -f1 -d'.' | tr '[:upper:]' '[:lower:]'`
    v_table_name=`echo  "${v_object_table}" | cut -f2 -d'.' | tr '[:upper:]' '[:lower:]'`
    v_error_message=''
    v_return_code=0
    v_total_found=0

    Func_Write_Log_Header "Check if table ${v_schema_name}.${v_table_name} exist."

    #v_total_found=`impala-shell -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k -q "show tables in ${v_schema_name} like '${v_table_name}';" --quiet 2>> ${LOG_FILE} | tail -2 | head -1 | grep "${v_table_name}" | wc -l`
	v_total_found=`impala -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k -q "show tables in ${v_schema_name} like '${v_table_name}';" --quiet 2>> ${LOG_FILE} | tail -2 | head -1 | grep "${v_table_name}" | wc -l`

    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        if [[ ${v_total_found} -gt 0 ]]
        then
            Func_Write_Log_Message "Table ${v_schema_name}.${v_table_name} is exist."
        else
            Func_Write_Log_Message "Table ${v_schema_name}.${v_table_name} does not exist."
        fi
    else
        Func_Write_Log_Message "${v_error_message}"
    fi

    RESULT_VALUE="${v_total_found}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#********************************************************************************
# Function Name : Func_Is_Table_Exist
# Description   : Check is the table exist.
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
#********************************************************************************
Func_Is_Table_Exist()
{
    v_object_table=`echo "${1}" | tr '[A-Z]' '[a-z]'`
    v_schema_name=`echo "${v_object_table}" | cut -f1 -d'.'`
    v_table_name=`echo "${v_object_table}" | cut -f2 -d'.'`
    v_error_message=''
    v_return_code=0
    v_total_found=0

    Func_Write_Log_Header "Check if table ${v_schema_name}.${v_table_name} exist."

    v_total_found=`vsql -tc "\dt ${v_schema_name}.${v_table_name}" 2>> ${LOG_FILE} |tr '[A-Z]' '[a-z]' |grep "${v_table_name}" | wc -l`

    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        if [[ ${v_total_found} -gt 0 ]]
        then
            Func_Write_Log_Message "Table ${v_schema_name}.${v_table_name} is exist."
        else
            Func_Write_Log_Message "Table ${v_schema_name}.${v_table_name} does not exist."
        fi
    else
        Func_Write_Log_Message "${v_error_message}"
    fi

    RESULT_VALUE="${v_total_found}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#********************************************************************************
# Function Name        : Func_Is_Table_Partition
# Function Description : Count record from the table
# Parameter            : 1. <TABLE_SCHEMA>.<TABLE_NAME>
#********************************************************************************
Func_Is_Table_Partition()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo "${1}" | cut -f2 -d'.'`
    v_error_message=''
    v_return_code=0
    v_total_record=0

    Func_Write_Log_Header "Check table ${v_schema_name}.${v_table_name} is partition or not."
    v_query="select count(*) from tables where table_schema ilike '${v_schema_name}' and table_name ilike '${v_table_name}' and partition_expression != '';"
	
    v_total_record=`vsql -qtc "${v_query}" 2>> ${LOG_FILE} | head -1 | awk -F' ' '{print $NF}'`
    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_total_record} -eq 0 ]]
    then
        Func_Write_Log_Message "No partition table."
    else
        Func_Write_Log_Message "Is partition table."
    fi

    RESULT_VALUE="${v_total_record}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#********************************************************************************
# Function Name : Func_Create_FastloadErr_Table
# Description   : Create fastload error table.
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
#********************************************************************************
Func_Create_FastloadErr_Table()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo "${1}" | cut -f2 -d'.'`
    v_error_message=''
    v_return_code=0

    Func_Write_Log_Header "Create Fastload Error Table ${1}."

    v_script_table="${PATH_TEMP_DIR}/$$_FastloadErr_Table.sql"
    > ${v_script_table}
    echo "create table ${v_schema_name}.${v_table_name}" >> ${v_script_table}
    echo "    (                 "                        >> ${v_script_table}
    echo "     cmdtime timestamp with time zone"         >> ${v_script_table}
    echo "    ,relname text     "                        >> ${v_script_table}
    echo "    ,filename text    "                        >> ${v_script_table}
    echo "    ,linenum integer  "                        >> ${v_script_table}
    echo "    ,bytenum integer  "                        >> ${v_script_table}
    echo "    ,errmsg text      "                        >> ${v_script_table}
    echo "    ,rawdata text     "                        >> ${v_script_table}
    echo "    ,rawbytes bytea   "                        >> ${v_script_table}
    echo "    )                 "                        >> ${v_script_table}
    echo "distributed randomly; "                        >> ${v_script_table}

    Func_SQL_Handler ${v_script_table}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    Func_Delete_File ${v_script_table}

    return ${v_return_code}
}

#********************************************************************************
# Function Name : Func_Create_LoadingErr_Table
# Description   : Create fastload error table.
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
#********************************************************************************
Func_Create_LoadingErr_Table()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo "${1}" | cut -f2 -d'.'`
    v_schema_error="${DB_ERROR}"
    v_table_error="${v_table_name}_err"
    v_error_message=''
    v_return_code=0

    Func_Write_Log_Header "Create Loading Error Table ${1}."

    Func_Describe_Table "${v_schema_name}.${v_table_name}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_table_columns=`echo "${RESULT_VALUE}" | grep -v ' Column ' | grep '|' | grep -v '^  ' | awk -F'|' '{print $1 $2}'`
        v_dist_columns=`echo "${RESULT_VALUE}" | grep 'Distributed by: (' | cut -f2 -d'(' | cut -f1 -d')'`

        v_script_table="${PATH_TEMP_DIR}/$$_LoadingErr_Table.sql"
        > ${v_script_table}

        echo "create table ${v_schema_error}.${v_table_error} ( "  >> ${v_script_table}
        echo " error_date timestamp(0) "                           >> ${v_script_table}
        echo ",error_desc varchar(256) "                           >> ${v_script_table}
        echo ",error_status varchar(10)"                           >> ${v_script_table}
        echo "${v_table_columns}" | sed s/^/','/                   >> ${v_script_table}
        echo " ) "                                                 >> ${v_script_table}
        echo "distributed by (${v_dist_columns}); "                >> ${v_script_table}

        Func_SQL_Handler ${v_script_table}
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        Func_Delete_File ${v_script_table}
    fi

    return ${v_return_code}
}

#********************************************************************************
# Function Name : Func_Delete_Table
# Description   : Delete data from the table.
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
#                 2. <DELETE_CONDITION> [optional parameter]
#********************************************************************************
Func_Delete_Table()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo "${1}" | cut -f2 -d'.'`
    v_del_condition="${2}"
    v_error_message=''
    v_return_code=0

    Func_Write_Log_Header "Delete table ${1}."

    v_del_condition="${2}"
    if [[ "${v_del_condition}" != "" ]]
    then
        v_del_condition="where ${v_del_condition}"
    fi

    vsql -e -c "delete from ${v_schema_name}.${v_table_name} ${v_del_condition};" >> ${LOG_FILE} 2>&1
    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    return ${v_return_code}
}

#********************************************************************************
# Function Name : Func_IMP_Truncate_Table
# Description   : Truncate the table.
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
# Edit date     : 20180418 (Pann Th.)
#********************************************************************************
Func_IMP_Truncate_Table()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo "${1}"  | cut -f2 -d'.'`
    v_error_message=''
    v_return_code=0

    Func_Write_Log_Header "Truncate table ${1}."

    #impala-shell -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k -q "truncate table ${v_schema_name}.${v_table_name};" >> ${LOG_FILE} 2>&1
	impala -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k -q "truncate table ${v_schema_name}.${v_table_name};" >> ${LOG_FILE} 2>&1

    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#********************************************************************************
# Function Name : Func_Truncate_Table
# Description   : Truncate the table.
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
#********************************************************************************
Func_Truncate_Table()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo "${1}" | cut -f2 -d'.'`
    v_error_message=''
    v_return_code=0

    Func_Write_Log_Header "Truncate table ${1}."

    vsql -e -c "truncate table ${v_schema_name}.${v_table_name};" >> ${LOG_FILE} 2>&1

    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    return ${v_return_code}
}

#********************************************************************************
# Function Name : Func_IMP_Refresh_Table
# Description   : Invalidate Metadata the table.
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
#********************************************************************************
Func_IMP_Refresh_Table()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo  "${1}" | cut -f2 -d'.'`
    v_error_message=''
    v_return_code=0

    Func_Write_Log_Header "Refresh table ${1}."

    #impala-shell -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k -q "refresh ${v_schema_name}.${v_table_name};" >> ${LOG_FILE} 2>&1
	impala -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k -q "refresh ${v_schema_name}.${v_table_name};" >> ${LOG_FILE} 2>&1

    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"
}


#*********************************************************************************
# Function Name : Func_MySQL_Handler
# Description   : Execute SQL script on Mysql Database
# Parameter     : 1. SQL script name
#*********************************************************************************
Func_MySQL_Handler()
{
    v_script_name="${1}"

    Func_Write_Log_Header "Execute script: ${v_script_name}"

    v_temp_mysql_script=`echo "${v_script_name}" | awk -F\/ '{print $NF}'`
    v_temp_mysql_script="${PATH_TEMP_DIR}/${RANDOM}_${v_temp_mysql_script}"
    > ${v_temp_mysql_script}

    echo 'mysql  ${MYSQL_DATABASE} -h ${MYSQL_HOST} -u ${MYSQL_USER} -v -v -v <<!EOF >> ${LOG_FILE} 2>&1'  >> ${v_temp_mysql_script}

    cat ${v_script_name}  >> ${v_temp_mysql_script}
    
    echo ''                                    >> ${v_temp_mysql_script}
    echo '!EOF'                                >> ${v_temp_mysql_script}
    echo ''                                    >> ${v_temp_mysql_script}

    . ${v_temp_mysql_script}
   
    Func_Grep_Error_Log ${LOG_FILE}

    v_return_code="${RETURN_CODE}"
    v_error_message="${ERROR_MESSAGE}"

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}

}

#*********************************************************************************
# Function Name : Func_IMP_SQL_Handler
# Description   : Execute SQL script
# Parameter     : 1. SQL script name
#*********************************************************************************
Func_IMP_SQL_Handler()
{
    v_script_name="${1}"

    Func_Write_Log_Header "Execute script: ${v_script_name}"

    v_temp_script=`echo "${v_script_name}" | awk -F\/ '{print $NF}'`
    v_temp_script="${PATH_TEMP_DIR}/$$_${v_temp_script}"
    > ${v_temp_script}
    
    v_temp_execute=`echo "${v_script_name}" | awk -F\/ '{print $NF}'`
    v_temp_execute="${PATH_TEMP_DIR}/$$_execute_${v_temp_execute}"
    > ${v_temp_execute}

    echo "                                                                          " >> ${v_temp_script}
    echo "                                                                          " >> ${v_temp_script}
    echo "echo \"                                                                   " >> ${v_temp_script}
    #echo "set mem_limit=75gb;                                                      " >> ${v_temp_script}
    cat  ${v_script_name}                                                             >> ${v_temp_script}
    echo "\" >> ${v_temp_execute}                                                   " >> ${v_temp_script}
    echo "                                                                          " >> ${v_temp_script}

    #echo "impala-shell -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k -f ${v_temp_execute} >> ${LOG_FILE} 2>&1"  >> ${v_temp_script}
    echo "impala -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k -f ${v_temp_execute} >> ${LOG_FILE} 2>&1"  >> ${v_temp_script}

    . ${v_temp_script}

    Func_Grep_Error_Log ${LOG_FILE}    
    v_return_code="${RETURN_CODE}"
    v_error_message="${ERROR_MESSAGE}"

    ##! Func_Delete_File ${v_temp_script}
    ##! Func_Delete_File ${v_temp_execute}

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*********************************************************************************
# Function Name : Func_SQL_Handler
# Description   : Execute SQL script
# Parameter     : 1. SQL script name
#*********************************************************************************
Func_SQL_Handler()
{
    v_script_name="${1}"

    Func_Write_Log_Header "Execute script: ${v_script_name}"

    v_temp_script=`echo "${v_script_name}" | awk -F\/ '{print $NF}'`
    v_temp_script="${PATH_TEMP_DIR}/$$_${v_temp_script}"
    > ${v_temp_script}

    echo 'vsql -a <<!EOF >> ${LOG_FILE} 2>&1'  >> ${v_temp_script}
    echo '\set ON_ERROR_STOP ON;'             >> ${v_temp_script}
    echo '\set AUTOCOMMIT ON;'                >> ${v_temp_script}
    echo '\timing'                            >> ${v_temp_script}
    cat  ${v_script_name}                      >> ${v_temp_script}
    echo ''                                    >> ${v_temp_script}
    echo '!EOF'                                >> ${v_temp_script}
    echo ''                                    >> ${v_temp_script}

    . ${v_temp_script}
    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    Func_Delete_File ${v_temp_script}

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}



 #*********************************************************************************
 # Function Name : Func_SQL_Handler
 # Description   : Execute SQL script
 # Parameter     : 1. SQL script name
 #*********************************************************************************
 Func_SQL_Handler_With_Label()
 {
     v_script_name="${1}"

     Func_Write_Log_Header "Execute script: ${v_script_name}"

     v_temp_script=`echo "${v_script_name}" | awk -F\/ '{print $NF}'`
     v_temp_script="${PATH_TEMP_DIR}/$$_${v_temp_script}"
     > ${v_temp_script}

     echo 'vsql -a <<!EOF >> ${LOG_FILE} 2>&1'  >> ${v_temp_script}
     echo '\set ON_ERROR_STOP ON;'             >> ${v_temp_script}
     echo '\set AUTOCOMMIT ON;'                >> ${v_temp_script}
     echo '\timing'                            >> ${v_temp_script}
     cat  ${v_script_name} | 
     sed 's/^\( *\-\- *\t*\)\(select\|insert\|update\|delete\|create\)/\1/gI' | 
     sed -z "s/\([ \n\t\r\n]\)\(create[ \n\t\r\n][ \n\t\r\n]*table[ \n\t\r\n][ \n\t\r\n]*[a-zA-Z_0-9\$\{\}][a-zA-Z_0-9\$\{\}]*\.[a-zA-Z_0-9\$\{\}][a-zA-Z_0-9\$\{\}]*[ \n\t\r\n][ \n\t\r\n]*\(auto\|direct\|trickle\)*\([ \n\t\r\n][ \n\t\r\n]*\)*as\)/\1\2 \/\*\+ LABEL\(${SUMMARY_NAME}\) \*\/ /gI" |
     sed -z "s/\([ \n\t\r\n]\)\(create[ \n\t\r\n][ \n\t\r\n]*local[ \n\t\r\n][ \n\t\r\n]*temp\)\(orary\)*\([ \n\t\r\n][ \n\t\r\n]*table[ \n\t\r\n][ \n\t\r\n]*\(if[ \n\t\r\n][ \n\t\r\n]*not[ \n\t\r\n][ \n\t\r\n]*exists[ \n\t\r\n][ \n\t\r\n]*\)*[a-zA-Z_0-9\$\{\}][a-zA-Z_0-9\$\{\}]*[ \n\t\r\n][ \n\t\r\n]*on[ \n\t\r\n][ \n\t\r\n]*commit[ \n\t\r\n][ \n\t\r\n]*preserve[ \n\t\r\n][ \n\t\r\n]*rows[ \n\t\r\n][ \n\t\r\n]*\(auto\|direct\|trickle\)*\([ \n\t\r\n][ \n\t\r\n]*\)*as\)/\0 \/\*\+ LABEL\(${SUMMARY_NAME}\) \*\/ /gI" |
#    sed -z "s/\([ \n\t\r\n]\)\(create[ \n\t\r\n][ \n\t\r\n]*local[ \n\t\r\n][ \n\t\r\n]*temp\)\(orary\)*\([ \n\t\r\n][ \n\t\r\n]*table[ \n\t\r\n][ \n\t\r\n]*[a-zA-Z_0-9\$\{\}][a-zA-Z_0-9\$\{\}]*[ \n\t\r\n][ \n\t\r\n]*on[ \n\t\r\n][ \n\t\r\n]*commit[ \n\t\r\n][ \n\t\r\n]*preserve[ \n\t\r\n][ \n\t\r\n]*rows[ \n\t\r\n][ \n\t\r\n]*as\)/\0 \/\*\+ LABEL\(${SUMMARY_NAME}\) \*\/ /gI" |
     sed -z "s/\([ \n\t\r\n\(]\)\(insert\|update\|delete\|merge\)\([ \n\t\r\n][ \n\t\r\n]*\)\(\/\*+ *\)\([a-zA-Z,][a-zA-Z,]*\)\( *\*\/\)/\1\2\3 \/\*+ LABEL\(${SUMMARY_NAME}\), \5  \*\/ /gI" | 
     sed -z "s/\([ \n\t\r\n\(]\)\(insert\|merge\)\([ \n\t\r\n][ \n\t\r\n]*\)\(into\)/\1\2\3 \/\*+ LABEL\(${SUMMARY_NAME}\) \*\/ \4/gI" |
     sed -z "s/\([ \n\t\r\n\(]\)\(delete\)\([ \n\t\r\n][ \n\t\r\n]*\)\(from\)/\1\2\3 \/\*+ LABEL\(${SUMMARY_NAME}\) \*\/ \4/gI" |
#    sed -z "s/\([ \n\t\r\n\(]\)\(select\)\([ \n\t\r\n][ \n\t\r\n]*\)\([a-zA-Z0-9'\*]\)/\1\2\3 \/\*+ LABEL\(${SUMMARY_NAME}\) \*\/ \4/gI" |
     sed -z "s/\([ \n\t\r\n\(]\)\(update\)\([ \n\t\r\n][ \n\t\r\n]*\)\([a-zA-Z0-9_\$\{\}][a-zA-Z0-9_\$\{\}]*\)/\1\2\3 \/\*+ LABEL\(${SUMMARY_NAME}\) \*\/ \4/gI" >> ${v_temp_script}

     echo ''                                    >> ${v_temp_script}
     echo '!EOF'                                >> ${v_temp_script}
     echo ''                                    >> ${v_temp_script}

     . ${v_temp_script}
     Func_Grep_Error_Log ${LOG_FILE}
     v_error_message="${ERROR_MESSAGE}"
     v_return_code="${RETURN_CODE}"

     Func_Delete_File ${v_temp_script}

     ERROR_MESSAGE="${v_error_message}"
     RETURN_CODE="${v_return_code}"
     return ${v_return_code}
 }

#*********************************************************************************
# Function Name : Func_Export_Handler
# Description   : Execute SQL outbound script
# Parameter     : 1. SQL script name
#                 2. Output file name
#                 3. Header flag
# Moidify       : 2015-04-20 - Enhance export file to fast.
#*********************************************************************************
Func_Export_Handler()
{
    v_script_name="${1}"
    v_output_file="${2}"
    v_header_flag="${3}"

    Func_Write_Log_Header "Execute script: ${v_script_name}"

    v_temp_script=`echo "${v_script_name}" | awk -F\/ '{print $NF}'`
    v_temp_script="${PATH_TEMP_DIR}/$$_${v_temp_script}"
    > ${v_temp_script}
    v_temp_table="export_tmp_$$"
    v_output_option=""

    {
        echo 'vsql -a <<!EOF >> ${LOG_FILE} 2>&1'
        echo '\\set ON_ERROR_STOP'
        echo '\\timing'

        echo "create temp table ${v_temp_table}"
        echo 'as ('
        cat ${v_script_name} | sed s/';'//g
        echo ') distributed randomly;'

        if [[ "${v_header_flag}" == 'Y' ]]
        then
            v_output_option="delimiter as '|' null as '' csv header"
        else
            v_output_option="delimiter as '|' null as ''"
        fi

        echo "\copy ${v_temp_table} to '${v_output_file}' with ${v_output_option}"
        echo '!EOF'
        echo ''

    } > ${v_temp_script}

    . ${v_temp_script}

    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    Func_Delete_File ${v_temp_script}

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*********************************************************************************
# Function Name        : Func_IMP_Get_Effective_Record
# Function Description : Get last effective record from log file
# Parameter            : 1. Log file
# Edit date            : 20180418 (Pann Th.)
#*********************************************************************************
Func_IMP_Get_Effective_Record()
{
    v_log_file="${1}"
    v_effective_row=0
    v_error_message=''
    v_return_code=0

    if [[ -f ${v_log_file} ]]
    then
        v_effective_row=`tail -4 ${v_log_file} | grep -e 'Fetched' -e 'Modified' -e 'Total record found:' | awk -F' ' '{print $2}'`    

        if [[ "${v_effective_row}" == "" ]]
        then
            v_effective_row=`tail -4 ${v_log_file} | grep ' row(s) ' | awk -F' ' '{print $2}'`
        fi
    else
        v_effective_row=0
        v_error_message="Get effective row failed, Log file not found - ${v_log_file}"
        v_return_code=9
    fi

    if [[ "${v_effective_row}" == "" ]]
    then
        v_effective_row=0
        v_error_message="Can't get last effective row - ${v_log_file}"
        v_return_code=5
    fi

    RESULT_VALUE="${v_effective_row}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*********************************************************************************
# Function Name        : Func_Get_Effective_Record
# Function Description : Get last effective record from log file
# Parameter            : 1. Log file
#*********************************************************************************
Func_Get_Effective_Record()
{
    v_log_file="${1}"
    v_effective_row=0
    v_error_message=''
    v_return_code=0

    if [[ -f ${v_log_file} ]]
    then
        v_effective_row=$(tail -4 ${v_log_file} | egrep "^[ ]{1,}[0-9]{1,}$") #OAT-Begin with space then end with number
        if [[ "${v_effective_row}" == "" ]]
        then
            v_effective_row=`tail -4 ${v_log_file} | grep -e 'row)' -e 'rows)' | tail -1 | cut -d' ' -f1 | sed s/\(//`
            if [[ "${v_effective_row}" == "" ]]
            then
              #Modified 310665964 row(s) in 38.43s -- Impala Shell v3.1.0-cdh6.1.1 (97215ce)
              v_effective_row=`tail -4 ${v_log_file} | grep -e 'row(s)' |tail -1 |awk '{print $2}' `
            fi
        fi
    else
        v_effective_row=0
        v_error_message="Get effective row failed, Log file not found - ${v_log_file}"
        v_return_code=9
    fi

    if [[ "${v_effective_row}" == "" ]]
    then
        v_effective_row=0
        v_error_message="Can't get last effective row - ${v_log_file}"
        v_return_code=5
    fi

    RESULT_VALUE="${v_effective_row}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}


#*********************************************************************************
# Function Name : Func_Describe_Table
# Description   : Describe table
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
#*********************************************************************************
Func_Check_Exists_MySQL_Table()
{
    v_schema_name=${1}
    v_table_name=${2}
    v_table_desc=''
    v_error_message=''
    v_return_code=0
    
    v_script_table="${PATH_TEMP_DIR}/$$_$RANDON_MySQL_Check_Table.sql"
    echo "select 'y' as exists_tbl from ${v_schema_name}.${v_table_name};" > ${v_script_table}

    Func_MySQL_Handler ${v_script_table}
    v_return_return=$?

    Func_Delete_File ${v_script_table}
    RESULT_VALUE="${v_result}"
    ERROR_MESSAGE="${ERROR_MESSAGE}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}

}

#*********************************************************************************
# Function Name : Func_Describe_Table
# Description   : Describe table
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
#*********************************************************************************
Func_Describe_Table()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo "${1}" | cut -f2 -d'.'`
    v_table_desc=''
    v_error_message=''
    v_return_code=0

    v_table_desc=`vsql -c "\d+ ${v_schema_name}.${v_table_name}" 2>> ${LOG_FILE} |tr '[A-Z]' '[a-z]'`
    v_last_return=$?

    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ( ${v_last_return} -ne 0 ) && ( ${v_return_code} -eq 0 ) ]]
    then
        v_error_message=`tail -1 ${LOG_FILE}`
        v_return_code=9
    fi

    RESULT_VALUE="${v_table_desc}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*********************************************************************************
# Function Name : Func_Describe_Table_View
# Description   : Describe table or View
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
#*********************************************************************************
Func_Describe_Table_View()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.' |tr '[A-Z]' '[a-z]'`
    v_table_name=`echo "${1}"  | cut -f2 -d'.' |tr '[A-Z]' '[a-z]'`
    v_table_desc=''
    v_error_message=''
    v_return_code=0

    # check view or table
    v_check_view=`vsql -tc "\dtv ${v_schema_name}.${v_table_name}" |tr '[A-Z]' '[a-z]' |grep "| ${v_table_name}" |cut -d'|' -f3 |sed 's/ //g' `
    if [[ "${v_check_view}" == "view" ]]
    then
      ##! v_table_desc=`vsql -tc "\dv+ ${v_schema_name}.${v_table_name}" 2>> ${LOG_FILE} |tr '[A-Z]' '[a-z]' |grep "| ${v_table_name}" `
      v_table_desc=`vsql -tc "\dv+ ${v_schema_name}.${v_table_name}" |tr '[A-Z]' '[a-z]' |grep "| ${v_table_name}" `
      v_last_return=$?
    else
      v_table_desc=`vsql -tc "\d+  ${v_schema_name}.${v_table_name}" 2>> ${LOG_FILE} |tr '[A-Z]' '[a-z]' |grep "| ${v_table_name}" `
      v_last_return=$?
    fi

    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ( ${v_last_return} -ne 0 ) && ( ${v_return_code} -eq 0 ) ]]
    then
        v_error_message=`tail -1 ${LOG_FILE}`
        v_return_code=9
    fi

    RESULT_VALUE="${v_table_desc}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*********************************************************************************
# Function Name : Func_IMP_Describe_Table
# Description   : Describe table
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
# Edit date     : 20180418 (Pann Th.)
#*********************************************************************************
Func_IMP_Describe_Table()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.' |tr '[A-Z]' '[a-z]'`
    v_table_name=`echo "${1}"  | cut -f2 -d'.' |tr '[A-Z]' '[a-z]'`
    v_table_desc=''
    v_result_value=''
    v_error_message=''
    v_return_code=0

    #v_table_desc=`impala-shell -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k --quiet -q "describe ${v_schema_name}.${v_table_name};" 2>> ${LOG_FILE} |tr '[A-Z]' '[a-z]' |grep -v "+---" |awk '{if(NR>1){print $0}}' `
    impala -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k --quiet -q "refresh ${v_schema_name}.${v_table_name};"
    v_table_desc=`impala -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k --quiet -q "describe ${v_schema_name}.${v_table_name};" 2>> ${LOG_FILE} |tr '[A-Z]' '[a-z]' |grep -v "+---" |awk '{if(NR>1){print $0}}' `
    v_chk_result=`echo "${v_table_desc}" | grep '|' | wc -l`

    #echo "v_table_desc: ${v_table_desc}"
    #echo "v_chk_result: ${v_chk_result}"    
    #echo "chk conn: impala -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k --quiet -q "describe ${v_schema_name}.${v_table_name};"" 

    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    RESULT_VALUE="${v_table_desc}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*********************************************************************************
# Function Name : Func_IMP_Get_Table_Column
# Description   : Describe table
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
# Edit date     : 20180418 (Pann Th.)
#*********************************************************************************
Func_IMP_Get_Table_Column()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo "${1}" | cut -f2 -d'.'`
    v_table_desc=''
    v_result_value=''
    v_error_message=''
    v_return_code=0

    #v_table_desc=`impala-shell -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k -q "describe ${v_schema_name}.${v_table_name};" 2>> ${LOG_FILE}`
    impala -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k --quiet -q "refresh ${v_schema_name}.${v_table_name};"
    v_table_desc=`impala -i ${IMP_HOST}:${IMP_PORT} -u ${IMP_USER} -k -q "describe ${v_schema_name}.${v_table_name};" 2>> ${LOG_FILE}`
    v_chk_result=`echo "${v_table_desc}" | grep '|' | wc -l`

    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_chk_result} -gt 0 ]]
    then
        v_result_value=`echo "${v_table_desc}" | grep -v '+---' | cut -f2 -d'|' | awk -F' ' '{print $1}'`
    else
        v_return_code=9
        v_error_message='Can not get structure table: ${v_schema_name}.${v_table_name}'
    fi

    RESULT_VALUE="${v_result_value}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*********************************************************************************
# Function Name : Func_Get_Table_Column
# Description   : Display table column list
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
#*********************************************************************************
Func_Get_Table_Column()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo "${1}" | cut -f2 -d'.'`
    v_table_columns=''
    v_error_message=''
    v_return_code=0

    Func_Describe_Table "${v_schema_name}.${v_table_name}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_table_columns=`echo "${RESULT_VALUE}" | grep -v ' Column ' | grep '|' | grep -v '^  ' | awk -F'|' '{print $1}'`
    fi

    RESULT_VALUE="${v_table_columns}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*********************************************************************************
# Function Name : Func_Get_Column_Type
# Description   : Display table column name and datatype
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
#*********************************************************************************
Func_Get_Column_Type()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo "${1}" | cut -f2 -d'.'`
    v_table_columns=''
    v_error_message=''
    v_return_code=0

    Func_Describe_Table "${v_schema_name}.${v_table_name}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_table_columns=`echo "${RESULT_VALUE}" | grep -v ' Column ' | grep '|' | grep -v '^  ' | awk -F'|' '{print $1"|"$2}'`
    fi

    RESULT_VALUE="${v_table_columns}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*********************************************************************************
# Function Name : Func_Get_Column_Distribute
# Description   : Display table column list
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
#*********************************************************************************
Func_Get_Column_Distribute()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo "${1}" | cut -f2 -d'.'`
    v_dist_columns
    v_error_message=''
    v_return_code=0

    Func_Describe_Table "${v_schema_name}.${v_table_name}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        v_dist_columns=`echo "${RESULT_VALUE}" | grep 'Distributed by: (' | cut -f2 -d'(' | cut -f1 -d')'`
    fi

    RESULT_VALUE="${v_dist_columns}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Initial_Job_Control
# Function Description : Initialize job control
# Parameter            : 1. AREA_CODE
#                        2. JOB_NAME
#*****************************************************************************************
Func_Initial_Job_Control()
{
    v_area_code="${1}"
    v_job_name="${2}"
    v_area_index=0
    v_last_status=''
    v_process_type='NORMAL'
    v_error_message=''
    v_return_code=0
    v_execution_id=''

    Func_Get_Area_Index "${v_area_code}"
    v_area_index="${RESULT_VALUE}"
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -ne 0 ]]
    then
        Func_PrintLog_Message "Invalid area code" "${v_error_message}"
    fi

    if [[ ${v_return_code} -eq 0 ]]
    then
        Func_Get_Last_Status "${v_job_name}" "N/A" "N/A"
        v_last_status="${RESULT_VALUE}"
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        if [[ ${v_return_code} -eq 5 ]]
        then
            v_last_status=''
            v_error_message=''
            v_return_code=0
        fi

        if [[ "${v_last_status}" == "I" ]]
        then
            Func_PrintLog_Message "Job control aborted." "Job ${v_job_name} is running on other session..."

            v_error_message="Initialize job failed, Job ${v_job_name} is running..."
            v_return_code=9
        fi
    fi

    if [[ ${v_return_code} -eq 0 ]]
    then
        Func_Get_Failure_ExecutionID "${v_job_name}"
        v_error_message="${ERROR_MESSAGE}"
        v_return_code="${RETURN_CODE}"

        if [[ ${v_return_code} -eq 0 ]]
        then
            v_execution_id="${RESULT_VALUE}"

            if [[ "${v_execution_id}" != "" ]]
            then
                Func_Update_Restart_Job "${v_execution_id}" "${v_job_name}" "N/A" "N/A" "I"
                v_error_message="${ERROR_MESSAGE}"
                v_return_code="${RETURN_CODE}"

                if [[ ${v_return_code} -eq 5 ]]
                then
                    Func_PrintAlert_Log "W" "${v_error_message}"

                    Func_Insert_Status_Job "${v_execution_id}" "${v_job_name}" "N/A" "N/A"
                    v_error_message="${ERROR_MESSAGE}"
                    v_return_code="${RETURN_CODE}"
                fi
            else
                Func_Get_Next_ExecutionID
                v_error_message="${ERROR_MESSAGE}"
                v_return_code="${RETURN_CODE}"

                if [[ ${v_return_code} -eq 0 ]]
                then
                    v_execution_id="${RESULT_VALUE}"

                    if [[ "${v_execution_id}" == "" ]]
                    then
                        v_error_message="Failure on get next execution_id"
                        v_return_code=9
                    else
                        Func_Insert_Status_Job "${v_execution_id}" "${v_job_name}" "N/A" "N/A"
                        v_error_message="${ERROR_MESSAGE}"
                        v_return_code="${RETURN_CODE}"
                    fi
                fi
            fi
        elif [[ ${v_return_code} -eq 5 ]]
        then
            Func_Get_Next_ExecutionID
            v_error_message="${ERROR_MESSAGE}"
            v_return_code="${RETURN_CODE}"

            if [[ ${v_return_code} -eq 0 ]]
            then
                v_execution_id="${RESULT_VALUE}"

                if [[ "${v_execution_id}" == "" ]]
                then
                    v_error_message="Failure on get next execution_id"
                    v_return_code=9
                else
                    Func_Insert_Status_Job "${v_execution_id}" "${v_job_name}" "N/A" "N/A"
                    v_error_message="${ERROR_MESSAGE}"
                    v_return_code="${RETURN_CODE}"
                fi
            fi
        fi
    fi

    RESULT_VALUE="${v_execution_id},${v_last_status}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*****************************************************************************************
# Function Name        : Func_Run_Validate
# Function Description : To check flag and call script for validate process/data
# Parameter            : 1. AREA_CODE
#                        2. JOB_NAME
#                        3. STEP CHECK
#                        4. FLAG
#                        5. BUSINESS_DATE
#*****************************************************************************************
Func_Run_Validate()
{ 
  area=$1
  process_name=$2
  step=$3
  flag=$4
  bd_date=$5

  script=${PATH_SCRIPT}/validate/${step}Validate_OLAP_${area}_${process_name}_001.sh
  logfile=${PATH_LOG}/${area}/${step}Validate_OLAP_${area}_${process_name}_${bd_date}_`date '+%Y%m%d'`.log

  case ${step} in
    "Process") id=70 ;;
    "Pre"    ) id=80 ;;
    "Post"   ) id=90 ;;
  esac

  export VALD_EXECUTION_ID=${id}$(date +%Y%m%d%H%M%S%3N)

  set -o pipefail

  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================" | tee -a ${logfile}
  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Log File: ${logfile}" | tee -a ${logfile}
  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================" | tee -a ${logfile}

  if [ "${flag}" == "Y" ]
  then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ${step} Validate Flag = ${flag}" | tee -a ${logfile}

    if [ "$(ls ${script} 2>/dev/null)" == "" ]
    then
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: ERROR: not found script ${script} ... failed" | tee -a ${logfile}
      echo "EXECUTION_ID|${VALD_EXECUTION_ID}|${step} Validate|${id}|${step} Validate Failed"
      exit ${id}
    else
      ksh ${script} ${process_name} ${bd_date} | tee -a ${logfile}
      if [ $? -ne 0 ]
      then
        echo "EXECUTION_ID|${VALD_EXECUTION_ID}|${step} Validate|${id}|${step} Validate Failed"
        exit ${id}
      else
        echo "EXECUTION_ID|${VALD_EXECUTION_ID}|${step} Validate|0|"
      fi
    fi
  else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ${step} Validate Flag = ${flag} ... skipped" | tee -a ${logfile}
  fi

  set +o pipefail
}

#*****************************************************************************************
# Function Name        : Func_Insert_Validate_Log
# Function Description : To insert information to validate log table
# Parameter            : 1. STATUS
#                        2. LOG MESSAGE
#*****************************************************************************************
Func_Insert_Validate_Log()
{ 
  status=$1
  msg=$2

  sql=`echo "INSERT INTO ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_LOG (EXECUTION_ID, PROCESS_NAME, LOG_DTTM, BUSINESS_DATE, CHECK_CONDITION, CHECK_STATUS) VALUES (${VALD_EXECUTION_ID}, '${MAIN_PROCESS_NAME}', CURRENT_TIMESTAMP, '${BUSINESS_DATE}'::DATE, '${msg}', '${status}'); COMMIT;"`

  err_msg=`vsql -qtc "${sql}" 2>&1`
  if [ $? -ne 0 ]
  then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: ERROR: Insert log ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_LOG ... failed (${err_msg})"
    exit 1
  fi
}

#*****************************************************************************************
# Function Name        : Func_Control_Businessdate_Cycle
# Function Description : Convert run date to bill cycle day [for cycle process every 9, 13, 17, 21, 25, 28, 1]
# Parameter            : 1. RUN DATE
#*****************************************************************************************
Func_Control_Businessdate_Cycle()
{
  v_date=$1

  run_perd=`echo ${v_date} | cut -b1-6`
  day_dd=`echo ${v_date} | cut -b7-8`

#  result=`vsql -qtc "SELECT CYCLE_DAY_ID||'|'||CYCLE_NO||'|'||TO_CHAR(DATE'${v_date}'-1,'YYYYMM') FROM ${DB_LOG_CONTROL}.T_OLAP_CYCLE_CFG WHERE RUN_DAY_ID = ${day_dd};" | awk '{print $1}'`
  result=`vsql -qtc "SELECT lpad(cast(CYCLE_DAY_ID as varchar),2,'0')||'|'||CYCLE_NO||'|'||TO_CHAR(DATE'${v_date}'-1,'YYYYMM') FROM ${DB_LOG_CONTROL}.T_OLAP_CYCLE_CFG WHERE RUN_DAY_ID = ${day_dd};" | awk '{print $1}'`

  cycle_dd=`echo ${result} | cut -d"|" -f1`
  cycle_no=`echo ${result} | cut -d"|" -f2`
  prev_perd=`echo ${result} | cut -d"|" -f3`

  if [ "z${cycle_dd}" != "z" ]
  then
    if [ ${day_dd} == "01" ]
    then
      BUSINESS_DATE="${prev_perd}28"
    else
      BUSINESS_DATE="${run_perd}${cycle_dd}"
    fi
  fi

  echo "${BUSINESS_DATE}|${cycle_no}"
}


##########################Vertica DataMart#########################################

# #********************************************************************************
# Function Name : Func_Is_Table_Exist_Datamart
# Description   : Check is the table exist.
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
#********************************************************************************
 Func_Is_Table_Exist_VCDM()
 {
     v_object_table=`echo "${1}" | tr '[a-z]' '[A-Z]'`
     v_schema_name=`echo "${v_object_table}" | cut -f1 -d'.' | tr '[:lower:]' '[:upper:]' `
     v_table_name=`echo  "${v_object_table}" | cut -f2 -d'.' | tr '[:lower:]' '[:upper:]' `
     v_error_message=''
     v_return_code=0
     v_total_found=0
 
     Func_Write_Log_Header "Check if table ${v_schema_name}.${v_table_name} exist."
 
     v_total_found=`vsql -tc "\dt ${v_schema_name}.${v_table_name}" --host="${VCDMSQL_HOST}" --port="${VCDMSQL_PORT}" --username="${VCDMSQL_USER}" --dbname="${VCDMSQL_DATABASE}" -w "${VCDMSQL_PASSWORD}"|grep "${v_table_name}" | wc -l`
     
	 #echo "vsql -tc "\dt ${v_schema_name}.${v_table_name}" --host="${VCDMSQL_HOST}" --port="${VCDMSQL_PORT}" --username="${VCDMSQL_USER}" --dbname="${VCDMSQL_DATABASE}" -w "${VCDMSQL_PASSWORD}"|grep "${v_table_name}" | wc -l"
     
 
     if [[ ${v_return_code} -eq 0 ]]
     then
         if [[ ${v_total_found} -gt 0 ]]
         then
             Func_Write_Log_Message "Table ${v_schema_name}.${v_table_name} is exist."
         else
             Func_Write_Log_Message "Table ${v_schema_name}.${v_table_name} does not exist."
         fi
     else
         Func_Write_Log_Message "${v_error_message}"
     fi
 
     RESULT_VALUE="${v_total_found}"
     ERROR_MESSAGE="${v_error_message}"
     RETURN_CODE="${v_return_code}"
     return ${v_return_code}
 }

 #*********************************************************************************
 # Function Name : Func_SQL_Handler_With_Label_VCDM
 # Description   : Execute SQL script
 # Parameter     : 1. SQL script name
 # Date     	 : 10-07-2024
 #*********************************************************************************
 Func_SQL_Handler_With_Label_VCDM()
 {
     v_script_name="${1}"

     Func_Write_Log_Header "Execute script: ${v_script_name}"

     v_temp_script=`echo "${v_script_name}" | awk -F\/ '{print $NF}'`
     v_temp_script="${PATH_TEMP_DIR}/$$_${v_temp_script}"
     > ${v_temp_script}

     echo 'vsql --host="${VCDMSQL_HOST}" --port="${VCDMSQL_PORT}" --username="${VCDMSQL_USER}" --dbname="${VCDMSQL_DATABASE}" -w "${VCDMSQL_PASSWORD}" -a <<!EOF >> ${LOG_FILE} 2>&1'  >> ${v_temp_script}
     echo '\set ON_ERROR_STOP ON;'             >> ${v_temp_script}
     echo '\set AUTOCOMMIT ON;'                >> ${v_temp_script}
     echo '\timing'                            >> ${v_temp_script}
     cat  ${v_script_name} | 
     sed 's/^\( *\-\- *\t*\)\(select\|insert\|update\|delete\|create\)/\1/gI' | 
     sed -z "s/\([ \n\t\r\n]\)\(create[ \n\t\r\n][ \n\t\r\n]*table[ \n\t\r\n][ \n\t\r\n]*[a-zA-Z_0-9\$\{\}][a-zA-Z_0-9\$\{\}]*\.[a-zA-Z_0-9\$\{\}][a-zA-Z_0-9\$\{\}]*[ \n\t\r\n][ \n\t\r\n]*\(auto\|direct\|trickle\)*\([ \n\t\r\n][ \n\t\r\n]*\)*as\)/\1\2 \/\*\+ LABEL\(${SUMMARY_NAME}\) \*\/ /gI" |
     sed -z "s/\([ \n\t\r\n]\)\(create[ \n\t\r\n][ \n\t\r\n]*local[ \n\t\r\n][ \n\t\r\n]*temp\)\(orary\)*\([ \n\t\r\n][ \n\t\r\n]*table[ \n\t\r\n][ \n\t\r\n]*\(if[ \n\t\r\n][ \n\t\r\n]*not[ \n\t\r\n][ \n\t\r\n]*exists[ \n\t\r\n][ \n\t\r\n]*\)*[a-zA-Z_0-9\$\{\}][a-zA-Z_0-9\$\{\}]*[ \n\t\r\n][ \n\t\r\n]*on[ \n\t\r\n][ \n\t\r\n]*commit[ \n\t\r\n][ \n\t\r\n]*preserve[ \n\t\r\n][ \n\t\r\n]*rows[ \n\t\r\n][ \n\t\r\n]*\(auto\|direct\|trickle\)*\([ \n\t\r\n][ \n\t\r\n]*\)*as\)/\0 \/\*\+ LABEL\(${SUMMARY_NAME}\) \*\/ /gI" |
#    sed -z "s/\([ \n\t\r\n]\)\(create[ \n\t\r\n][ \n\t\r\n]*local[ \n\t\r\n][ \n\t\r\n]*temp\)\(orary\)*\([ \n\t\r\n][ \n\t\r\n]*table[ \n\t\r\n][ \n\t\r\n]*[a-zA-Z_0-9\$\{\}][a-zA-Z_0-9\$\{\}]*[ \n\t\r\n][ \n\t\r\n]*on[ \n\t\r\n][ \n\t\r\n]*commit[ \n\t\r\n][ \n\t\r\n]*preserve[ \n\t\r\n][ \n\t\r\n]*rows[ \n\t\r\n][ \n\t\r\n]*as\)/\0 \/\*\+ LABEL\(${SUMMARY_NAME}\) \*\/ /gI" |
     sed -z "s/\([ \n\t\r\n\(]\)\(insert\|update\|delete\|merge\)\([ \n\t\r\n][ \n\t\r\n]*\)\(\/\*+ *\)\([a-zA-Z,][a-zA-Z,]*\)\( *\*\/\)/\1\2\3 \/\*+ LABEL\(${SUMMARY_NAME}\), \5  \*\/ /gI" | 
     sed -z "s/\([ \n\t\r\n\(]\)\(insert\|merge\)\([ \n\t\r\n][ \n\t\r\n]*\)\(into\)/\1\2\3 \/\*+ LABEL\(${SUMMARY_NAME}\) \*\/ \4/gI" |
     sed -z "s/\([ \n\t\r\n\(]\)\(delete\)\([ \n\t\r\n][ \n\t\r\n]*\)\(from\)/\1\2\3 \/\*+ LABEL\(${SUMMARY_NAME}\) \*\/ \4/gI" |
#    sed -z "s/\([ \n\t\r\n\(]\)\(select\)\([ \n\t\r\n][ \n\t\r\n]*\)\([a-zA-Z0-9'\*]\)/\1\2\3 \/\*+ LABEL\(${SUMMARY_NAME}\) \*\/ \4/gI" |
     sed -z "s/\([ \n\t\r\n\(]\)\(update\)\([ \n\t\r\n][ \n\t\r\n]*\)\([a-zA-Z0-9_\$\{\}][a-zA-Z0-9_\$\{\}]*\)/\1\2\3 \/\*+ LABEL\(${SUMMARY_NAME}\) \*\/ \4/gI" >> ${v_temp_script}

     echo ''                                    >> ${v_temp_script}
     echo '!EOF'                                >> ${v_temp_script}
     echo ''                                    >> ${v_temp_script}

     . ${v_temp_script}
     Func_Grep_Error_Log ${LOG_FILE}
     v_error_message="${ERROR_MESSAGE}"
     v_return_code="${RETURN_CODE}"

     #Func_Delete_File ${v_temp_script}

     ERROR_MESSAGE="${v_error_message}"
     RETURN_CODE="${v_return_code}"
     return ${v_return_code}
 }

#********************************************************************************
# Function Name        : Func_Get_DML_Record_VCDM
# Function Description : get number from DML statement
# Parameter            : 1. <TABLE_SCHEMA>.<TABLE_NAME>
# Date                 : 27-11-2024
# Note                 : require log after DML statement before append next step
#********************************************************************************
Func_Get_DML_Record_VCDM()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo "${1}" | cut -f2 -d'.'`

    #v_total_record=$(tail -8 ${LOG_FILE} | grep -Poz '(?s)OUTPUT.+?\n(?=\n)' | head -3 | grep -Po '[0-9][0-9]*')
    #v_total_record=$(cat ${LOG_FILE} | grep -Poz '(?s)OUTPUT.+?\n(?=\n)'| tail -5 |head -3  | grep -Po '[0-9][0-9]*')

    v_total_record=$(cat ${LOG_FILE} | grep -Poz '(?s)(#FINAL_DML.+?)OUTPUT.+?\n(?=\n)' | grep -Poz '(?s)OUTPUT.+?\n(?=\n)' | grep -Po ' ([0-9][0-9]*)' | awk '{sum+=$0;}END{print sum;}')
    if [[ ${v_total_record} -eq 0 ]]
    then
        v_total_record=$(cat ${LOG_FILE} | grep -Poz '(?s)OUTPUT.+?\n(?=\n)' | grep -Poz '(?s)OUTPUT.+?\n(?=\n)' | grep -Po ' ([0-9][0-9]*)' | awk '{sum+=$0;}END{print sum;}')
    fi

    v_return_code=$?
	
    Func_Write_Log_Header "get record from DML statement of ${v_schema_name}.${v_table_name}"
	
	if [[ ${v_return_code} -eq 0 ]]
    then
        Func_Write_Log_Message "Total record found: ${v_total_record}"
    fi

    RESULT_VALUE="${v_total_record}"
    ERROR_MESSAGE=""
    RETURN_CODE=""
    return ${v_return_code}
}


#********************************************************************************
# Function Name        : Func_Get_Table_Record
# Function Description : Count record from the table
# Parameter            : 1. <TABLE_SCHEMA>.<TABLE_NAME>
#                        2. <FILTER_CONDITION> [optional parameter]
 # Date     	 	   : 10-07-2024
#********************************************************************************
Func_Get_Table_Record_VCDM()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo "${1}" | cut -f2 -d'.'`
    v_filter_condition="${2}"
    v_error_message=''
    v_return_code=0
    v_total_record=0

    if [[ "${v_filter_condition}" != "" ]]
    then
        v_filter_condition="WHERE ${v_filter_condition}"
    fi

    Func_Write_Log_Header "Count record from table ${v_schema_name}.${v_table_name} ${v_filter_condition}"
	
    v_total_record=`vsql --host="${VCDMSQL_HOST}" --port="${VCDMSQL_PORT}" --username="${VCDMSQL_USER}" --dbname="${VCDMSQL_DATABASE}" -w "${VCDMSQL_PASSWORD}" -qtc "select count(1) from ${v_schema_name}.${v_table_name} ${v_filter_condition};" 2>> ${LOG_FILE} | head -1 | awk -F' ' '{print $NF}'`
    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    if [[ ${v_return_code} -eq 0 ]]
    then
        Func_Write_Log_Message "Total record found: ${v_total_record}"
    fi

    RESULT_VALUE="${v_total_record}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*********************************************************************************
# Function Name : Func_SQL_Handler
# Description   : Execute SQL script
# Parameter     : 1. SQL script name
#*********************************************************************************
Func_SQL_Handler_VCDM()
{
    v_script_name=`echo "${1}"`
	v_env=`echo "${2}"`
	
    echo "v_script_name=${v_script_name}"
    Func_Write_Log_Header "Execute script: ${v_script_name}"

    v_temp_script=`echo "${v_script_name}" | awk -F\/ '{print $NF}'`
    v_temp_script="${PATH_TEMP_DIR}/$$_${v_temp_script}"
    #> ${v_temp_script}

    

    if [[ "${v_env}" == 'AEP' ]]
    then		
     echo 'vsql -f ${v_script_name}' >> ${v_temp_script}
	else 
	 echo 'vsql --host="${VCDMSQL_HOST}" --port="${VCDMSQL_PORT}" --username="${VCDMSQL_USER}" --dbname="${VCDMSQL_DATABASE}" -w "${VCDMSQL_PASSWORD}" -f ${v_script_name}'  >> ${v_temp_script} 
	fi

    . ${v_temp_script}
    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"

    Func_Delete_File ${v_temp_script}

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#*********************************************************************************
# Function Name : Func_Describe_TableDatamart
# Description   : Describe table
# Parameter     : 1. <DATABASE_SCHEMA>.<TABLE_NAME>
#*********************************************************************************
Func_Describe_TableVCDM()
{
    v_schema_name=`echo "${1}" | cut -f1 -d'.'`
    v_table_name=`echo "${1}" | cut -f2 -d'.'`
    v_table_desc=''
    v_error_message=''
    v_return_code=0

    v_table_desc=`vsql --host="${VCDMSQL_HOST}" --port="${VCDMSQL_PORT}" --username="${VCDMSQL_USER}" --dbname="${VCDMSQL_DATABASE}" -w "${VCDMSQL_PASSWORD}" -c "\d+ ${v_schema_name}.${v_table_name}" 2>> ${LOG_FILE} |tr '[A-Z]' '[a-z]'`
    
	#echo "vsql --host="${VCDMSQL_HOST}" --port="${VCDMSQL_PORT}" --username="${VCDMSQL_USER}" --dbname="${VCDMSQL_DATABASE}" -w "${VCDMSQL_PASSWORD}" -c "\d+ ${v_schema_name}.${v_table_name}""
     

	v_last_return=$?
	
    Func_Grep_Error_Log ${LOG_FILE}
    v_error_message="${ERROR_MESSAGE}"
    v_return_code="${RETURN_CODE}"
	
    if [[ ( ${v_last_return} -ne 0 ) && ( ${v_return_code} -eq 0 ) ]]
    then
        v_error_message=`tail -1 ${LOG_FILE}`
        v_return_code=9
    fi

    RESULT_VALUE="${v_table_desc}"
    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}																				   
