#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_BILL_BILL_FCT_MNTH_BILL_001.sh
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

MNTH_ID=$(echo ${DATA_DATE} | cut -c1-6)

CheckFlag="Y"

## VALIDATE DATA
MSG="CHECK INVOICE DUPLICATE IN ${DB_AGG}.FCT_MNTH_BILL"

VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*) > 0 THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM (SELECT BILL_STMT_ID 
      FROM ${DB_AGG}.FCT_MNTH_BILL 
      WHERE MNTH_ID = ${MNTH_ID}
      AND BILL_CYCL = ${CycleNo}
      GROUP BY 1
      HAVING COUNT(BILL_STMT_ID) > 1
     ) A;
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
