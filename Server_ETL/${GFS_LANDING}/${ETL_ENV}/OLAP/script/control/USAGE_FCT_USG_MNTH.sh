#!/bin/bash
##########################################################################################
# Script Name    : USAGE_FCT_USG_MNTH.sh
# Parameter      : Bill Day 
# Project        : Ebiz/OLAP
# Area           : Summary report - USAGE_FCT_USG_MNTH 
# Summary period : Bill Cycle
# Author         : Ugrite H.
# Date Created   : 2020-10-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

export DATA_DATE="$1"
export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA="${PROCESS_AREA[6]}"; # USAGE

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

CycleDayID=`echo ${DATA_DATE} | cut -b7-8`
## -- Get information for Check Source
CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = '${PROCESS_NAME}';" | awk '{print $1}'`

CheckSourceFlag=`echo ${CheckList} | cut -d"|" -f1`
#PreValdFlag="N"
PreValdFlag=`echo ${CheckList} | cut -d"|" -f2`
PostValdFlag=`echo ${CheckList} | cut -d"|" -f3`

echo "DATA_DATE/CycleDayID=${DATA_DATE}/${CycleDayID}"
## -- Check Before Run
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"

export PROCESS_NAME=$(basename ${0%.*})

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"

if [ $CycleDayID -eq 28 ]; then
  echo "PROCESS_NAME CONFIG=${PROCESS_NAME}_BILLED_CDR.cfg"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}_BILLED_CDR.cfg "${DATA_DATE}"

## -- Reconcile Data
##Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"

else
  echo "PROCESS_NAME CONFIG=${PROCESS_NAME}_BILLED.cfg"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}_BILLED.cfg "${DATA_DATE}"
## -- Reconcile Data
##Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"
fi
