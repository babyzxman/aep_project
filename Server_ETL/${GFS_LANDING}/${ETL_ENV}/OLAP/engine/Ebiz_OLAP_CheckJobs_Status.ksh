#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_CheckJobs_Status.ksh                                        #
# Description    : Check existence of status file                                        #
# Parameter      : 1. MAIN_PROCESS_NAME                                                  #
#                  2. BUSINESS_DATE                                                      #
#                  3. CHECK_PROCESS_NAME                                                 #
#                  4. CHECK_DATE                                                         #
# Create Date    : 28-AUG-2020                                                           #
# Author         : Puvadee I.                                                            #
# Usage          : Ebiz_OLAP_CheckJobs_Status.ksh <MAIN_PROCESS_NAME> <BUSINESS_DATE> <CHECK_PROCESS_NAME> <CHECK_DATE> #
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

if [ $# -ne 4 ]
then
  echo "Usage: Ebiz_OLAP_CheckJobs_Status.ksh <MAIN_PROCESS_NAME> <BUSINESS_DATE> <CHECK_PROCESS_NAME> <CHECK_DATE>"
  exit 1
fi

MAIN_PROCESS_NAME="${1}"
BUSINESS_DATE="${2}"
CHECK_PROCESS_NAME="${3}"
CHECK_DATE="${4}"
CHECK_DATE_DATE=$(echo "${CHECK_DATE}" |awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')

LOG_PATH="${PATH_LOG}/master"
LOG_PREFIX="Master_Control_OLAP"

#LOG_FILE=$(ls -ltr ${LOG_PATH}/${LOG_PREFIX}_${CHECK_PROCESS_NAME}_${CHECK_DATE}*.log 2>/dev/null |tail -1| awk '{print $9}')
#if [[ "${LOG_FILE}" == "" ]]
#then
#  LOG_FILE="${LOG_PATH}/${LOG_PREFIX}_${CHECK_PROCESS_NAME}_${CHECK_DATE}*.log"
#fi

## Add support check framework Wipro.
SQL_AUDIT_TBL="select '1' from aepprod.audit_tbl_t2 where target_table = '${CHECK_PROCESS_NAME}' and job_status = 'SUCCESS' limit 1;"
RETURN_VALUE=$(mysql ${MYSQL_DATABASE} -h ${MYSQL_HOST} -u ${MYSQL_USER} -e "${SQL_AUDIT_TBL}" -B --skip-column-names)

## echo "RETURN_VALUE=$RETURN_VALUE, CHECK_DATE_DATE=$CHECK_DATE_DATE, CHECK_PROCESS_NAME=$CHECK_PROCESS_NAME"
 
if [[ "${RETURN_VALUE}" == "1" ]]
then
 ## SQL_AUDIT_TBL="select count(1) from aepprod.audit_tbl_t2 where target_table = lower('${CHECK_PROCESS_NAME}') and date_key = '${CHECK_DATE_DATE}' and job_status='SUCCESS'"
 SQL_AUDIT_TBL="
select  
(case when tm.modes = 'H' and tm.counts >= 24 then 'Y'
      when tm.modes = 'D' and tm.counts >= 1  then 'Y'
      else 'N' end) as return_code
from 
(
SELECT 
     target_table as tbl_name,
     (case when hour_key is not null then 'H' else 'D' end) as modes,
      count(1) as counts
from aepprod.audit_tbl_t2
/* where (target_table = lower('DWB_NTWRK_VCE_USG') OR target_table = lower('DWL_PRIMARY_MSISDN_LKP')) */
where target_table = lower('${CHECK_PROCESS_NAME}') 
 AND COALESCE(date_key,substr(hour_key,1,10)) = '${CHECK_DATE_DATE}' 
 AND job_status = 'SUCCESS'
GROUP BY 1,2
) as tm;"

 RETURN_CODE=$(mysql ${MYSQL_DATABASE} -h ${MYSQL_HOST} -u ${MYSQL_USER} -e "${SQL_AUDIT_TBL}" -B --skip-column-names)

 ## echo "RETURN_CODE=$RETURN_CODE"

 if [[ "${RETURN_CODE}" == "Y" ]]
 then
   V_STATUS="SUCCESS"
   V_MSG="Check audit_tbl_t2 - ${CHECK_PROCESS_NAME} (${CHECK_DATE}) success."

   echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${CHECK_PROCESS_NAME} (${CHECK_DATE}) ... completed."
   Func_Insert_Validate_Log ${V_STATUS} "${V_MSG}"
   exit 0
 else
   V_STATUS="FAIL"
   V_MSG="Check audit_tbl_t2 : ${CHECK_PROCESS_NAME} (${CHECK_DATE}) failure."
   
   echo "[$(date '+%Y-%m-%d %H:%M:%S')]: ERROR: Check audit_tbl_t2 : ${CHECK_PROCESS_NAME} (${CHECK_DATE}) ... failure."
   Func_Insert_Validate_Log ${V_STATUS} "${V_MSG}"
   exit 1
 fi
fi



#### Check previous process instead of check log existing (Replaced check log file) #####
SQL_PROCESS_TBL="select 
(
case when audit.cnt_days > 0 then 'Y' 
     when (audit.process_name is null and audit.cnt_days = 0) then 'NO_RECORD'
else 'N' end
) as return_code
from (
SELECT process_name, count(1) as cnt_days FROM aepprod.audit_tbl_process
WHERE 1=1
and process_name = lower('${CHECK_PROCESS_NAME}')
and date_key = trim('${CHECK_DATE_DATE}')
and job_status ='Success'
) audit;"

PROC_RET_CODE=$(mysql ${MYSQL_DATABASE} -h ${MYSQL_HOST} -u ${MYSQL_USER} -e "${SQL_PROCESS_TBL}" -B --skip-column-names)

if [[ "${PROC_RET_CODE}" == "Y" ]]
then
     V_STATUS="SUCCESS"
     V_MSG="Check OLAP Process 2 - ${CHECK_PROCESS_NAME} (${CHECK_DATE}) success."
	  
     Func_Insert_Validate_Log ${V_STATUS} "${V_MSG}"
     echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check process 2 - ${CHECK_PROCESS_NAME} (${CHECK_DATE}) .... completed."
     exit 0
elif [[ "${PROC_RET_CODE}" == "N" ]]
then
      V_STATUS="FAIL"
      V_MSG="Check OLAP Process 2 : ${CHECK_PROCESS_NAME} (${CHECK_DATE})"

      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: ERROR: Check process 2 - ${CHECK_PROCESS_NAME} (${CHECK_DATE}) .... failure."
      Func_Insert_Validate_Log ${V_STATUS} "${V_MSG}"
      exit 1
else
      V_STATUS="FAIL"
      V_MSG="Check OLAP Process 2 : ${CHECK_PROCESS_NAME} (${CHECK_DATE})"

      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: ERROR: Check process 2 - Not found status Success of process ${CHECK_PROCESS_NAME} (${CHECK_DATE}) in aepprod.audit_tbl_process table."
      Func_Insert_Validate_Log ${V_STATUS} "${V_MSG}"
      exit 1
fi

