#!/bin/bash
##########################################################################################
# Script Name    : IUSAGE_TXF_MAST_CELL_SITE.sh 
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - IUSAGE_TXF_MAST_CELL_SITE.sh 
# Summary period : Monthly/Daily
# Author         : Gun Thep-injai.
# Date Created   : 2020-02-12
##########################################################################################
. ${HOME}/setpath.sh

cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$1"

if [[ "${DATA_DATE}" == "" ]]; then
    DATA_DATE=`vsql -qtc "select to_char(current_date,'YYYYMMDD')"|awk '{print $1}' | head -1`
fi

echo "DATA_DATE=$DATA_DATE"
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} IUSAGE_TXF_MAST_CELL_SITE.cfg "${DATA_DATE}"

