#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_BILL_BILL_T_INVOICE_001.sh
# Parameter      :
# Project        :
# Area           : Billing
# Summary period :
# Author         : Naruebej H.
# Date Created   : 2020-11-06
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
MSG="CHECK INVOICE DUPLICATE IN ${DB_COMMON}.BILL_T_INVOICE"

VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*) > 0 THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM (SELECT INV_ID 
      FROM  ${DB_COMMON}.BILL_T_INVOICE 
      WHERE BUSINESS_DATE = '${DATA_DATE}'::DATE
      GROUP BY 1
      HAVING COUNT(INV_ID) > 1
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
