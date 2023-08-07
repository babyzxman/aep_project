#!/bin/bash
##########################################################################################
# Script Name    : CMPGN_OB_T_NPS_RPRT_AUTO.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Campaign
# Summary period : Daily
# Author         : Watcharin KO.
# Date Created   : 2023-07-20
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[21]}

if [[ "${DATA_DATE}" == "" ]]
then
  DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

## -- Get information for Check Source
#CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = '${PROCESS_NAME}';" | awk '{print $1}'`

#CheckSourceFlag=`echo ${CheckList} | cut -d"|" -f1`
#PreValdFlag=`echo ${CheckList} | cut -d"|" -f2`
#PostValdFlag=`echo ${CheckList} | cut -d"|" -f3`

echo "DATA_DATE=$DATA_DATE"

## -- Check Before Run
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
##Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

#cDD=$(echo ${DATA_DATE} | cut -c7-8)
cDD=`vsql -qtc "SELECT extract(day from MAX(LAST_SEND_DT)) AS LAST_SENT_DT FROM ${DB_AGG}.OB_T_NPS_RPRT_AUTO WHERE ZONE_ITEM BETWEEN 0 AND 9;" | awk '{print $1}'`

#cDTTM="##[$(date +%Y-%m-%d" "%T)]"
cDTTM=`echo "##[$(date +%Y-%m-%d' '%T)]"`

## -- Reconcile Data
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"

## -- END SCRIPT

if [[ ${cDD} -lt 7 ]]
then
    echo '${cDTTM} : Data date less than 7 of month (${cDD})'
#else
#. ${PATH_ENGINE}/aep_reconcile.sh -job ${PROCESS_NAME} -bd ${DATA_DATE}
fi
