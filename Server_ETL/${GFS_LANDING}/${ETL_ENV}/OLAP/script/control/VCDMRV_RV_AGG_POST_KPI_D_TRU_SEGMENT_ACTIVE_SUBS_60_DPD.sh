#!/bin/bash
##########################################################################################
# Script Name    : VCDMRV_RV_AGG_POST_KPI_D_TRU_SEGMENT_ACTIVE_SUBS_60_DPD.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : VCDMRV - RV_AGG_POST_KPI_D_TRU_SEGMENT_ACTIVE_SUBS_60_DPD
# Summary period : Daily
# Author         : Voraruethai C.
# Date Created   : 2025-02-11
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh
 
cd ${PATH_OLAP_CONTROL}


export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA="VCDMRV"

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

echo "DATA_DATE=${DATA_DATE}"
echo "AREA=${AREA}"
echo "PROCESS_NAME=${PROCESS_NAME}"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

## -- END SCRIPT