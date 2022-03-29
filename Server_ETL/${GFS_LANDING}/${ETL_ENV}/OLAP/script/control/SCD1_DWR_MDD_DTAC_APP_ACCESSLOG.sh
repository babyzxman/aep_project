#!/bin/bash
##########################################################################################
# Script Name    : SCD1_DWR_MDD_DTAC_APP_ACCESSLOG.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - SCD1_DWR_MDD_DTAC_APP_ACCESSLOG
# Summary period : Monthly/Daily
# Author         : Puvadee I.
# Date Created   : 2020-08-24
##########################################################################################
. ${HOME}/setpath.sh

## cd /usr/home/aepuser/OLAP/script/control
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepuser'
export DATA_DATE="$1"

if [[ "${DATA_DATE}" == "" ]]; then
    DATA_DATE=`vsql -qtc "select to_char(current_date-1,'YYYYMMDD')"|awk '{print $1}' | head -1`
fi

echo "DATA_DATE=$DATA_DATE"
## Ebiz_OLAP_Master_Control.ksh SCD1_DWR_MDD_DTAC_APP_ACCESSLOG.cfg "${DATA_DATE}"
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} SCD1_DWR_MDD_DTAC_APP_ACCESSLOG.cfg "${DATA_DATE}"

