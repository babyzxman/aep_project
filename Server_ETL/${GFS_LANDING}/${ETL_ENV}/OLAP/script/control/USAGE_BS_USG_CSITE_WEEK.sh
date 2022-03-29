#!/bin/bash
##########################################################################################
# Script Name    : USAGE_BS_USG_CSITE_WEEK.sh
# Parameter      : Business date
# Project        : Ebiz/OLAP
# Area           : Summary report - Transfer BS_USG_CSITE_WEEK to Vertica
# Summary period : Daily
# Author         : Thanyalak S.
# Date Created   : 2021-02-25
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA="${PROCESS_AREA[6]}"; # USAGE

#if [[ "${DATA_DATE}" != "" ]]; then
#   DATA_DATE=`date --date="${DATA_DATE} 1 day ago" +%Y%m%d`
#elif [[ "${DATA_DATE}" == "" ]]; then
#   DATA_DATE=$(date -d "- 2 day" +'%Y%m%d')
#fi

echo "AREA: $AREA"
## -- Get information for Check Source
CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = '${PROCESS_NAME}';" | awk '{print $1}'`

CheckSourceFlag=`echo ${CheckList} | cut -d"|" -f1`
PreValdFlag=`echo ${CheckList} | cut -d"|" -f2`
PostValdFlag=`echo ${CheckList} | cut -d"|" -f3`

echo "DATA_DATE=$DATA_DATE"

## -- Check Before Run
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

## -- Reconcile Data
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"
## -- END SCRIPT
