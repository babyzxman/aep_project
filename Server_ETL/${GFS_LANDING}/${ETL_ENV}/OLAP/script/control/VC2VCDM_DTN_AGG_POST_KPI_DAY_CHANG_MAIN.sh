#!/bin/bash
##########################################################################################
# Script Name    : VC2VCDM_AGG_POST_KPI_DAY_CHANG_MAIN.sh
# Parameter      : DATE_DATE
# Project        : Dashboard
# Area           : Dashnoard
# Summary period : Daily
# Author         : Ratthanan B.
# Date Created   : 2025-01-09
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA="VC2VCDM"

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

echo "DATA_DATE=$DATA_DATE"

#### -- Run Transform
echo "OLAP_MASTER_CONTROL=${SPARK_MASTER_CONTROL}"

. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"



