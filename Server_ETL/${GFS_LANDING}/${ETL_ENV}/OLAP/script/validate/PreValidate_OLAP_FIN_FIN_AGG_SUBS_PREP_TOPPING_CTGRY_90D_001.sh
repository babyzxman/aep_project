#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_AGG_SUBS_PREP_TOPPING_CTGRY_90D_001.sh
# Parameter      : 
# Project        : 
# Area           : FIN
# Summary period : 
# Author         : Phuwasit C.
# Date Created   : 2025-07-24
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_AGG_SUBS_PREP_TOPPING_CTGRY_90D_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2


COUNT=$(vsql -U "${VSQL_USER}" -w "${VSQL_PASSWORD}" -h "${VSQL_HOST}" -d "${VSQL_DATABASE}" -Atc "
    SELECT COUNT(DISTINCT CHRG_DTTM::DATE)
    FROM DTPVTA.FCT_DAIL_TOPPING
    WHERE CHRG_DTTM::DATE BETWEEN ('${DATE_DATE}'::DATE - INTERVAL '89 days')::DATE AND '${DATE_DATE}'::DATE;
")


##-- Check data period of source table
if [ "$COUNT" -ne 90 ]; then
  echo "Failure 9999: The data table in ${DATA_DATE} DTPVTA.FCT_DAIL_TOPPING is not ready."
  exit 1
else
  echo "Validation passed: Data is available for 90 days ending ${DATA_DATE}."
fi
