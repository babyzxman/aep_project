#!/bin/bash
##########################################################################################
# Script Name    : VCDMSL_SL_FCT_PREP_SUBS_ACTIVATE_MONTHLY.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : VCDMSL
# Summary period : Monthly
# Author         : Pannawit P.
# Date Created   : 2025-04-18
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

#export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA='VCDMSL'
																						   

echo "DATA_DATE=${DATA_DATE}"
echo "AREA=${AREA}"
echo "PROCESS_NAME=${PROCESS_NAME}"

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
else
   DATA_DATE=$(date -d "$(date -d "${DATA_DATE} +1 day" +'%Y%m01') -1 day" +'%Y%m%d')
fi

echo "DATA_DATE2=${DATA_DATE}"
## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"