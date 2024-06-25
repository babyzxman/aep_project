#!/bin/bash
##########################################################################################
# Script Name    : VCDM_DIM_PROFILE_PROD_MOL_DAILY.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : VCDM - DIM_PROFILE_PROD_MOL_DAILY
# Summary period : Daily
# Author         : Tanapat W.
# Date Created   : 2024-06-12
##########################################################################################
. ${HOME}/setpath.sh
#. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_VCDM_Global_Environment.ksh
#. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_VCDM_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

#export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[35]}
export OLAP_VCDM_MASTER_CONTROL="${PATH_OLAP_PROJECT}/engine/Ebiz_OLAP_VCDM_Master_Control.ksh"																							   

echo "DATA_DATE=${DATA_DATE}"
echo "AREA=${AREA}"
echo "PROCESS_NAME=${PROCESS_NAME}"

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

echo "DATA_DATE2=${DATA_DATE}"
## -- Run Transform
#echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
echo "OLAP_VCDM_MASTER_CONTROL=${OLAP_VCDM_MASTER_CONTROL}"
#. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"
. ${OLAP_VCDM_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"																

## -- Reconcile Data
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"

## -- END SCRIPT
