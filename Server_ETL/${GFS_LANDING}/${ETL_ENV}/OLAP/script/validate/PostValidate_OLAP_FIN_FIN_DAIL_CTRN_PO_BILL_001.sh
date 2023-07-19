#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_FIN_FIN_DAIL_CTRN_PO_BILL_001.sh
# Parameter      : Process_Name, Data_Date
# Project        : AEP
# Area           : FINANCE
# Summary period :
# Author         : Kosin Y
# Date Created   : 2023-07-04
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

MSG="Failure 9999 :Reconcile Revenue and Invoice not equals."

## CHECK RECORDS OF DATA
VALID_QUERY=$(echo "
 

SELECT CASE WHEN COUNT(*) > 0 THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM
(
SELECT 
        A.*
        ,'XX'
        ,B.*
        ,ZEROIFNULL(A.TTL_INV_AMNT) - ZEROIFNULL(B.TTL_INV_AMNT) AS DIFF_INV_AMT
    FROM
    (
        SELECT 
            DATE'${DATE_DATE}' AS DAY_ID
           ,SUM(TTL_INV_AMNT) AS TTL_INV_AMNT
        FROM ${DB_AGG}.DAIL_CTRN_PO_BILL
        WHERE BUSINESS_DATE = DATE'${DATE_DATE}'
        GROUP BY 1 
    ) AS A
    FULL OUTER JOIN 
    (
        SELECT
            DATE'${DATE_DATE}' AS DAY_ID
           ,SUM(CAST(ZEROIFNULL(INV_AMT) AS DECIMAL(38,4))) AS TTL_INV_AMNT
        FROM ${DB_COMMON}.BILL_T_INVOICE
        WHERE INV_MNTH    = ${MONTH_ID}
        AND   BILL_CYCL   = ${CYCLE_NO}
        AND   INV_TYPE_CD = 0 
        GROUP BY 1 
    ) AS B
    ON A.DAY_ID = B.DAY_ID
    WHERE ZEROIFNULL(A.TTL_INV_AMNT) - ZEROIFNULL(B.TTL_INV_AMNT) <> 0
") AS A 

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

