#!/bin/bash
##########################################################################################
# Script Name    : VCDM_NW_DIM_SUBS_MOST_USE_CELLSITE_SNAP_M.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : VCDM - VCDM_NW_DIM_SUBS_MOST_USE_CELLSITE_SNAP_M
# Summary period : Monthly
# Author         : KRAILAS S.
# Date Created   : 2024-12-20
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

#export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[35]}
																						   

echo "DATA_DATE=${DATA_DATE}"
echo "AREA=${AREA}"
echo "PROCESS_NAME=${PROCESS_NAME}"

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

echo "DATA_DATE2=${DATA_DATE}"
## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"
