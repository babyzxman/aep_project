#!/bin/bash
##########################################################################################
# Script Name    : IUSAGE_USG_A_USAGE_DAILY2.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - IUSAGE_USG_A_USAGE_DAILY2
# Summary period : Monthly/Daily
# Author         : Thanyalak S.
# Date Created   : 2021-01-21
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME='IUSAGE_USG_A_USAGE_DAILY2'
export AREA=${PROCESS_AREA[9]}

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

