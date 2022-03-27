#!/bin/bash
##########################################################################################
# Script Name    : IC_USAGE_DAILY.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - DAIL_INTERCONN_USG
# Summary period : Monthly/Daily
# Author         : Anon Y.
# Date Created   : 2020-07-23
##########################################################################################

echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA='IIC'

if [[ "${DATA_DATE}" == "" ]]; then
    DATA_DATE=`vsql -qtc "select to_char(current_date-1,'YYYYMMDD')"|awk '{print $1}' | head -1`
fi

## -- Get information for Check Source
#CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = '${PROCESS_NAME}';" | awk '{print $1}'`

#CheckSourceFlag=`echo ${CheckList} | cut -d"|" -f1`
#PreValdFlag=`echo ${CheckList} | cut -d"|" -f2`
#PostValdFlag=`echo ${CheckList} | cut -d"|" -f3`

CheckSourceFlag=Y
PreValdFlag=Y
PostValdFlag=Y

echo "DATA_DATE=$DATA_DATE"
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"

## -- Check Before Run
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${SPARK_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

rtn=$?
if [ $rtn -eq 0 ]; then
   impala -q "refresh dtphtc.ic_usage_daily;" --quiet
else
   exit $rtn
fi
## -- Reconcile Data
##Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"

## -- END SCRIPT

