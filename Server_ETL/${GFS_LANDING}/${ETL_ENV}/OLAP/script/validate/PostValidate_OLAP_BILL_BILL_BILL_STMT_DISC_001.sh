#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_BILL_BILL_BILL_STMT_DISC_001.sh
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

MSG="RECONCILE DATA (BILL_PERD=${PREV_MNTH_ID}, BILL_CYC_ID=${CycleNo})"

## RECONCILE DATA
VALID_QUERY=$(echo "
SELECT CASE WHEN TGT.TGT_CNT <> SRC.SRC_CNT THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM (SELECT 'TGT' AS TGT_FLAG, COUNT(DISTINCT BILL_STMT_ID) AS TGT_CNT
      FROM  ${DB_AGG}.BILL_STMT_DISC
      WHERE BILL_CYC_ID = ${CycleNo}
      AND   BILL_PRD = ${MNTH_ID}
      AND   INV_MNTH = ${PREV_MNTH_ID}
     ) TGT
FULL JOIN
     (SELECT 'SRC' AS SRC_FLAG, COUNT(DISTINCT INV.INV_ID)AS SRC_CNT
      FROM  ${DB_COMMON}.BILL_T_INVOICE AS INV
      INNER JOIN ${DB_COMMON}.BILL_A_BILL_CHARGE AS BC
      ON    INV.INV_ID = BC.INV_ID
      WHERE INV.INV_TYPE_CD = '0'
      AND   INV.BILL_MNTH = ${PREV_MNTH_ID}
      AND   INV.BILL_CYCL = ${CycleNo}
      AND   BC.BILL_MNTH = ${PREV_MNTH_ID}
      AND   BC.BILL_CYCL = ${CycleNo}
     ) AS SRC
ON 1 = 1 ;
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
