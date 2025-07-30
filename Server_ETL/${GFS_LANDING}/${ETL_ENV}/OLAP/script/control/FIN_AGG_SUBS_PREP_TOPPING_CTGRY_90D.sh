#!/bin/bash
##########################################################################################
# Script Name    : FIN_AGG_SUBS_PREP_TOPPING_CTGRY_90D.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - FINANCE
# Summary period : Monthly/Daily
# Author         : Phuwasit C.
# Date Created   : 2025-07-08 
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[13]}

echo "PROCESS_NAME=${PROCESS_NAME}"

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

echo "AREA=$AREA"
echo "PROCESS_NAME=$PROCESS_NAME"
echo "DATA_DATE=$DATA_DATE"

## -- Check Before Run
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "Y" "${DATA_DATE}"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"