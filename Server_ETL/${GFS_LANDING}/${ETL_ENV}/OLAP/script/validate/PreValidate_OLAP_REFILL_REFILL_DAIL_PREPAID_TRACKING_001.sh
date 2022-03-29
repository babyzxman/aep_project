#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_REFILL_REFILL_DAIL_PREPAID_TRACKING_001.sh
# Parameter      : Process_Name, Data_Date
# Project        : AEP
# Area           : REFILL
# Summary period :
# Author         : Puvadee I.
# Date Created   : 2021-05-20
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_REFILL_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_REFILL_REFILL_DAIL_PREPAID_TRACKING_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
ERROR_MSG=''
IS_COMPLETED=''

#LAST_4_MONTH_DATE,MAX_INSERT_DATE
src3MnthsTable="
CLSTR_DAIL_NET_ADD
"
echo "${src3MnthsTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="
  SELECT 
    COUNT(DISTINCT CAST(TO_CHAR(DAY_ID, 'YYYYMM') AS INT)) AS NO_OF_MNTH
    --,CAST(to_char(DATE '"${DATA_DATE}"', 'YYYYMM') AS INT) - CAST(to_char(add_months(DATE '"${DATA_DATE}"' ,-3), 'YYYYMM') AS INT) + 1
    ,DATEDIFF(month, add_months(DATE '"${DATA_DATE}"' ,-3),DATE '"${DATA_DATE}"')+1
  FROM "${DB_AGG}"."${Table}"
  WHERE CAST(TO_CHAR(DAY_ID, 'YYYYMM') AS INT) BETWEEN CAST(to_char(add_months(DATE '"${DATA_DATE}"' ,-3), 'YYYYMM') AS INT) AND  CAST(to_char(DATE '"${DATA_DATE}"', 'YYYYMM') AS INT)
  "
  RET_RESULT=`vsql -qtc "${SQL_STATE}"`
  NO_OF_RCRD=`echo $RET_RESULT |awk '{print $1}'`
  CHECK_RCRD=`echo $RET_RESULT |awk '{print $3}'`
  
  if [ ${CHECK_RCRD} -ne ${NO_OF_RCRD} ]
  then
	  ERROR_MSG="${ERROR_MSG}[$(date '+%Y-%m-%d %H:%M:%S')]: ERROR:  Please check data from table ${DB_AGG}.${Table} did not completed run: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS_OF_MNTH} days\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check 4 months data on table ${DB_AGG}.${Table} ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done

ProcTable="
DMS_CLSTR_DMS_PRTNR_MAPP_CHANNEL
DMS_MAST_DMS_PRTNR_INFO
SUB_DIM_SIM_SPCL_TYPE
FIN_CLSTR_DAIL_SUBR_PP_REVN
REFILL_CLSTR_DAIL_PP_CSHCARD
DMS_MAST_DMS_PRTNR_HRCY
ERFL_CLSTR_DAIL_PP_HOL
ERFL_MAST_RTR_PROF
ERFL_MAST_DTR_PROF
REFILL_CLSTR_DAIL_PP_OTH
USAGE_SNP_DAIL_SUBR_LOCN
"
echo "${ProcTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done


if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
then
	echo -e ${ERROR_MSG}
	CheckFlag="N"
fi


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi


