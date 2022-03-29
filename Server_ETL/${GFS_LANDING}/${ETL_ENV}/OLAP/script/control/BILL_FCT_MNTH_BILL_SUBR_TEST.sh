#!/bin/bash
##########################################################################################
# Script Name    : BILL_FCT_MNTH_BILL_SUBR.sh
# Parameter      : DATA_DATE
# Project        : Ebiz/OLAP
# Area           : Common - Billing
# Summary period : Daily
# Author         : NARUEBEJ h.
# Date Created   : 2020-08-06
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

export DATA_DATE="$1"
export BYPASSVALID="$2"
export VSQL_USER='aepvuser'
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[7]}

if [[ "${DATA_DATE}" == "" ]]
then
  echo "usage: ksh $(basename $0) <DATA_DATE>"
  exit 1
fi

## -- GET CYCLE NO
Func_Bill_Cycle ${DATA_DATE}
if [ ${BC_CYCLE_NO} -eq 0 ]
then
  echo "ERROR: Invalid CYCLE_NO = ${BC_CYCLE_NO}, Please recheck date parameter"
  exit 1
fi

export CycleNo=${BC_CYCLE_NO}
echo "Business date = ${DATA_DATE}, Cycle = ${CycleNo}"

## -- Get information for Check Source
CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = '${PROCESS_NAME}';" | awk '{print $1}'`

CheckSourceFlag=`echo ${CheckList} | cut -d"|" -f1`
PreValdFlag=`echo ${CheckList} | cut -d"|" -f2`
PostValdFlag=`echo ${CheckList} | cut -d"|" -f3`

## -- Check Before Run
if [[ "${BYPASSVALID}" == "" ]]
then
    Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
    Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"
fi

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

## -- Reconcile Data
if [[ "${BYPASSVALID}" == "" ]]
then
    Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"
fi

## -- END SCRIPT
