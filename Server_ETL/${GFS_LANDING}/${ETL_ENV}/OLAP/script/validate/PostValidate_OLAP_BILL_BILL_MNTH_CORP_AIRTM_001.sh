#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_BILL_BILL_MNTH_CORP_AIRTM_001.sh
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
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2
MONTH_ID=$(date -d "${DATA_DATE}" +'%Y%m')
PREV_MONTH_ID=$(date -d "${DATA_DATE} - 1 months" +'%Y%m')

## -- GET CYCLE NO
Func_Bill_Cycle ${DATA_DATE}
if [ ${BC_CYCLE_NO} -eq 0 ]
then
  echo "ERROR: Invalid CYCLE_NO = ${BC_CYCLE_NO}, Please recheck date parameter"
  exit 1
fi

CYCLE_ID=${BC_CYCLE_NO}

CheckFlag="Y"

## VALIDATE DATA
MSG="RECONCILE DATA IN ${DB_AGG}..MNTH_CORP_AIRTM ON ${MONTH_ID} Cycle ${CYCLE_ID}"

VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*) > 0 THEN 'N' ELSE 'Y' END
FROM ( SELECT TGT.TGT_FLAG,
       TGT.TGT_CNT,
       SRC.SRC_FLAG,
       SRC.SRC_CNT
  FROM (
        /*############################ TARGET T3 ########################*/
        SELECT 'TGT' AS TGT_FLAG, 
               COUNT(DISTINCT BILL_STMT_ID) AS TGT_CNT
        FROM   ${DB_AGG}.MNTH_CORP_AIRTM
        WHERE BILL_CYC_ID  =  ${CYCLE_ID}
          AND BILL_PRD     =  ${MONTH_ID}
          AND INV_MNTH     =  ${PREV_MONTH_ID}
          AND PROCESS_NAME = 'BILL_MNTH_CORP_AIRTM'
       ) TGT
  FULL JOIN (
        /*############################ SOURCE T2 ########################*/
        SELECT 'SRC' AS SRC_FLAG,
               COUNT(DISTINCT BILL_STMT_ID)AS SRC_CNT                              
        FROM   ${DB_STAGE}.VOL_BILL_LV_MAIN
        ) AS SRC
        ON 1 = 1
) XX
WHERE SRC_CNT <> TGT_CNT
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
