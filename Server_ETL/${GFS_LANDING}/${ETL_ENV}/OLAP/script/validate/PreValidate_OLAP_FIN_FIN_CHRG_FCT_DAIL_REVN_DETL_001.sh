#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_CHRG_FCT_DAIL_REVN_DETL_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2021-01-07
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_CHRG_FCT_DAIL_REVN_DETL_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

SrcTable="
DWR_DIM_USG_SVC_TYPE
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
IUSAGE_USG_A_USAGE_DAILY
PRM_PRM_D_PARTNER_SERVICE
USAGE_USG_D_CBS_PRM_NTWK_OPTR
SUB_SBSCRPN_LOGIC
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
  - Data source of ${DB_COMMON}.USG_A_POCKET_USAGE_DAILY on (${DATA_DATE}) is"

## CHECK RECORDS OF DATA
VALID_QUERY=$(echo "

SELECT 
	CASE WHEN COUNT(DISTINCT USG_TYPE_CD) < 5 THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM
(
	SELECT 
		USG_TYPE_CD
		,SUM(SUB_ACCT_CHRG_AMT) AS CHRG_AMT 
	FROM ${DB_COMMON}.USG_A_POCKET_USAGE_DAILY
	WHERE DATA_DT = DATE '${DATA_DATE}'
	AND PRE_PST_NOW_PMT_CD = 1
	AND POCK_CD IN ('2000', '2200', '3000')
	GROUP BY 1 
	HAVING SUM(SUB_ACCT_CHRG_AMT) <> 0 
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
