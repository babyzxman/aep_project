#!/bin/bash
##########################################################################################
# Script Name    : REFILL_D_RECHARGE_CHANNEL_vertica.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - REFILL_D_RECHARGE_CHANNEL
# Summary period : Monthly/Daily
# Author         : Apicharn L.
# Date Created   : 2020-09-18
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
## Ebiz_OLAP_Master_Control.ksh DMS_T_ORDER_ITEM.cfg "${DATA_DATE}"
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} REFILL_D_RECHARGE_CHANNEL_vertica.cfg "${DATA_DATE}"
