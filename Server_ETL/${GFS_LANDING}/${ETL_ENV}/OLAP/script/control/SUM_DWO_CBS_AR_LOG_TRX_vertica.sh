#!/bin/bash
##########################################################################################
# Script Name    : SUM_DWO_CBS_AR_LOG_TRX.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - SUM_DWO_CBS_AR_LOG_TRX
# Summary period : Monthly/Daily
# Author         : Gun Thep-injai.
# Date Created   : 2020-02-12
##########################################################################################
. ${HOME}/setpath.sh

## cd /usr/home/aepuser/OLAP/script/control
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
#export DATA_DATE="20200310"
DATA_DATE=$1

if [[ "${DATA_DATE}" == "" ]]; then
    DATA_DATE=`vsql -qtc "select to_char(current_date,'YYYYMMDD')"|awk '{print $1}' | head -1`
fi

echo "DATA_DATE=${DATA_DATE}"

## Ebiz_OLAP_Master_Control.ksh SUM_DWO_CBS_AR_LOG_TRX.cfg "${DATA_DATE}"
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} SUM_DWO_CBS_AR_LOG_TRX.cfg "${DATA_DATE}"
