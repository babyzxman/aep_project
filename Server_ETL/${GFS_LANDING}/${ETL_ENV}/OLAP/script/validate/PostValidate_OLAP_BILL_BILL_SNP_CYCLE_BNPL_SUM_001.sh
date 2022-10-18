#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_BILL_BILL_SNP_CYCLE_BNPL_SUM_001.sh
# Parameter      :
# Project        :
# Area           : Billing
# Summary period :
# Author         : Kosin Y.
# Date Created   : 2022-10-18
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

## VALIDATE DATA
MSG="Check Sale Order missing for invoice first plan"

VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*) > 0 THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM (SELECT SALE_ORDER_ID FROM ${DB_AGG}.SNP_CYCLE_BNPL_SUM  WHERE TOTAL_INVOICE like '2%' GROUP BY 1
      HAVING COUNT(SALE_ORDER_ID) > 1
     ) A ;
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
