#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_BILL_OB_MNTH_INV_HIST_001.sh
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
MONTH_ID=$(echo ${DATA_DATE} | cut -c1-6)

CheckFlag="Y"

## VALIDATE DATA
MSG="Compare Source and Target IN ${DB_AGG}.OB_MNTH_INV_HIST"

VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*)>0 THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM (
SELECT 
    A.INV_NUMB AS TGT_INV_NUMB
    ,A.CUST_NUMB AS TGT_CUST_NUMB
    ,B.INV_NUMB AS SRC_INV_NUMB
    ,B.CUST_NUMB AS SRC_CUST_NUMB
FROM
(
    SELECT DISTINCT
        INV_NUMB
        ,CUST_NUMB
    FROM
        ${DB_AGG}.OB_MNTH_INV_HIST
    WHERE TO_CHAR(TRNS_DATE,'YYYYMM') = '${MONTH_ID}'
) AS A
FULL OUTER JOIN
(
    SELECT
         INFO.HOST_INV_NUM AS INV_NUMB
        ,INFO.ACCT_ID AS CUST_NUMB
    FROM  ${DB_AGG}.INV_INFO AS INFO
    INNER JOIN ${DB_COMMON}.BILL_T_INVOICE AS INV
    ON    INFO.INV_ID = INV.INV_ID
    INNER JOIN ${DB_BASE}.DWR_ACCT_CLASS_HIST AS ACH
    ON    INFO.ACCT_ID = ACH.ACCT_ID
    AND   INFO.INV_DATE BETWEEN ACH.RCRD_STRT_DT AND ACH.RCRD_END_DT
    WHERE TO_CHAR(INV.TRNS_DATE,'YYYYMM') = '${MONTH_ID}'
    AND   INFO.INV_RSN_TYPE = 'BLL'
    AND   ACH.CLSSFCN_TYP_CD IN ('I', 'S')
) AS B
    ON A.INV_NUMB = B.INV_NUMB
    AND A.CUST_NUMB = B.CUST_NUMB
WHERE A.INV_NUMB IS NULL OR B.INV_NUMB IS NULL 
) C;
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

