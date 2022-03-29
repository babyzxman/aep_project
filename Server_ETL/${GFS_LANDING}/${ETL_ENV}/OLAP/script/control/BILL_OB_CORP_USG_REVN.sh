#!/bin/bash
##########################################################################################
# Script Name    : IC_RERATED_CDR.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - IC_RERATED_CDR
# Summary period : Monthly/Daily
# Author         : Anon Y.
# Date Created   : 2020-07-23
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

. ${OLAP_MASTER_CONTROL} BILL_OB_CORP_USG_REVN.cfg  "${DATA_DATE}"

