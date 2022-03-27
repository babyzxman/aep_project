#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_BILL_BILL_MNTH_CURR_AGING_DETL_001.sh
# Parameter      :
# Project        :
# Area           : Billing
# Summary period :
# Author         : Naruebej H.
# Date Created   : 2020-11-04
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_MNTH_ID=$(date -d "${DATA_DATE} - 30 day" +'%Y%m')

CheckFlag="Y"

MSG="CHECK NO OF CYCLE IN TARGET (BILL_MNTH=${PREV_MNTH_ID})"

VALID_QUERY=$(echo "
SELECT COUNT(DISTINCT BILL_CYC_ID) AS N_CYCLE
FROM ${DB_AGG}.MNTH_CURR_AGING_DETL
WHERE BILL_MNTH = ${PREV_MNTH_ID}
AND TRANS_TYPE = 'BLL' ;
")

echo "CHECKING STATEMENT ==> ${VALID_QUERY}"

RESULT=$(vsql -qtc "${VALID_QUERY}" | awk '{print $1}')

if [ "x${RESULT}" == "x" ]
then
  exit 1
else
  echo "INFO: ${MSG} = ${RESULT} CYCLE"
  exit 0
fi
