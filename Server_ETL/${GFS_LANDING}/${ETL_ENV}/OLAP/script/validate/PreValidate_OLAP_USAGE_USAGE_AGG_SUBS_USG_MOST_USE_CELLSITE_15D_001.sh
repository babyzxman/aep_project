#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_USAGE_USAGE_AGG_SUBS_USG_MOST_USE_CELLSITE_15D_001.sh
# Parameter      : 
# Project        : 
# Area           : Usage
# Summary period : 
# Author         : Siriwan P.
# Date Created   : 2025-07-24
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_USAGE_USAGE_AGG_SUBS_USG_MOST_USE_CELLSITE_15D_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2


COUNT=$(vsql -U "${VSQL_USER}" -w "${VSQL_PASSWORD}" -h "${VSQL_HOST}" -d "${VSQL_DATABASE}" -Atc "
    SELECT COUNT(DISTINCT DT)
    FROM DTPVTA.FCT_USG_DAIL
    WHERE DT BETWEEN ('${DATA_DATE}'::DATE - INTERVAL '14 days') AND '${DATA_DATE}'::DATE;
")


##-- Check data period of source table
if [ "$COUNT" -ne 15 ]; then
  echo "Failure 9999: The data table in ${DATA_DATE} DTPVTA.FCT_USG_DAIL is not ready."
  exit 1
else
  echo "Validation passed: Data is available for 15 days ending ${DATA_DATE}."
fi
