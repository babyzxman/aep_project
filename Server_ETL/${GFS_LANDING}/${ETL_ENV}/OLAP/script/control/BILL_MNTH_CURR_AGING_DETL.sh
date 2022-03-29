#!/bin/bash
##########################################################################################
# Script Name    : BILL_MNTH_CURR_AGING_DETL.sh
# Parameter      : DATA_DATE
# Project        : Ebiz/OLAP
# Area           : Common - Billing
# Summary period : Monthly
# Author         : Paradee
# Date Created   : 2020-10-19
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[7]}

if [[ "${DATA_DATE}" == "" ]]
then
  DATA_DATE=$(date -d "$(date +%Y-%m-1) -1 day" +'%Y%m%d')
fi

CURR_DATE=$(date +'%Y%m%d')

## -- Get information for Check Source
CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = '${PROCESS_NAME}';" | awk '{print $1}'`

CheckSourceFlag=`echo ${CheckList} | cut -d"|" -f1`
PreValdFlag=`echo ${CheckList} | cut -d"|" -f2`
PostValdFlag=`echo ${CheckList} | cut -d"|" -f3`

echo "DATA_DATE=$DATA_DATE"

## -- Check Before Run
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"

## To check data complete for all 7 cycles, if complete then skip run transform
status=`tail -1 ${PATH_LOG}/${AREA}/PreValidate_OLAP_${AREA}_${PROCESS_NAME}_${DATA_DATE}_${CURR_DATE}.log | grep CYCLE | cut -d"=" -f3 | awk '{print $1}'`

if [ ${status} -ne 7 ]
then
  ## -- Run Transform
  echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
  . ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

  ## -- Reconcile Data
  Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"
fi

## -- END SCRIPT
