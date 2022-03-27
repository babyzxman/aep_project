#!/bin/bash
##########################################################################################
# Script Name    : VC2IM_DIM_DEF_SIM_COST_PRICE_MAST.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - VC2IM_DIM_DEF_SIM_COST_PRICE_MAST
# Summary period : 
# Author         : Thanyalak S.
# Date Created   : 2020-11-24
##########################################################################################
. ${HOME}/setpath.sh

cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})

if [[ "${DATA_DATE}" == "" ]]; then
    DATA_DATE=`vsql -qtc "select to_char(current_date,'YYYYMMDD')"|awk '{print $1}' | head -1`
fi

echo "DATA_DATE=$DATA_DATE"
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"
