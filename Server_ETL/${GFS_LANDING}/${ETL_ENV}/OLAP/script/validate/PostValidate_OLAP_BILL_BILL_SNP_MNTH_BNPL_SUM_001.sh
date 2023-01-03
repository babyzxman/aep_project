#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_BILL_BILL_SNP_MNTH_BNPL_SUM_001.sh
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
MNTH_ID=$(echo ${DATA_DATE} | cut -c1-6)
PREV_MNTH_ID=$(date -d "${DATA_DATE} - 30 day" +'%Y%m')

CheckFlag="Y"

## VALIDATE DATA
MSG="Check Invoice Amount from BIRPT030 & AFARI018"

VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*) > 0 THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM (
		SELECT
			A.*
			,'XXX'
			,B.*
			,ZEROIFNULL(A.BILL_AMNT) - ZEROIFNULL(B.BILL_AMNT) AS DIFF_BILL_AMNT
		FROM
		(
		SELECT 
			MNTH_ID
			,'030' AS CAT
			,INVOICE_NO	
			,SUM(ZEROIFNULL(BILL_AMNT))+SUM(ZEROIFNULL(TRMNT_FORCE_CHRN_AMNT)) AS BILL_AMNT
		FROM ${DB_AGG}.SNP_MNTH_BNPL_SUM WHERE MNTH_ID = '${MNTH_ID}'
		AND INVOICE_NO IS NOT NULL
		GROUP BY 1,2,3
		) AS A

		full outer join 

		(
		select 
			inv_mnth AS mnth_id
			,'018' as cat
			,substr(bill_stmt_id, 4) as INVOICE_NO
			,sum(CHRG_AMNT) as BILL_AMNT
		FROM ${DB_AGG}.MNTH_BILL_BNPL_DETL
		WHERE INV_MNTH = '${MNTH_ID}'
		group by 1,2,3
		) AS B
			ON A.mnth_id = B.mnth_id
			AND A.INVOICE_NO = B.INVOICE_NO
		WHERE ZEROIFNULL(A.BILL_AMNT) - ZEROIFNULL(B.BILL_AMNT) <> 0 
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
