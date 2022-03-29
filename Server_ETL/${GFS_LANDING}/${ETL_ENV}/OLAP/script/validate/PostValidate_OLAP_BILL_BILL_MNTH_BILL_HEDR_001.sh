#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_BILL_BILL_MNTH_BILL_HEDR_001.sh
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
SELECT MIN(CASE WHEN TGT.TOTL_CHRG_AMT <> SRC.TOTL_CHRG_AMT THEN 'N' ELSE 'Y' END) AS VALID_FLAG
FROM (SELECT CO_TYPE_CD
            ,SUM(ZEROIFNULL(TOTL_CHRG_AMT)) AS TOTL_CHRG_AMT
      FROM  ${DB_AGG}.MNTH_BILL_HEDR
      WHERE BILL_PERD = ${PREV_MNTH_ID}
      AND   BILL_CYC_ID = ${CycleNo}
      GROUP BY 1
     ) TGT
FULL JOIN
     (SELECT COMP_CD AS CO_TYPE_CD
            ,SUM(INV_AMT) AS TOTL_CHRG_AMT
      FROM  ${DB_COMMON}.BILL_T_INVOICE AS INV
      WHERE INV_TYPE_CD = '0'       /* 0 : BILLING STATEMENT */
      AND   BILL_MNTH = ${PREV_MNTH_ID}
      AND   BILL_CYCL = ${CycleNo}
      GROUP BY 1
     ) AS SRC
ON 1=1 ;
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
