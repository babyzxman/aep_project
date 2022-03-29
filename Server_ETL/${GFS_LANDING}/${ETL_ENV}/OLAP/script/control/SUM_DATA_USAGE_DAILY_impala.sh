#!/bin/bash
##########################################################################################
# Script Name    : SUM_DATA_USAGE_DAILY.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - SUM_DATA_USAGE_DAILY
# Summary        : Daily
# Author         : Gun Thep-injai.
# Date Created   : 2020-03-05
##########################################################################################
. ${HOME}/setpath.sh

cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="20200307"

if [[ "${DATA_DATE}" == "" ]]; then
    DATA_DATE=`vsql -qtc "select to_char(current_date,'YYYYMMDD')"|awk '{print $1}' | head -1`
fi

echo "DATA_DATE=$DATA_DATE"
. ${OLAP_MASTER_CONTROL} SUM_DATA_USAGE_DAILY.cfg "${DATA_DATE}"
