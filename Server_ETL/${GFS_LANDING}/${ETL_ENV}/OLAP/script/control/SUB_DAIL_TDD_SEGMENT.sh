#!/bin/bash
##########################################################################################
# Script Name    : SUB_DAIL_TDD_SEGMENT.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report 
# Summary period : Monthly/Daily
# Author         : Watcharin Ko.
# Date Created   : 2021-11-29
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

export DATA_DATE="$1"
export VSQL_USER='aepuser'
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[9]}

if [[ "${DATA_DATE}" == "" ]]
then
  echo "usage: ksh $(basename $0) <DATA_DATE>"
  exit 1
fi

echo "Business date = ${DATA_DATE}"

## -- Get information for Check Source
#CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = '${PROCESS_NAME}';" | awk '{print $1}'`

#CheckSourceFlag=`echo ${CheckList} | cut -d"|" -f1`
#PreValdFlag=`echo ${CheckList} | cut -d"|" -f2`
#PostValdFlag=`echo ${CheckList} | cut -d"|" -f3`

## -- Check Before Run
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"

## -- Run Transform
##echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
##. ${OLAP_MASTER_CONTROL} IUSAGE_TEMP_TDD_SEGMENT.cfg  "${DATA_DATE}"

export AREA=${PROCESS_AREA[10]}
. ${OLAP_MASTER_CONTROL} SUB_DAIL_TDD_SEGMENT.cfg  "${DATA_DATE}"

## -- Reconcile Data
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"

## -- END SCRIPT
