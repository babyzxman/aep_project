#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_REFILL_REFILL_AGG_SUBS_PREP_TOPUP_CTGRY_45D_001.sh
# Parameter      : 
# Project        : 
# Area           : REFILL
# Summary period : 
# Author         : Natthamon R.
# Date Created   : 2025-07-24
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "REFILL : ksh PreValidate_OLAP_REFILL_REFILL_AGG_SUBS_PREP_TOPUP_CTGRY_45D_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2


COUNT=$(vsql -U "${VSQL_USER}" -w "${VSQL_PASSWORD}" -h "${VSQL_HOST}" -d "${VSQL_DATABASE}" -Atc "
    SELECT COUNT(DISTINCT RECHRG_DTTM::DATE)
    FROM DTPVTC.REFILL_T_RECHARGE_DAILY
    WHERE RECHRG_DTTM::DATE BETWEEN ('${DATA_DATE}'::DATE - INTERVAL '44 days') AND '${DATA_DATE}'::DATE;
")


##-- Check data period of source table
if [ "$COUNT" -ne 45 ]; then
  echo "Failure 9999: The data table in ${DATA_DATE} DTPVTC.REFILL_T_RECHARGE_DAILY is not ready."
  exit 1
else
  echo "Validation passed: Data is available for 45 days ending ${DATA_DATE}."
fi
