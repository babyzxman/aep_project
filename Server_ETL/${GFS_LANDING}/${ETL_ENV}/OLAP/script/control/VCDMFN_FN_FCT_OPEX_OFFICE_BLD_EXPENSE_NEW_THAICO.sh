#!/bin/bash
##########################################################################################
# Script Name    : VCDMFN_FN_FCT_OPEX_OFFICE_BLD_EXPENSE_NEW_THAICO.sh
# Parameter      : DateID
# Project        : Datamart Consolication
# Area           : VCDMFN - VCDMFN_FN_FCT_OPEX_OFFICE_BLD_EXPENSE_NEW_THAICO
# Summary period : Daily
# Author         : Kanjana D.
# Date Created   : 2025-04-03
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

#export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[41]}
																						   

echo "DATA_DATE=${DATA_DATE}"
echo "AREA=${AREA}"
echo "PROCESS_NAME=${PROCESS_NAME}"

if [[ "${DATA_DATE}" == "" ]]
then
   #DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
   DATA_DATE=$(date -d "-$(date +%d) days" +'%Y%m%d')
else
   DATA_DATE=$(date -d "$(date -d "${DATA_DATE}" +%Y-%m-01) +1 month -1 day" +'%Y%m%d')
fi

echo "DATA_DATE2=${DATA_DATE}"
## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"
