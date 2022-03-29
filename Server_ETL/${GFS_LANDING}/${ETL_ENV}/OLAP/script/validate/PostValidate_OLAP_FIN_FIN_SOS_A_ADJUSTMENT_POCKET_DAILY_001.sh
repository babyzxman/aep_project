#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_FIN_FIN_CPA_A_ADJUSTMENT_POCKET_DAILY_001.sh
# Parameter      : Process_Name, Data_Date
# Project        : AEP
# Area           : FINANCE
# Summary period :
# Author         : Puvadee I.
# Date Created   : 2021-02-03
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

CheckFlag="Y"

MSG=" 
  - Data on ${PROCESS_NAME} (${DATA_DATE}) is"

## CHECK RECORDS OF DATA
VALID_QUERY=$(echo "

SELECT CASE WHEN COUNT(*) = 0 THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM ${DB_COMMON}.FINANCE_A_ADJUSTMENT_POCKET_DAILY
WHERE BUSINESS_DATE = DATE '${DATA_DATE}'
AND PROCESS_NAME = '${PROCESS_NAME}' ;

")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

