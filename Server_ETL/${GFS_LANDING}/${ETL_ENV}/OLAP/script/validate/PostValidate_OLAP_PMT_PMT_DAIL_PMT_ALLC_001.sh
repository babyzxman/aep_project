#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_PMT_PMT_DAIL_PMT_ALLC_001.sh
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
  - Reconcile Check Source and Target. Data on ${PROCESS_NAME} (${DATA_DATE})  is"

## CHECK RECORDS OF DATA
VALID_QUERY=$(echo "

SELECT
        CASE WHEN ABS(SRC.CNT - TGT.CNT) > 10 THEN 'N' ELSE 'Y' END AS VALID_FLAG
		,SRC.CNT
		,TGT.CNT
		,ABS(SRC.CNT - TGT.CNT) AS DIFF
FROM
(
        SELECT COUNT(DISTINCT PMT_ID||INV_ID)  AS CNT
        FROM ${DB_COMMON}.PMT_T_PAYMENT_ALLOC_DAILY
        WHERE BUSINESS_DATE = DATE '${DATA_DATE}'
) AS SRC
CROSS JOIN
(
        SELECT COUNT(DISTINCT PMT_ID||INV_ID) AS CNT
        FROM ${DB_AGG}.DAIL_PMT_ALLC
        WHERE ( NRML_ALLC_DATE = DATE '${DATA_DATE}' OR ALLC_PMT_DATE = DATE '${DATA_DATE}')
) AS TGT  ;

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

