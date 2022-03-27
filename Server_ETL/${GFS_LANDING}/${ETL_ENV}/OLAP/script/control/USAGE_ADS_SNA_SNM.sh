#!/bin/bash
##########################################################################################
# Script Name    : USAGE_ADS_SNA_SNM.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Usage
# Summary period : Monthly
# Author         : Khachornpop W.
# Date Created   : 2021-02-18
##########################################################################################
. ${HOME}/setpath.sh

## cd /usr/home/aepuser/OLAP/script/control
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$1"

if [[ "${DATA_DATE}" == "" ]]; then
    DATA_DATE=`vsql -qtc "select to_char(current_date,'YYYYMMDD')"|awk '{print $1}' | head -1`
fi

echo "DATA_DATE=$DATA_DATE"
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"

. ${OLAP_MASTER_CONTROL} USAGE_ADS_SNA_SNM.cfg  "${DATA_DATE}"

