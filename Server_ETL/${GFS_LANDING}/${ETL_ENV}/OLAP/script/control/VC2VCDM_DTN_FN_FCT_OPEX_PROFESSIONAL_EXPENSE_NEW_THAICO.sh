#!/bin/bash
##########################################################################################
# Script Name    : VC2VCDM_DTN_FN_FCT_OPEX_PROFESSIONAL_EXPENSE_NEW_THAICO.sh
# Parameter      : DATE_DATE
# Project        : Datamart Consolidate
# Area           : VC2VCDM
# Summary period : Monthly
# Author         : Kanjana D.
# Date Created   : 2025-04-02
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[34]}

if [[ "${DATA_DATE}" == "" ]]
then
   #DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
   DATA_DATE=$(date -d "-$(date +%d) days" +'%Y%m%d')
else
   DATA_DATE=$(date -d "$(date -d "${DATA_DATE}" +%Y-%m-01) +1 month -1 day" +'%Y%m%d')
fi

echo "DATA_DATE=$DATA_DATE"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"


