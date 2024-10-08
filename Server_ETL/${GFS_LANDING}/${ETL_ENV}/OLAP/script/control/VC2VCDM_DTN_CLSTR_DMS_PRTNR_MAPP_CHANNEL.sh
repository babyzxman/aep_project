#!/bin/bash
##########################################################################################
# Script Name    : VC2VCDM_DTN_CLSTR_DMS_PRTNR_MAPP_CHANNEL.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : VCDM - DTN_CLSTR_DMS_PRTNR_MAPP_CHANNEL
# Summary period : Daily
# Author         : Kirttiphoom T.
# Date Created   : 2024-10-02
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