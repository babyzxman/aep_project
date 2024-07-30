#!/bin/bash
##########################################################################################
# Script Name    : VC2VCDM_DTN_SNP_DAIL_REWARD_COIN_EXPIRE.sh
# Parameter      : DateID
# Project        : Data Monetization
# Area           : Summary report
# Summary period : 
# Author         : Natthamon R.
# Date Created   : 2024-07-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA='VC2VCDM'; 

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

echo "DATA_DATE=$DATA_DATE"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"
