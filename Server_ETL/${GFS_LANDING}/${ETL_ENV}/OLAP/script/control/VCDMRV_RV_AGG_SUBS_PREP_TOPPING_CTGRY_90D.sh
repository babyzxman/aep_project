#!/bin/bash
##########################################################################################
# Script Name    : VCDMRV_RV_AGG_SUBS_PREP_TOPPING_CTGRY_90D.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : VCDMRV - RV_AGG_SUBS_PREP_TOPPING_CTGRY_90D
# Summary period : Daily
# Author         : Natthamon R.
# Date Created   : 2025-05-08
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

#export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[40]}
																						   

echo "DATA_DATE=${DATA_DATE}"
echo "AREA=${AREA}"
echo "PROCESS_NAME=${PROCESS_NAME}"

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"