#!/bin/bash
##########################################################################################
# Script Name    : SUSAGE_USG_A_DATA_USAGE_DAILY_PRE_1.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - SUSAGE_USG_A_DATA_USAGE_DAILY_PRE
# Summary period : Monthly/Daily
# Author         : Owat        
# Date Created   : 2021-03-25
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

#export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export ROUND=2
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[29]}

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

YYYY=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 1, 4); print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 5, 2); print $1 }')
DD=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 7, 2); print $1 }')

CHECK_DATE="${YYYY}-${MM}-${DD}"

if [[ ${ROUND} -eq 1 ]]
then
   export START_TIME='1900-01-01 00:00:00'
   export END_TIME="${CHECK_DATE} 21:00:00"
elif [[ ${ROUND} -eq 2 ]]
then
   export START_TIME="${CHECK_DATE} 21:00:01"
   export END_TIME='9999-12-31 23:59:59'
else
   export ROUND=0
   export START_TIME='1900-01-01 00:00:00'
   export END_TIME='9999-21-21 23:59:59'
fi

## -- Get information for Check Source
CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = 'SUSAGE_USG_A_DATA_USAGE_DAILY_PRE';" | awk '{print $1}'`

CheckSourceFlag=`echo ${CheckList} | cut -d"|" -f1`
#PreValdFlag="N"
PreValdFlag=`echo ${CheckList} | cut -d"|" -f2`
PostValdFlag=`echo ${CheckList} | cut -d"|" -f3`

echo "DATA_DATE=$DATA_DATE"
echo "START_TIME=${START_TIME}"
echo "END_TIME=${END_TIME}"

## -- Check Before Run
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
Func_Run_Validate "${AREA}" "SUSAGE_USG_A_DATA_USAGE_DAILY_PRE" "Pre" "${PreValdFlag}" "${DATA_DATE}"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${SPARK_MASTER_CONTROL} SUSAGE_USG_A_DATA_USAGE_DAILY_PRE.cfg "${DATA_DATE}"

## -- Reconcile Data
Func_Run_Validate "${AREA}" "SUSAGE_USG_A_DATA_USAGE_DAILY_PRE" "Post" "${PostValdFlag}" "${DATA_DATE}"

## -- END SCRIPT
