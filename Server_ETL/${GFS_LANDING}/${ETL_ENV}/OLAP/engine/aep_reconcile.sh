#aep_reconcile.sh
#> aep_reconcile.test; vi aep_reconcile.test;ksh aep_reconcile.test -job IM2VC_DWO_CBS_CDR_OSYLOWBAL -bd 20210601
#> aep_reconcile.sh; vi aep_reconcile.sh;ksh aep_reconcile.sh -job IM2VC_DWO_CBS_CDR_SYLOWBAL -bd 20210630
##################################################################################################
#
# DESCRIPTION  : Scripts reconcile data
# AUTHOR       : Khachonrpop Wongphakam
# CREATED DATE : 2021-06-07
# USAGE        : ksh aep_reconcile.sh -job [PROCESS_NAME] -bd [BUDATE]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2021-06-07   Khachornpop W. : First creation
# 2021-07-07   Sunisa N.      : Fix bug - step assign value to SOURCE_SQL,TARGET_SQL 
#                                       - step check output format to support negative number
# 2021-08-20   Sunisa N.      : Fix bug - func mysql_update_log_pattern : add condition config_id
# 2021-09-16   Sunisa N.      : Fix bug - func reconcile_pattern_03 : add config_id for calculate reconcile_lasted_value
# 2021-10-10   Sunisa N.      : Add error_handling_html to email alert
# 2022-03-18   Sunisa N.      : Add schedule_type,schedule_day to filter reconcile scenario
# 2022-11-15   Pattarinnapas D.      : Modify Email reconcile
# 2022-11-17   Sunisa N.      : Fix bug : check reconcile status all step
##################################################################################################

##################################################################################################
# LOAD Config file
##################################################################################################
umask 000 # same like chmod 777
set -o pipefail #capture fail status from previous command during use '|'

HOME_SCRIPT=""
if [ -z ${PATH_ENGINE} ];then # PATH_ENGINE derived from OLAP
    HOME_SCRIPT=$(dirname $0)
else
    HOME_SCRIPT=${PATH_ENGINE}
fi
cd ${HOME_SCRIPT}
PROGRAM_CONFIG=${HOME_SCRIPT}/aep_reconcile.conf
if [ -f ${PROGRAM_CONFIG} ];then
    . ${PROGRAM_CONFIG}
else
    echo "ERROR: ${PROGRAM_CONFIG} not found."
    return 8
fi

##################################################################################################
# DESCRIPTION  : COMMON FUNCTION USE IN SCRIPTS
##################################################################################################
#region
iecho()
{
    #[2014-07-04 23:23:23] Test string
    RED='\033[0;31m' #red color for text
    NC='\033[0m' # No Color
    echo "$@" | grep -e "ERROR" -e "FAIL" >/dev/null
    if [ $? -eq 0 ];then
        echo -e "$(date +"[%Y-%m-%d %H:%M:%S]") ${RED}$@${NC}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    else
        echo -e "$(date +"[%Y-%m-%d %H:%M:%S]") $@" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    fi
}

vsql_cmd()
{
    sql_input="${1}"
    echo "${sql_input}" >> ${log_detail} 2>&1
    #vsql -h ${VERTICA_DBSERVER} -p ${VERTICA_DBPORT} -d ${VERTICA_DBNAME} -U ${VERTICA_DBUSER} -w ${VERTICA_DBPASS} -At --set "AUTOCOMMIT=on" -c "${sql_input}"
	vsql -h ${VERTICA_DBSERVER} -p ${VERTICA_DBPORT} -d ${VERTICA_DBNAME} -U ${VERTICA_DBUSER} -k vertica -K ${KERBEROS_SERVER} -At --set "AUTOCOMMIT=on" -c "${sql_input}"
}

#vsql_sqlfile()
#{
#    sql_file="${1}"
#    echo "sql_file=${sql_file}" >> ${log_detail} 2>&1
#    vsql -h ${VERTICA_DBSERVER} -p ${VERTICA_DBPORT} -d ${VERTICA_DBNAME} -U ${VERTICA_DBUSER} -w ${VERTICA_DBPASS} -At --set "AUTOCOMMIT=on" --set "ON_ERROR_STOP=on" -f "${sql_file}"
#}

impala_cmd()
{
    # "-B" remove table line in ouput
    # "--quiet" Disables verbose output.
    sql_input="${1}"
    impala_option="${2}"
    echo "${sql_input}" >> ${log_detail} 2>&1
    #impala-shell -i ${IMPALA_DBSERVER} -u ${IMPALA_DBUSER} -d ${IMPALA_DBNAME} ${impala_option} -q "${sql_input}"
	impala-shell -i ${IMPALA_DBSERVER} -u ${IMPALA_DBUSER} -d ${IMPALA_DBNAME} -k ${impala_option} -q "${sql_input}"
}

mysql_cmd()
{
    # "-N" option for retrun only query ouput
    sql_input="${1}"
    mysql_option="$2"
    echo "${sql_input}" >> ${log_detail} 2>&1
    mysql -h ${MYSQL_DBSERVER} -u ${MYSQL_DBUSER} -D ${MYSQL_DBNAME} ${mysql_option} -e "${sql_input}"
    #mysql -h 10.94.166.92 -u aepprod -D aepprod
}

mysql_insert_log_pattern()
{
    insert_sql_cmd="$@"
    mysql_cmd "${insert_sql_cmd}" >> ${log_detail} 2>&1
    if [ $? -ne 0 ];then
        iecho "  WARNING: Can not insert log table MySQL:aepprod.aep_reconcile_process_log"
    fi
}

mysql_update_log_pattern()
{
    set_sql_cmd="$@"
    mysql_sql_update_log="
    UPDATE aepprod.aep_reconcile_process_log
    ${set_sql_cmd}
    WHERE process_name='${PROCESS_NAME}'
    and reconcile_pattern='${RECONCILE_PATTERN}'
    and start_dttm='${LOG_START_DTTM}'
    and config_id=${CONFIG_ID};"
    mysql_cmd "${mysql_sql_update_log}" >> ${log_detail} 2>&1
    if [ $? -ne 0 ];then
        iecho "  WARNING: Can not update log table MySQL:aepprod.aep_reconcile_process_log"
    fi
}
#endregion
##################################################################################################
# DESCRIPTION  : Function Reconcile
##################################################################################################
execute_target_sql()
{
    #region
    INPUT_TARGET_CONN="${1}"
    INPUT_TARGET_SQL="${2}"
    OUTPUT_TARGET_SQL="${3}"

    #iecho "${INPUT_TARGET_SQL}"
    iecho "Execute Target SQL:${INPUT_TARGET_CONN}:${INPUT_TARGET_SQL}"
    if [ "${INPUT_TARGET_CONN}" == "VERTICA" ];then
        vsql_cmd "${INPUT_TARGET_SQL}" > ${OUTPUT_TARGET_SQL} 2>${OUTPUT_TARGET_SQL}.error #Write only error output
        if [ $? -ne 0 ];then
            iecho "ERROR: Target SQL error, see error ${OUTPUT_TARGET_SQL}.error"
            return 8 #exit function
        fi
    elif [ "${INPUT_TARGET_CONN}" == "IMPALA" ];then
        impala_cmd "${INPUT_TARGET_SQL}" "-B --quiet" > ${OUTPUT_TARGET_SQL} 2>${OUTPUT_TARGET_SQL}.error #Write only error output
        if [ $? -ne 0 ];then
            iecho "ERROR: Target SQL error, see error ${OUTPUT_TARGET_SQL}.error"
            return 8 #exit function
        fi
    else
        iecho "ERROR: TARGET_CONNECTION = ${TARGET_CONN} not found in system"
        return 8
    fi
    return 0
    #endregion
}

reconcile_pattern_01() # compare source and target
{
    #region
    INPUT_SOURCE_CONN="${1}"
    INPUT_SOURCE_SQL="${2}"
    INPUT_TARGET_CONN="${3}"
    INPUT_TARGET_SQL="${4}"
    OUTPUT_SOURCE_SQL="${5}"
    OUTPUT_TARGET_SQL="${6}"

    LOG_START_DTTM=$(date +'%Y-%m-%d %H:%M:%S')
    RECONCILE_STATUS="In progress"
    RECONCILE_PATTERN='01 Compare source and target'

    mysql_sql_log="
    INSERT INTO aepprod.aep_reconcile_process_log (process_name         ,business_date                  ,reconcile_pattern      ,reconcile_status       ,source_connection      ,source_sql                     ,target_connection      ,target_sql                     ,config_id      ,last_update_by         ,scenario_name                ,process_start_dttm             ,start_dttm         ,execution_id)
                                            VALUES('${PROCESS_NAME}'    ,'${BUSINESSDATEYYYY_MM_DD}'    ,'${RECONCILE_PATTERN}' ,'${RECONCILE_STATUS}'  ,'${INPUT_SOURCE_CONN}' ,'${INPUT_SOURCE_SQL//\'/\\\'}' ,'${INPUT_TARGET_CONN}' ,'${INPUT_TARGET_SQL//\'/\\\'}' ,'${CONFIG_ID}' ,'${LAST_UPDATE_BY}'    ,'${DESCRIPTION//\'/\\\'}'  ,'${LOG_PROCESS_START_DTTM}'    ,'${LOG_START_DTTM}',${EXECUTION_ID});
    "

    mysql_insert_log_pattern "${mysql_sql_log}"
    #iecho "  Execute Source SQL:${INPUT_SOURCE_CONN}:${INPUT_SOURCE_SQL}"
    if [ "${INPUT_SOURCE_CONN}" == "VERTICA" ];then
        vsql_cmd "${INPUT_SOURCE_SQL}" > ${OUTPUT_SOURCE_SQL} 2>${OUTPUT_SOURCE_SQL}.error #Write only error output
        if [ $? -ne 0 ];then
            iecho "  ERROR: Source SQL error, see error ${OUTPUT_SOURCE_SQL}.error"
            return 8 #exit function
        fi
    elif [ "${INPUT_SOURCE_CONN}" == "IMPALA" ];then
        impala_cmd "${INPUT_SOURCE_SQL}" "-B --quiet" > ${OUTPUT_SOURCE_SQL} 2>${OUTPUT_SOURCE_SQL}.error #Write only error output
        if [ $? -ne 0 ];then
            iecho "  ERROR: Source SQL error, see error ${OUTPUT_SOURCE_SQL}.error"
            return 8 #exit function
        fi
    else
        iecho "ERROR: SOURCE_CONNECTION = ${SOURCE_CONN} not found in system"
        return 8
    fi

    #Compare value => 1000.00 vs 1000.000 = diff
    # 'A001' vs 'A001' = diff
    diff ${OUTPUT_SOURCE_SQL} ${OUTPUT_TARGET_SQL} >> ${log_process} 2>&1
    if [ $? -ne 0 ];then
        iecho "  ERROR: Compare result source and target not match"
        iecho "  OUTPUT_SOURCE_SQL  : ${OUTPUT_SOURCE_SQL}"
        iecho "  OUTPUT_TARGET_SQL  : ${OUTPUT_TARGET_SQL}"
        return 8 #exit function
    fi
    iecho "  Compare result: PASS"
    return 0
    #endregion
}
reconcile_pattern_02() # compare threshold value
{
    #region
    INPUT_TARGET_CONN="${1}"
    INPUT_TARGET_SQL="${2}"
    INPUT_TARGET_VALUE_ACCEPT_MIN="${3}"
    INPUT_TARGET_VALUE_ACCEPT_MAX="${4}"
    INPUT_TARGET_VALUE_WARNING_MIN="${5}"
    INPUT_TARGET_VALUE_WARNING_MAX="${6}"
    OUTPUT_TARGET_SQL="${7}"

    LOG_START_DTTM=$(date +'%Y-%m-%d %H:%M:%S')
    RECONCILE_STATUS="In progress"
    RECONCILE_PATTERN='02 Compare target value'
    mysql_sql_log="
    INSERT INTO aepprod.aep_reconcile_process_log (process_name         ,business_date                  ,reconcile_pattern      ,reconcile_status       ,target_connection      ,target_sql                     ,target_threshold_value_min         ,target_threshold_value_max         ,target_threshold_value_min_warning     ,target_threshold_value_max_warning ,config_id          ,last_update_by         ,scenario_name                ,process_start_dttm             ,start_dttm             ,execution_id)
                                            VALUES('${PROCESS_NAME}'    ,'${BUSINESSDATEYYYY_MM_DD}'    ,'${RECONCILE_PATTERN}' ,'${RECONCILE_STATUS}'  ,'${INPUT_TARGET_CONN}' ,'${INPUT_TARGET_SQL//\'/\\\'}' ,'${INPUT_TARGET_VALUE_ACCEPT_MIN}' ,'${INPUT_TARGET_VALUE_ACCEPT_MAX}' ,'${INPUT_TARGET_VALUE_WARNING_MIN}'    ,'${INPUT_TARGET_VALUE_WARNING_MAX}'  ,'${CONFIG_ID}'   ,'${LAST_UPDATE_BY}'    ,'${DESCRIPTION//\'/\\\'}'  ,'${LOG_PROCESS_START_DTTM}'    ,'${LOG_START_DTTM}'    ,${EXECUTION_ID});
    "
    mysql_insert_log_pattern "${mysql_sql_log}"

    #check result
    if [ $(wc -l < ${OUTPUT_TARGET_SQL} ) -ne 1 ];then
        iecho "  ERROR: Output must return in single value"
        iecho "  OUTPUT_TARGET_SQL=${OUTPUT_TARGET_SQL}"
        return 8
    fi
    sql_output_value=$(cat ${OUTPUT_TARGET_SQL})

    #if ! [[ "${sql_output_value}" =~ ^[0-9]+([.][0-9]+)?$ ]];then
    echo "${sql_output_value}"
    if ! [[ "${sql_output_value}" =~ ^(-)?[0-9]+([.][0-9]+)?$ ]];then
        iecho "  ERROR: Output value ${sql_output_value} is not number."
        iecho "  OUTPUT_TARGET_SQL  : ${OUTPUT_TARGET_SQL}"
        iecho "  INPUT_TARGET_SQL   : ${INPUT_TARGET_SQL}"
        return 8
    fi

    #compare value
    sql_compare="
    SELECT 'ACCEPT_PASS',${sql_output_value}
           ,${INPUT_TARGET_VALUE_ACCEPT_MIN/NOT_SET/NULL},${INPUT_TARGET_VALUE_ACCEPT_MAX/NOT_SET/NULL}
    FROM (SELECT 1)A
    WHERE ${sql_output_value} >= ${INPUT_TARGET_VALUE_ACCEPT_MIN/NOT_SET/${sql_output_value}}
    and ${sql_output_value} <= ${INPUT_TARGET_VALUE_ACCEPT_MAX/NOT_SET/${sql_output_value}}
    and '${INPUT_TARGET_VALUE_ACCEPT_MIN}${INPUT_TARGET_VALUE_ACCEPT_MAX}' <> 'NOT_SETNOT_SET'
    union
    SELECT 'WARNING_PASS',${sql_output_value}
           ,${INPUT_TARGET_VALUE_WARNING_MIN/NOT_SET/NULL},${INPUT_TARGET_VALUE_WARNING_MAX/NOT_SET/NULL}
    FROM (SELECT 1)A
    WHERE ${sql_output_value} >= ${INPUT_TARGET_VALUE_WARNING_MIN/NOT_SET/${sql_output_value}}
    and ${sql_output_value} <= ${INPUT_TARGET_VALUE_WARNING_MAX/NOT_SET/${sql_output_value}}
    and '${INPUT_TARGET_VALUE_WARNING_MIN}${INPUT_TARGET_VALUE_WARNING_MAX}' <> 'NOT_SETNOT_SET'
    "
    mysql_cmd "${sql_compare}" "-N" > ${log_detail}.getstatusaccept 2>${OUTPUT_TARGET_SQL}.error #Write only error output
    if [ $? -ne 0 ];then
        iecho "  ERROR: Compare threshold SQL error, see error ${OUTPUT_TARGET_SQL}.error"
        return 8 #exit function
    fi
    if [ $(grep "ACCEPT_PASS" ${log_detail}.getstatusaccept | wc -l ) -eq 1 ];then
        iecho "  Compare result: PASS"
        return 0
    elif [ $(grep "WARNING_PASS" ${log_detail}.getstatusaccept | wc -l ) -eq 1 ];then
        iecho "  Compare result: WARNING"
        iecho "  Result SQL value                    : ${sql_output_value}"
        iecho "  TARGET_THRESHOLD_VALUE_MIN_WARNING  : ${INPUT_TARGET_VALUE_WARNING_MIN}"
        iecho "  TARGET_THRESHOLD_VALUE_MIN          : ${INPUT_TARGET_VALUE_ACCEPT_MIN}"
        iecho "  TARGET_THRESHOLD_VALUE_MAX          : ${INPUT_TARGET_VALUE_ACCEPT_MAX}"
        iecho "  TARGET_THRESHOLD_VALUE_MAX_WARNING  : ${INPUT_TARGET_VALUE_WARNING_MAX}"
        return 91
    else
        iecho "  ERROR: SQL result not match criteria"
        iecho "  Result SQL value                    : ${sql_output_value}"
        iecho "  TARGET_THRESHOLD_VALUE_MIN_WARNING  : ${INPUT_TARGET_VALUE_WARNING_MIN}"
        iecho "  TARGET_THRESHOLD_VALUE_MIN          : ${INPUT_TARGET_VALUE_ACCEPT_MIN}"
        iecho "  TARGET_THRESHOLD_VALUE_MAX          : ${INPUT_TARGET_VALUE_ACCEPT_MAX}"
        iecho "  TARGET_THRESHOLD_VALUE_MAX_WARNING  : ${INPUT_TARGET_VALUE_WARNING_MAX}"
        return 8
    fi

    #endregion
}
reconcile_pattern_03() # compare percent diff
{
    #region
    INPUT_TARGET_CONN="${1}"
    INPUT_TARGET_SQL="${2}"
    INPUT_TARGET_PERCENT_SET_ID="${3}"
    INPUT_TARGET_PERCENT_ACCEPT_DIFF="${4}"
    INPUT_TARGET_PERCENT_WARNING_DIFF="${5}"
    INPUT_TARGET_PERCENT_AVG_RECORD="${6}"
    INPUT_CONFIG_ID="${7}"
    OUTPUT_TARGET_SQL="${8}"

    LOG_START_DTTM=$(date +'%Y-%m-%d %H:%M:%S')
    RECONCILE_STATUS="In progress"
    RECONCILE_PATTERN='03 Compare target percent'
    mysql_sql_log="
    INSERT INTO aepprod.aep_reconcile_process_log (process_name         ,business_date                  ,reconcile_pattern      ,reconcile_status       ,target_connection      ,target_sql                     ,target_percent_avg_diff                ,target_percent_avg_diff_warning        ,target_percent_avg_periods             ,config_id      ,last_update_by         ,scenario_name                ,process_start_dttm             ,start_dttm         ,execution_id)
                                            VALUES('${PROCESS_NAME}'    ,'${BUSINESSDATEYYYY_MM_DD}'    ,'${RECONCILE_PATTERN}' ,'${RECONCILE_STATUS}'  ,'${INPUT_TARGET_CONN}' ,'${INPUT_TARGET_SQL//\'/\\\'}' ,'${INPUT_TARGET_PERCENT_ACCEPT_DIFF}'  ,'${INPUT_TARGET_PERCENT_WARNING_DIFF}' ,'${INPUT_TARGET_PERCENT_AVG_RECORD}'   ,'${CONFIG_ID}' ,'${LAST_UPDATE_BY}'    ,'${DESCRIPTION//\'/\\\'}'  ,'${LOG_PROCESS_START_DTTM}'    ,'${LOG_START_DTTM}',${EXECUTION_ID});
    "
    mysql_insert_log_pattern "${mysql_sql_log}"

    sql_output_value=$(cat ${OUTPUT_TARGET_SQL})

    iecho "  Get history value for previous ${INPUT_TARGET_PERCENT_AVG_RECORD:-default} business day."
    previous_bdday=${INPUT_TARGET_PERCENT_AVG_RECORD}
    if [ "${INPUT_TARGET_PERCENT_AVG_RECORD}" == "NOT_SET" ];then
        previous_bdday=7;
        iecho "  TARGET_PERCENT_AVG_RECORD is NOT_SET then use default value:7 "
    fi

    sql_get_avage_value="
    CREATE TEMPORARY TABLE reconcile_lasted_value as (
    SELECT process_name,business_date,reconcile_pattern,target_value as prev_target_value,process_start_dttm,reconcile_status
    FROM aepprod.aep_reconcile_process_log
    WHERE (process_name,config_id,business_date,process_start_dttm,reconcile_status) in (
        /*get lasted process*/
        select  process_name,config_id,business_date,max(process_start_dttm) as process_start_dttm,reconcile_status
        from aepprod.aep_reconcile_process_log
        where process_name='${PROCESS_NAME}'
        and reconcile_pattern='${RECONCILE_PATTERN}'
        and config_id='${INPUT_CONFIG_ID}'
        and business_date < DATE'${BUSINESSDATEYYYY_MM_DD}'
        group by 1,2,3,5
        )
    AND reconcile_pattern='${RECONCILE_PATTERN}'
    AND reconcile_status in ('PASS','WARNING')
    ORDER BY business_date desc
    LIMIT ${previous_bdday}
    );

    SELECT CONCAT(AVG(prev_target_value),'#'
        ,CASE WHEN abs(AVG(prev_target_value) - ${sql_output_value})/AVG(prev_target_value)*100.00 <= ${INPUT_TARGET_PERCENT_ACCEPT_DIFF}
                THEN 'PASS' ELSE 'ERROR' END,'#'
        ,CASE WHEN abs(AVG(prev_target_value) - ${sql_output_value})/AVG(prev_target_value)*100.00 <= ${INPUT_TARGET_PERCENT_WARNING_DIFF/NOT_SET/0}
                THEN 'PASS' ELSE 'ERROR' END,'#'
        /*,cast(abs(AVG(prev_target_value) - ${sql_output_value}) as decimal(18,2)),'#'*/
        ,abs(AVG(prev_target_value) - ${sql_output_value}),'#'
        ,cast(abs(AVG(prev_target_value) - ${sql_output_value})/AVG(prev_target_value)*100.00 as decimal(5,2)))                
    from reconcile_lasted_value;
    "

    mysql_cmd "${sql_get_avage_value}" "-N" > ${OUTPUT_TARGET_SQL}.sql_get_avage_value 2>${OUTPUT_TARGET_SQL}.error
    if [ $? -ne 0 ];then
        iecho "  ERROR: Get average value error, see error ${OUTPUT_TARGET_SQL}.error"
        return 8 
    fi
    output_average_value="$(cat ${OUTPUT_TARGET_SQL}.sql_get_avage_value)"
    if [ "${output_average_value}" == "NULL" ];then
        iecho "  WARNING: This is first time to run then no previous value to compare percent diff"
        return 0
    fi

    average_value=$(echo "${output_average_value}" | awk -F'#' '{print $1}')
    accept_diff_status=$(echo "${output_average_value}" | awk -F'#' '{print $2}')
    warning_diff_status=$(echo "${output_average_value}" | awk -F'#' '{print $3}')
    calculated_diff_value=$(echo "${output_average_value}" | awk -F'#' '{print $4}')
    calculated_percent_diff=$(echo "${output_average_value}" | awk -F'#' '{print $5}')
    if [ "${accept_diff_status}" == "PASS" ];then
        iecho "  Compare result: PASS"
        return 0
    elif [ "${warning_diff_status}" == "PASS" ];then
        iecho "  Compare result: PASS with warning"
        iecho "  Current SQL value          : ${sql_output_value}"
        iecho "  Average previous value     : ${average_value}"
        iecho "  calculated_diff_value      : ${calculated_diff_value}"
        iecho "  calculated_percent_diff    : ${calculated_percent_diff}"
        iecho "  TARGET_PERCENT_ACCEPT_DIFF : ${INPUT_TARGET_PERCENT_ACCEPT_DIFF}"
        iecho "  TARGET_PERCENT_WARNING_DIFF: ${INPUT_TARGET_PERCENT_WARNING_DIFF}"
        return 91
    else
        iecho "  ERROR: SQL value is not in range of TARGET_PERCENT_ACCEPT_DIFF and TARGET_PERCENT_WARNING_DIFF"
        iecho "  Current SQL value          : ${sql_output_value}"
        iecho "  Average previous value     : ${average_value}"
        iecho "  calculated_diff_value      : ${calculated_diff_value}"
        iecho "  calculated_percent_diff    : ${calculated_percent_diff}"
        iecho "  TARGET_PERCENT_ACCEPT_DIFF : ${INPUT_TARGET_PERCENT_ACCEPT_DIFF}"
        iecho "  TARGET_PERCENT_WARNING_DIFF: ${INPUT_TARGET_PERCENT_WARNING_DIFF}"
        return 8
    fi
    #endregion
}

send_mail_alert()
{
    INPUT_MAIL_LIST="${1}"

    maillist=$(echo "${INPUT_MAIL_LIST}"|grep .|sort|uniq)

    for mailownr in "${maillist}"
    do
        sql_alert="
        SELECT CONCAT(COALESCE(CAST(process_name AS CHAR),'-')
        ,'|',COALESCE(CAST(Reconcile_scenario AS CHAR),'-')
        ,'|',COALESCE(CAST(Status AS CHAR),'-')
        ,'|',COALESCE(CAST(Source_Value AS CHAR),'-')
        ,'|',COALESCE(CAST(Target_Value AS CHAR),'-')
        ,'|',COALESCE(CAST(calculated_percent_diff AS CHAR),'-')
        ,'|',COALESCE(CAST(target_threshold_value_min AS CHAR),'-')
        ,'|',COALESCE(CAST(target_threshold_value_max AS CHAR),'-')
        ,'|',COALESCE(CAST(target_percent_avg_diff AS CHAR),'-')
        ,'|',COALESCE(CAST(OWNER_EMAIL AS CHAR),'-')
        ,'|',COALESCE(CAST((case when STATUS <> 'PASS' then '#FF0000' /*red*/else '#000000'/*black*/ end)  AS CHAR),'')
        ,'|',COALESCE(ERROR_HANDLING_HTML,'-')
        ) as  txt
        from (
        select
         lg.process_name
        ,lg.config_id
        ,lg.scenario_name as Reconcile_scenario
        ,substr(max(CASE WHEN lg.reconcile_status = 'ERROR' THEN  CONCAT('3',lg.reconcile_status)
                         WHEN lg.reconcile_status = 'WARNING' THEN  CONCAT('2',lg.reconcile_status) 
                         ELSE  CONCAT('1',lg.reconcile_status) 
                    END),2) as Status
        ,max(lg.source_value) as source_value
        ,max(lg.target_value) as target_value
        ,max(lg.calculated_percent_diff) as calculated_percent_diff 
        ,coalesce(cfg.target_threshold_value_min ,cfg.target_threshold_value_min_warning ) as target_threshold_value_min
        ,coalesce(cfg.target_threshold_value_max ,cfg.target_threshold_value_max_warning ) as target_threshold_value_max
        ,coalesce(cfg.target_percent_avg_diff,cfg.target_percent_avg_diff_warning) as target_percent_avg_diff
        ,cfg.NOTIFICATION_FLAG
        ,cfg.OWNER_EMAIL
        ,cfg.ERROR_HANDLING_HTML
        FROM  aepprod.aep_reconcile_process_log as lg
        inner join aepprod.aep_reconcile_process_config as cfg
        on    lg.process_name = cfg.process_name
        and   lg.config_id = cfg.config_id
        
        where  lg.process_name = '${PROCESS_NAME}'
        and    lg.execution_id = '${EXECUTION_ID}'
        and    cfg.OWNER_EMAIL = '${mailownr}'
        group by 1,2,3,8,9,10,11,12,13) lg order by lg.config_id;
        "
        mysql_cmd "${sql_alert}" "-N" > ${log_detail}.export

    mailsubj="${PROCESS_STATUS} Reconcile process ${PROCESS_NAME} as of ${BUSINESSDATEYYYY_MM_DD}"
    message_body="Reconcilation for process ${PROCESS_NAME} is ${PROCESS_STATUS} , Please verify reconcile result as table below."
    message_footer=""


   htmlfile=/gfs_landing1/dtac/OLAP/log/reconcile/Mail_content_${PROCESS_NAME}.html
  (
    ##echo "From: dtac-BI <dtac-BI@dtac.co.th>"
    ##echo "To: ${ToMail}"
    ##echo "Cc: ${CcMail}"
    ##echo "Bcc:"
    ##echo "Subject: ${mailsubj}"
    ##echo "MIME-Version: 1.0"
    ##echo "Content-Type: text/html;"
    ##echo "Content-Disposition: inline"

    echo "<html>"
    echo "<head>"
    ########################## Style Sheet ##########################
    echo "<style>"
    echo "table, tr, td ,th { border: 1px solid black; border-collapse: collapse;}"
    echo "th, tr, td { padding: 2px; }"
    echo "strong { font-weight: bold; }"
    echo "</style>"

    echo "</head>"
    echo "<body>"
    echo "<strong>Dear All,</strong>"
    echo "<br/>"
    echo "<p style=\"font-family:'verdana';font-size: 12px\">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;${message_body}</p>"
    echo "<br/>"

    echo "<table style=\"margin-left: 25pt;width:90%\">"
    echo "<thead style=\"text-align: center\">"
    echo "  <tr style=\"background-color: #5DADE2; color: #FFFFFF\">"
    echo "      <th style=\"height:5px;width: 60px;font-size:12px\">Reconcile scenario</th>"
    echo "      <th style=\"height:5px;width: 20px;font-size:12px\">Status</th>"
    echo "      <th style=\"height:5px;width: 20px;font-size:12px\">Source Value</th>"
    echo "      <th style=\"height:5px;width: 10px;font-size:12px\">Target Value</th>"
    echo "      <th style=\"height:5px;width: 10px;font-size:12px\">Avg %Diff</th>"
    echo "      <th style=\"height:5px;width: 5px;font-size:12px\">Threshold Value Min</th>"
    echo "      <th style=\"height:5px;width: 5px;font-size:12px\">Threshold Value Max</th>"
    echo "      <th style=\"height:5px;width: 5px;font-size:12px\">Threshold Avg %Diff</th>"

    echo "  </tr>"
    echo "</thead>"

    echo "<tbody>"
    while read xLine
    do
        status=`echo "${xLine}" | awk -F"|" '{print $3}'`
        footer=`echo "${xLine}" | awk -F"|" '{print $12}'|sed 's/\\rn//g'`

        echo "<tr>"

        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$11";text-align:center\">"$2"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$11";text-align:center\">"$3"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$11";text-align:center\">"$4"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$11";text-align:center\">"$5"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$11";text-align:center\">"$6"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$11";text-align:center\">"$7"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$11";text-align:center\">"$8"</td>"}'
		echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$11";text-align:center\">"$9"</td>"}'

        echo "</tr>"

        if [ "${status}" == "ERROR" ]&&[ "${footer}" != "-" ]
        then
          if [ "z${message_footer}" != "z${footer}" ]
          then
            message_footer="${message_footer}${footer}"
          fi
        fi
    done < ${log_detail}.export

    echo "</tbody>"
    echo "</table>"

    echo "<p style=\"font-family:'verdana';font-size: 10px\">"
    echo "${message_footer}"
    echo "</p>"

    echo "<br/><br/>"
    echo "Best Regards,<br/>"
    echo "BI Data Management Team.<br/>"

    echo "</body>"
    echo "</html>"
  ) > ${htmlfile}

echo ${htmlfile}

mutt -e "my_hdr Content-Type: text/html" -s "${mailsubj}" "${mailownr}" -c "BIOperationSupportTeam@dtac.co.th; trueam.aepl2@tcs.com; chantanat.m@grpasc.com; tanaphat@inteltion.com;" -b "nathawoot.k@ppbk-it.com" < ${htmlfile}
#mutt -e "my_hdr Content-Type: text/html" -s "${mailsubj}" "${mailownr}" -c "BIOperationSupportTeam@dtac.co.th; TechMDTACAEP@TechMahindra.com; chantanat.m@grpasc.com;" -b "nathawoot.k@ppbk-it.com" < ${htmlfile}
#mutt -e "my_hdr Content-Type: text/html" -s "${mailsubj}" "sunisa@intelligence.co.th" -c "sunisa@intelligence.co.th" < ${htmlfile}

done
    
}
##################################################################################################
# GET ARGUMENT
##################################################################################################
#region
index=1
while [ ${index} -le $# ]
do
    eval "CMD=\${$index}"
    let index=index+1
    case ${CMD} in
          "-job" ) eval "PROCESS_NAME=\${$index}" ; let index=index+1 ;;
          "-bd" ) eval "BUSINESSDATEYYYYMMDD=\${$index}" ; let index=index+1 ;;
    esac
done
#endregion
##################################################################################################
# VALIDATE FORMAT PARAMETER
##################################################################################################
#region
PARAMETER_CHECK="NA"
if [ -z "${PROCESS_NAME}" ] ;then
   iecho "ERROR: Require parameter for -job"
   PARAMETER_CHECK=FAILED
fi
if [ -z "${BUSINESSDATEYYYYMMDD}" ] ;then
   iecho "ERROR: Require parameter for -bd in format YYYYMMDD"
   PARAMETER_CHECK=FAILED
fi
date -d${BUSINESSDATEYYYYMMDD} >/dev/null
if [ $? -ne 0 ] ;then
   iecho "ERROR: Date input is invalid"
   PARAMETER_CHECK=FAILED
fi

if [ "${PARAMETER_CHECK}" == "FAILED" ] ;then
   return 8
fi
#endregion
##################################################################################################
# INITIAL PROCESS-VARIABLE
##################################################################################################
#region
PROGRAM_NAME=$(basename $0)
CURRDATE=$(date +'%Y%m%d')
CURRDATEDTTM=$(date +'%Y%m%d%H%M%S')
STARTDATETIME=$(date +'%Y-%m-%d %H:%M:%S')
BUSINESSDATEYYYY_MM_DD=$(date -d${BUSINESSDATEYYYYMMDD} +'%Y-%m-%d')
typeset -i BUSINESSDAY=$(date -d${BUSINESSDATEYYYYMMDD} +'%d')
typeset -u BUSINESSWEEK=$(date -d${BUSINESSDATEYYYYMMDD} +'%a')
if [ ${BUSINESSDATEYYYYMMDD} -eq $(date -d"$(date -d"$(date -d"${BUSINESSDATEYYYYMMDD}" +'%Y%m01') + 1 months" +'%Y%m%d') - 1 days" +'%Y%m%d') ]; then
     BUSINESSEOM='EOM'
fi

LOG_PROCESS_PATH="${LOGPROCESSPATH}/${CURRDATE}"
LOG_DETAIL_PATH="${LOGDETAILPATH}/${CURRDATE}"
mkdir -p "${LOG_PROCESS_PATH}"
mkdir -p "${LOG_DETAIL_PATH}"
if [ $? -ne 0 ];then
    iecho "ERROR: Can not create ${LOG_DETAIL_PATH} with command mkdir -p ${LOG_DETAIL_PATH}"
    return 8
fi

log_process="${LOG_PROCESS_PATH}/${PROCESS_NAME}_${BUSINESSDATEYYYYMMDD}.log"
log_detail="${LOG_DETAIL_PATH}/${PROCESS_NAME}_${BUSINESSDATEYYYYMMDD}.${CURRDATEDTTM}.log"
#endregion

##################################################################################################
# INITIAL DERIVED OLAP VARIABLE if not set
##################################################################################################
#region
if [ -z ${DATE_DATE} ];then
    #if call by ksh then DATE_DATE will have no value
    DATE_DATE=${BUSINESSDATEYYYY_MM_DD}
fi
if [ -z ${EXECUTION_ID} ];then
    #if call by ksh then EXECUTION_ID will have no value
    xxx=$(date +%Y%m%d%H%M%S%s)
    yyy=${xxx:0:16} #substring 0-16
    EXECUTION_ID="50${yyy}"
fi
#endregion
##################################################################################################
# MAIN PROGRAM
##################################################################################################
#region
LOG_PROCESS_START_DTTM=$(date +'%Y-%m-%d %H:%M:%S')
mysql_sql_log="
INSERT INTO aepprod.aep_reconcile_process_log (process_name,execution_id,business_date,reconcile_pattern,reconcile_status,scenario_name,process_start_dttm,start_dttm)
VALUES('${PROCESS_NAME}',${EXECUTION_ID},'${BUSINESSDATEYYYY_MM_DD}','00 Main process','In progress','00 Main process','${LOG_PROCESS_START_DTTM}','${LOG_PROCESS_START_DTTM}');
"
mysql_cmd "${mysql_sql_log}" >> ${log_detail} 2>&1

if [ $? -ne 0 ];then
    iecho "WARNING: Can not insert log table MySQL:aepprod.aep_reconcile_process_log"
    echo "${mysql_sql_log}" >> ${log_detail} 2>&1
fi

iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
iecho "+             START RECONCILE PROCESS ($(basename $0))                  +"
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
iecho "INPUT PARAMETER"
iecho "    PROCESS NANE     : ${PROCESS_NAME}"
iecho "    BUSINESS DATE    : ${BUSINESSDATEYYYYMMDD}"
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
iecho "PROGRAM CONFIG   : ${PROGRAM_CONFIG}"
iecho "LOG PROCESS      : ${log_process}"
iecho "LOG DETAIL       : ${log_detail}"
iecho "TABLE CONFIG     : aepprod.aep_reconcile_process_config"
iecho "TABLE LOG        : aepprod.aep_reconcile_process_log"
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
#endregion

##################################################################################################
# READ CONFIG FROM MYSQL
##################################################################################################
#region
echo "Start read process config on MySQL" >> ${log_detail} 2>&1
sql_text="SELECT
            CONCAT(COALESCE(TRIM(process_name),''),'#',
                   COALESCE(TRIM(source_connection),''),'#',
                   COALESCE(TRIM(replace(replace(source_sql,char(13),' '),char(10),' ')),''),'#',
                   COALESCE(TRIM(target_connection),''),'#',
                   COALESCE(TRIM(replace(replace(target_sql,char(13),' '),char(10),' ')),''),'#',
                   COALESCE(TRIM(target_threshold_value_min_warning),''),'#',
                   COALESCE(TRIM(target_threshold_value_min),''),'#',
                   COALESCE(TRIM(target_threshold_value_max),''),'#',
                   COALESCE(TRIM(target_threshold_value_max_warning),''),'#',
                   COALESCE(TRIM(target_percent_avg_diff),''),'#',
                   COALESCE(TRIM(target_percent_avg_diff_warning),''),'#',
                   COALESCE(TRIM(target_percent_avg_periods),''),'#',
                   COALESCE(TRIM(last_update_by),''),'#',
                   COALESCE(TRIM(config_id),''),'#',
                   COALESCE(TRIM(replace(replace(scenario_name,char(13),' '),char(10),' ')),''),'#',
                   COALESCE(TRIM(update_dttm),''),'#',
                   COALESCE(TRIM(NOTIFICATION_FLAG),''),'#',
                   COALESCE(TRIM(OWNER_EMAIL),'oper;/*mail_oper*/')) AS OUTPUT_SQL

          FROM aepprod.aep_reconcile_process_config
          WHERE active_flag='Y'
          AND process_name='${PROCESS_NAME}'
          AND ((COALESCE(schedule_type,'D') = 'D' 
                AND (FIND_IN_SET(${BUSINESSDAY},schedule_day) > 0 
                 OR  FIND_IN_SET('${BUSINESSEOM:-NA}',schedule_day) > 0 
                 OR  COALESCE(schedule_day,'ALL') = 'ALL'))
           OR  (COALESCE(schedule_type,'D') = 'W' 
                AND (FIND_IN_SET('${BUSINESSWEEK}',schedule_day) > 0 
                 OR  COALESCE(schedule_day,'ALL') = 'ALL')))
"
OUTPUT_PROCESS_CONFIG=${log_detail}.output_process_config
mysql_cmd "${sql_text}" "-N" > ${OUTPUT_PROCESS_CONFIG} 2>${OUTPUT_PROCESS_CONFIG}.error #Write only error output into .error
if [ $? -ne 0 ];then
    iecho "ERROR: Unable to get config from MySQL"
    iecho "  MySQL error file : ${OUTPUT_PROCESS_CONFIG}.error"
    cat ${OUTPUT_PROCESS_CONFIG}.error
    return 8
elif [ $(wc -l < ${OUTPUT_PROCESS_CONFIG}) -eq 0 ];then
    iecho "WARNING: Not found ${PROCESS_NAME} in MySQL aepprod.aep_reconcile_process_config"
    return 0 
fi
echo "  Output process config ${OUTPUT_PROCESS_CONFIG}" >> ${log_detail} 2>&1

PROCESS_STATUS="PASS"
PROCESS_MAIL_ALERT="N"
PROCESS_MAIL_LIST=""
let index=0
while read rline
do
    #### INITIAL VARIABLE FOR EACH LOOP
    let index=${index}+1
    SOURCE_CONN="NOT_SET"
    SOURCE_SQL="NOT_SET"
    TARGET_CONN="NOT_SET"
    TARGET_SQL="NOT_SET"
    TARGET_VALUE_WARNING_MIN="NOT_SET"
    TARGET_VALUE_ACCEPT_MIN="NOT_SET"
    TARGET_VALUE_ACCEPT_MAX="NOT_SET"
    TARGET_VALUE_WARNING_MAX="NOT_SET"
    TARGET_PERCENT_ACCEPT_DIFF="NOT_SET"
    TARGET_PERCENT_WARNING_DIFF="NOT_SET"
    TARGET_PERCENT_AVG_RECORD="NOT_SET"
    LAST_UPDATE_BY="NOT_SET"
    CONFIG_ID="NOT_SET"
    DESCRIPTION="NOT_SET"

    PATTERN_01_FLAG="NOT_SET"
    PATTERN_02_FLAG="NOT_SET"
    PATTERN_03_FLAG="NOT_SET"

    #### READ CONFIG VALUE
    PROCESS_NAME=${PROCESS_NAME}
    SOURCE_CONN=$(echo ${rline} | awk -F'#' '{print $2}')
    #SOURCE_SQL=$(echo ${rline} | awk -F'#' '{print $3}')
    SOURCE_SQL="`echo \"${rline}\"| awk -F'#' '{print $3}'`"
    TARGET_CONN=$(echo ${rline} | awk -F'#' '{print $4}')
    #TARGET_SQL=$(echo ${rline} | awk -F'#' '{print $5}')
    TARGET_SQL="`echo \"${rline}\"| awk -F'#' '{print $5}'`"
    TARGET_VALUE_WARNING_MIN=$(echo ${rline} | awk -F'#' '{print $6}')
    TARGET_VALUE_ACCEPT_MIN=$(echo ${rline} | awk -F'#' '{print $7}')
    TARGET_VALUE_ACCEPT_MAX=$(echo ${rline} | awk -F'#' '{print $8}')
    TARGET_VALUE_WARNING_MAX=$(echo ${rline} | awk -F'#' '{print $9}')
    TARGET_PERCENT_ACCEPT_DIFF=$(echo ${rline} | awk -F'#' '{print $10}')
    TARGET_PERCENT_WARNING_DIFF=$(echo ${rline} | awk -F'#' '{print $11}')
    TARGET_PERCENT_AVG_RECORD=$(echo ${rline} | awk -F'#' '{print $12}')
    TARGET_PERCENT_SET_ID=$(echo ${rline} | awk -F'#' '{print $13}')
    CONFIG_ID=$(echo ${rline} | awk -F'#' '{print $14}')
    DESCRIPTION=$(echo ${rline} | awk -F'#' '{print $15}')
    RECONCILE_ALERT=$(echo ${rline} | awk -F'#' '{print $17}')
    RECONCILE_OWNER=$(echo ${rline} | awk -F'#' '{print $18}')
    iecho "Read config_id = ${CONFIG_ID} : ${DESCRIPTION}"
    #Set to NOT_SET, to Prevent BUG cause from empty string
    { # use set command to capure value in variable into log file
    iecho "  Get variable config" >> ${log_detail} 2>&1
    set -x
    SOURCE_CONN=${SOURCE_CONN:=NOT_SET}
    SOURCE_SQL=${SOURCE_SQL:=NOT_SET}
    TARGET_CONN=${TARGET_CONN:=NOT_SET}
    TARGET_SQL=${TARGET_SQL:=NOT_SET}
    TARGET_VALUE_WARNING_MIN=${TARGET_VALUE_WARNING_MIN:=NOT_SET}
    TARGET_VALUE_ACCEPT_MIN=${TARGET_VALUE_ACCEPT_MIN:=NOT_SET}
    TARGET_VALUE_ACCEPT_MAX=${TARGET_VALUE_ACCEPT_MAX:=NOT_SET}
    TARGET_VALUE_WARNING_MAX=${TARGET_VALUE_WARNING_MAX:=NOT_SET}
    TARGET_PERCENT_ACCEPT_DIFF=${TARGET_PERCENT_ACCEPT_DIFF:=NOT_SET}
    TARGET_PERCENT_WARNING_DIFF=${TARGET_PERCENT_WARNING_DIFF:=NOT_SET}
    TARGET_PERCENT_AVG_RECORD=${TARGET_PERCENT_AVG_RECORD:=NOT_SET}
    CONFIG_ID=${CONFIG_ID:=NOT_SET}
    DESCRIPTION=${DESCRIPTION:=NOT_SET}
    set +x
    } >> ${log_detail} 2>&1
#endregion
    
    #### VALIDATE INCORRECT CONFIG ####
    if [[ "${TARGET_CONN}${TARGET_SQL}" == *"NOT_SET"* ]];then
        iecho "ERROR: Must set value for TARGET_CONN and TARGET_SQL"
        PROCESS_STATUS="ERROR"
        continue
    fi

    if [[ "${CONFIG_ID}" == *"NOT_SET"* ]];then
        iecho "ERROR: Must set value for CONFIG_ID"
        PROCESS_STATUS="ERROR"
        continue
    fi

    #### FIND RECONCILE PATTERN ####
    if [[ "${SOURCE_CONN}${SOURCE_SQL}" != *"NOT_SET"* ]];then
        PATTERN_01_FLAG="Y" #check source vs target
    fi
    if [[ "${TARGET_VALUE_ACCEPT_MIN}${TARGET_VALUE_ACCEPT_MAX}${TARGET_VALUE_WARNING_MIN}${TARGET_VALUE_WARNING_MAX}" != "NOT_SETNOT_SETNOT_SETNOT_SET"  ]];then
        PATTERN_02_FLAG="Y" #check threshold
    fi
    if [[ "${TARGET_PERCENT_ACCEPT_DIFF}${TARGET_PERCENT_WARNING_DIFF}" != "NOT_SETNOT_SET"  ]];then
        PATTERN_03_FLAG="Y" #check average percent diff
    fi
    ### ... Add new pattern here ...#

    #### REPLACE VARIABLE IN SQL ####
    {
    iecho "  Replace variable SOURCE/TARGET SQL" >> ${log_detail} 2>&1
    set -x
    eval "SOURCE_SQL_REPLACE=\"${SOURCE_SQL}\""
    eval "TARGET_SQL_REPLACE=\"${TARGET_SQL}\""
    set +x
    } >> ${log_detail} 2>&1
    output_source_sql=${log_detail}.${CONFIG_ID}.output_source_sql
    output_target_sql=${log_detail}.${CONFIG_ID}.output_target_sql

    #### EXECUTE TARGET SQL ####
    execute_target_sql "${TARGET_CONN}" "${TARGET_SQL_REPLACE}" "${output_target_sql}"
    if [ $? -ne 0 ];then
        RECONCILE_STATUS="ERROR"
        PROCESS_STATUS="ERROR"
        continue
    fi

    #### COMPARE SOURCE AND TARGET
    if [ "${PATTERN_01_FLAG}" == "Y" ];then
        iecho "  Compare source and target value"
        reconcile_pattern_01 "${SOURCE_CONN}" "${SOURCE_SQL_REPLACE}" "${TARGET_CONN}" "${TARGET_SQL_REPLACE}" "${output_source_sql}" "${output_target_sql}"
        RETURN_CODE=$?
        if [ ${RETURN_CODE} -ne 0 ];then
            PROCESS_STATUS="ERROR"
            RECONCILE_STATUS="ERROR"
        else
            RECONCILE_STATUS="PASS"
        fi

        LOG_END_DTTM=$(date +'%Y-%m-%d %H:%M:%S')
        mysql_update_log_pattern "SET reconcile_status='${RECONCILE_STATUS}'
            ,source_value='$(cat ${OUTPUT_SOURCE_SQL})'
            ,target_value='$(cat ${OUTPUT_TARGET_SQL})'
            ,end_dttm='${LOG_END_DTTM}'"
    fi

    if [ "${RECONCILE_STATUS}" == "WARNING" ]||[ "${RECONCILE_STATUS}" == "ERROR" ]
    then
        if [ "${RECONCILE_ALERT}" == "Y" ]
        then
            PROCESS_MAIL_ALERT="${RECONCILE_ALERT}"
            PROCESS_MAIL_LIST="${PROCESS_MAIL_LIST}
${RECONCILE_OWNER}"
        fi
    fi

    #### RECONCILE THRESHOLD VALUE
    if [ "${PATTERN_02_FLAG}" == "Y" ];then
        iecho "  Compare threshold value"
        reconcile_pattern_02 "${TARGET_CONN}" "${TARGET_SQL_REPLACE}" "${TARGET_VALUE_ACCEPT_MIN}" "${TARGET_VALUE_ACCEPT_MAX}" "${TARGET_VALUE_WARNING_MIN}" "${TARGET_VALUE_WARNING_MAX}" "${output_target_sql}"
        RETURN_CODE=$?
        if [ ${RETURN_CODE} -eq 0 ];then
            RECONCILE_STATUS="PASS"
        elif [ ${RETURN_CODE} -eq 91 ];then
            RECONCILE_STATUS="WARNING"
            PROCESS_STATUS="WARNING"
        else
            RECONCILE_STATUS="ERROR"
            PROCESS_STATUS="ERROR"
        fi

        LOG_END_DTTM=$(date +'%Y-%m-%d %H:%M:%S')
        mysql_update_log_pattern "SET reconcile_status='${RECONCILE_STATUS}'
                ,target_value='$(cat ${OUTPUT_TARGET_SQL})'
                ,target_threshold_value_min='${TARGET_VALUE_ACCEPT_MIN}'
                ,target_threshold_value_max='${TARGET_VALUE_ACCEPT_MAX}'
                ,target_threshold_value_min_warning='${TARGET_VALUE_WARNING_MIN}'
                ,target_threshold_value_max_warning='${TARGET_VALUE_WARNING_MAX}'
                ,end_dttm='${LOG_END_DTTM}'"
    fi

    if [ "${RECONCILE_STATUS}" == "WARNING" ]||[ "${RECONCILE_STATUS}" == "ERROR" ]
    then
        if [ "${RECONCILE_ALERT}" == "Y" ]
        then
            PROCESS_MAIL_ALERT="${RECONCILE_ALERT}"
            PROCESS_MAIL_LIST="${PROCESS_MAIL_LIST}
${RECONCILE_OWNER}"
        fi
    fi

    #### COMPARE AVERAGE PERCENT DIFF WITH HISTORICAL DATA
    if [ "${PATTERN_03_FLAG}" == "Y" ];then #Reconcile target value percent
        iecho "  Compare average percent diff with historical data"
        reconcile_pattern_03 "${TARGET_CONN}" "${TARGET_SQL_REPLACE}" "${TARGET_PERCENT_SET_ID}" "${TARGET_PERCENT_ACCEPT_DIFF}" "${TARGET_PERCENT_WARNING_DIFF}" "${TARGET_PERCENT_AVG_RECORD}" "${CONFIG_ID}" "${output_target_sql}"
        RETURN_CODE=$?
        if [ ${RETURN_CODE} -eq 0 ];then
            RECONCILE_STATUS="PASS"
        elif [ ${RETURN_CODE} -eq 91 ];then
            RECONCILE_STATUS="WARNING"
            PROCESS_STATUS="WARNING"
        else
            RECONCILE_STATUS="ERROR"
            PROCESS_STATUS="ERROR"
        fi

        LOG_END_DTTM=$(date +'%Y-%m-%d %H:%M:%S')
        mysql_update_log_pattern "SET reconcile_status='${RECONCILE_STATUS}'
                ,target_value='$(cat ${OUTPUT_TARGET_SQL})'
                ,target_percent_avg_diff='${TARGET_PERCENT_ACCEPT_DIFF}'
                ,target_percent_avg_diff_warning='${TARGET_PERCENT_WARNING_DIFF}'
                ,target_percent_avg_periods='${TARGET_PERCENT_AVG_RECORD}'
                ,calculated_avg_value='${average_value}'
                ,calculated_diff_value='${calculated_diff_value}'
                ,calculated_percent_diff='${calculated_percent_diff}'
                ,end_dttm='${LOG_END_DTTM}'"
    fi

    if [ "${RECONCILE_STATUS}" == "WARNING" ]||[ "${RECONCILE_STATUS}" == "ERROR" ]
    then
        if [ "${RECONCILE_ALERT}" == "Y" ]
        then
            PROCESS_MAIL_ALERT="${RECONCILE_ALERT}"
            PROCESS_MAIL_LIST="${PROCESS_MAIL_LIST}
${RECONCILE_OWNER}"
        fi
    fi
    ### ... Add new pattern here ...#

done < ${OUTPUT_PROCESS_CONFIG}

#get status for each reconcile pattern
sql_get_process_status="
select distinct reconcile_status
from aepprod.aep_reconcile_process_log
WHERE process_name='${PROCESS_NAME}'
and reconcile_pattern <> '00 Main process'
and process_start_dttm='${LOG_PROCESS_START_DTTM}';
"
mysql_cmd "${sql_get_process_status}" "-N" > ${log_detail}.getprocessstatus 2>${log_detail}.getprocessstatus.error
if [ $? -ne 0 ];then
    iecho "ERROR: Can not get process status on MySQL: ${log_detail}.getprocessstatus.error"
fi

if [ $(grep "ERROR" ${log_detail}.getprocessstatus | wc -l ) -eq 1 ];then
    PROCESS_STATUS="ERROR"
    echo  "EXECUTION_ID|${EXECUTION_ID}|RECONCILE|8|Reconcile error"
elif [ $(grep "WARNING" ${log_detail}.getprocessstatus | wc -l ) -eq 1 ];then
    PROCESS_STATUS="WARNING"
    echo  "EXECUTION_ID|${EXECUTION_ID}|RECONCILE|91|Reconcile pass with warning"
else
    PROCESS_STATUS="PASS"
    echo  "EXECUTION_ID|${EXECUTION_ID}|RECONCILE|0|Reconcile pass"
fi

#update process log
LOG_PROCESS_END_DTTM=$(date +'%Y-%m-%d %H:%M:%S')
mysql_sql_update_log="
UPDATE aepprod.aep_reconcile_process_log
SET reconcile_status='${PROCESS_STATUS}'
   ,end_dttm='${LOG_PROCESS_END_DTTM}'
WHERE process_name='${PROCESS_NAME}'
and reconcile_pattern='00 Main process'
and process_start_dttm='${LOG_PROCESS_START_DTTM}';"
mysql_cmd "${mysql_sql_update_log}" >> ${log_detail} 2>&1
if [ $? -ne 0 ];then
    iecho "ERROR: Can not update log table MySQL:aepprod.aep_reconcile_process_log"
    #echo "${mysql_sql_update_log}" >> ${log_detail} 2>&1
fi

iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
iecho "PROCESS STATUS: RECONCILE STATUS IS ${PROCESS_STATUS}"
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"

#send reconcile mail alert 
if [ "${PROCESS_MAIL_ALERT}" == "Y" ];then
  send_mail_alert "${PROCESS_MAIL_LIST}"
fi

#cd - >/dev/null
if [ "${PROCESS_STATUS}" == "ERROR" ];then
    return 8
elif [ "${PROCESS_STATUS}" == "WARNING" ];then
    return 91 #code WARNING argee with dtac team
else
    return 0 
fi


