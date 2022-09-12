#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_DMS_DMS_DIM_SELL_OUT_DFC_001.sh
# Parameter      :
# Project        :
# Area           : DMS
# Summary period :
# Author         : Kosin Y.
# Date Created   : 2022-08-24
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

MSG="Reconcile No. Of Records from BNPL and LCBS."

## RECONCILE DATA
VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*) > 0 THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM (SELECT 
	DATE '${DATA_DATE}' AS DAY_ID
	,SUM(BNPL_NO_OF_ORDER) AS BNPL_NO_OF_ORDER
	,SUM(BNPL_NO_OF_RETURN) AS BNPL_NO_OF_RETURN
	,SUM(LCBS_NO_OF_ORDER) AS LCBS_NO_OF_ORDER
	,SUM(LCBS_NO_OF_RETURN) AS LCBS_NO_OF_RETURN
	,CASE WHEN COUNT(*) = 0 THEN 'Y' ELSE 'N' END AS VALID_FLAG	
FROM (
	SELECT 
		A.*
		,'###'
		,B.* 
	FROM
	(
		SELECT 
			BUSINESS_DATE AS BNPL_DAY_ID
			,'BNPL' AS BNPL_SRC_TYPE
			,COUNT(DISTINCT SALE_ORDER_ID) AS BNPL_NO_OF_ORDER
			,COUNT(DISTINCT RETURN_DOCUMENT_NUMB) AS BNPL_NO_OF_RETURN
		FROM ${DB_AGG}.DIM_SELL_OUT_DFC AS A
		WHERE (
			BUSINESS_DATE::DATE = DATE '${DATA_DATE}'
			OR SALE_RETURN_DATE::DATE = DATE '${DATA_DATE}'
		)
		GROUP BY 1 ,2
	) AS A
	FULL OUTER JOIN 
	(
		SELECT
				instalment_start_date::DATE AS LCBS_DAY_ID  
				,'LCBS' AS LCBS_SRC_TYPE 
				,COUNT(DISTINCT SALE_ORDER_ID) AS LCBS_NO_OF_ORDER
				,COUNT(DISTINCT CASE WHEN NULLIF(closure_description,'Q') = 'Expire Sale Return' THEN SALE_ORDER_ID END) AS LCBS_NO_OF_RETURN
		FROM ${DB_BASE}.DWR_LCBS_INSTALLMENT_PLAN_DETAIL
		WHERE (
			INSTALMENT_START_DATE::DATE = DATE '${DATA_DATE}'
			OR(
				STATUS = 4
				AND NULLIF(closure_description,'Q') = 'Expire Sale Return'
				AND UPDATE_DATE_TIME::DATE = DATE '${DATA_DATE}'
			)
		) 
		GROUP BY 1 ,2 
	) AS B
	ON A.BNPL_DAY_ID = B.LCBS_DAY_ID 
	WHERE (
		ZEROIFNULL(BNPL_NO_OF_ORDER) <> ZEROIFNULL(LCBS_NO_OF_ORDER)
		OR ZEROIFNULL(BNPL_NO_OF_RETURN) <> ZEROIFNULL(LCBS_NO_OF_RETURN)
	)
) AS VALID
GROUP BY 1)A ;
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
