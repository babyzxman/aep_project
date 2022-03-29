#!/bin/bash
##########################################################################################
# Script Name    : PRM_D_POS_SERVICELV_SPECIALNUMBER.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - PRM_D_POS_SERVICELV_SPECIALNUMBER
# Summary period : Monthly/Daily
# Author         : Gun Thep-injai.
# Date Created   : 2020-02-12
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
## Ebiz_OLAP_Master_Control.ksh SUM_DWO_CBS_AR_LOG_TRX.cfg "${DATA_DATE}"
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} PRM_D_POS_SERVICELV_SPECIALNUMBER.cfg "${DATA_DATE}"
