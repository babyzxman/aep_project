#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_DAIL_OB_PP_PPUS_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2020-12-28
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_DAIL_OB_PP_PPUS_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"


cbsTable="
DIM_CBS_TS_PRODUCTOFFER
"
echo "${cbsTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${NEXT_DATE_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done


SrcTable="
DIM_DEF_CBS_CALL_TYPE_HCRY
DIM_DEF_CBS_OFFER_RANGE
"
echo "${SrcTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done


ProcTable="
IUSAGE_USG_A_USAGE_DAILY_PRE
PRM_PRM_D_PARTNER_SERVICE
FIN_CPA_A_RETURN_DAILY
FIN_PRE_A_CHARGE_DAILY
FIN_SOS_A_RETURN_DAILY
FIN_PRE_A_TRANSFER_DAILY
FIN_PRE_A_ADJUSTMENT_DAILY
FIN_EXPR_A_ADJUSTMENT_DAILY
REFILL_GFT_REFILL_A_BONUS_DAILY
REFILL_GFT_RECUR_REFILL_A_BONUS_DAILY
REFILL_MGR_REFILL_A_BONUS_DAILY
REFILL_GFT_HAPPYBANK_REFILL_A_BONUS_DAILY
REFILL_HAPPYBANK_REFILL_A_BONUS_DAILY
REFILL_GFT_ONETIME_REFILL_A_BONUS_DAILY
REFILL_PRELOAD_REFILL_A_BONUS_DAILY
REFILL_VOU_REFILL_A_RECHARGE_DAILY
REFILL_MGR_REFILL_A_RECHARGE_DAILY
"
echo "${ProcTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done


MSG=" 
  - Data source of ${DB_COMMON}.USG_A_USAGE_DAILY_PRE on (${DATA_DATE}) is"

## CHECK RECORDS OF DATA
VALID_QUERY=$(echo "

SELECT 
	CASE WHEN COUNT(DISTINCT SRVC_TYPE_CD) < 5 THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM
(
	SELECT 
		SRVC_TYPE_CD
		,SUM(NTWK_ACTY_CHRG_AMT) AS CHRG_AMT 
	FROM ${DB_COMMON}.USG_A_USAGE_DAILY_PRE   
	WHERE DATA_DT = DATE '${DATA_DATE}'
	AND PRE_PST_NOW_PMT_CD = 0
	GROUP BY 1 
	HAVING SUM(NTWK_ACTY_CHRG_AMT) <> 0 
) AS A ;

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
