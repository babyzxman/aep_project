#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_CMPGN_CMPGN_OB_NPS_RPRT_AUTO_MONTHLY_001.sh
# Parameter      :
# Project        :
# Area           : E-REFILL
# Summary period :
# Author         : Maytavee J.
# Date Created   : 2021-02-22
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_CMPGN_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

MNTH_ID=$(echo ${DATA_DATE} | cut -c1-6)
PREV_MNTH_ID=$(date -d "${DATA_DATE} - 30 day" +'%Y%m')

CheckFlag="Y"

MSG="VALIDATE DATA WEEKLY 2nd COMPLETE (DATE=${DATA_DATE})"

## RECONCILE DATA
VALID_QUERY=$(echo "
SELECT case when TRIM(TO_CHAR('${DATA_DATE}'::DATE +1, 'Day')) = 'Monday' and extract(day from '${DATA_DATE}'::DATE +1) = 3 then 'N' else 'Y' END AS FLAG;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"
RESULT=$(vsql -qtc "${VALID_QUERY}" | awk '{print $1}')

if [ "${RESULT}" == "Y" ]
then
  echo "INFO: ${MSG} ... complete"
  Func_Insert_Validate_Log "SUCCESS" "${MSG}"
  exit 0
else
  echo "ERROR: ${MSG} ... failed"
  Func_Insert_Validate_Log "FAIL" "${MSG}"
  exit 1
fi
