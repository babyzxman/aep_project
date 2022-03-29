#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_BILL_BILL_MNTH_BILL_CHRG_DETL_001.sh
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
PREV_MNTH_ID=$(date -d "${DATA_DATE} - 30 day" +'%Y%m')

CheckFlag="Y"

## RECONCILE DATA
MSG="RECONCILE DATA (BILL_PERD=${PREV_MNTH_ID}, BILL_CYC_ID=${CycleNo})"

VALID_QUERY=$(echo "
SELECT MIN(CASE WHEN TGT.CHRG_AMT <> SRC.CHRG_AMT THEN 'N' ELSE 'Y' END) AS VALID_FLAG
FROM (SELECT BILL_STMT_ID, SUM(CHRG_AMT) AS CHRG_AMT
      FROM  ${DB_AGG}.MNTH_BILL_CHRG_DETL
      WHERE BILL_PERD = ${PREV_MNTH_ID}
      AND   BILL_CYC_ID = ${CycleNo}
      GROUP BY 1
     ) TGT
FULL JOIN
     (SELECT INV.INV_ID AS BILL_STMT_ID, SUM(BUS.CHRG_AMT) AS CHRG_AMT
      FROM  ${DB_COMMON}.BILL_T_INVOICE AS INV
      INNER JOIN ${DB_COMMON}.BILL_A_BILL_USAGE_SUMMARY AS BUS
      ON    INV.INV_ID = BUS.INV_ID
      AND   INV.BILL_MNTH = ${PREV_MNTH_ID}
      AND   INV.BILL_CYCL = ${CycleNo}
      GROUP BY 1
     ) AS SRC
ON   TGT.BILL_STMT_ID = SRC.BILL_STMT_ID
;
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
