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
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

## cd /usr/home/aepuser/OLAP/script/control
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA='IIC'

if [[ "${DATA_DATE}" == "" ]]; then
    DATA_DATE=`vsql -qtc "select to_char(current_date,'YYYYMMDD')"|awk '{print $1}' | head -1`
fi

echo "DATA_DATE=$DATA_DATE"
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"

#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "Y" "${DATA_DATE}"

. ${OLAP_MASTER_CONTROL} DAIL_IC_CALLER_TMBN1_RR.cfg "${DATA_DATE}"
#. ${SPARK_MASTER_CONTROL} DAIL_IC_CALLER_TMBN1.cfg "${DATA_DATE}"
. ${OLAP_MASTER_CONTROL} DAIL_IC_CALLER_TMBN2_RR.cfg  "${DATA_DATE}"

## -- Reconcile Data
#. ${PATH_ENGINE}/aep_reconcile.sh -job ${PROCESS_NAME} -bd ${DATA_DATE}
