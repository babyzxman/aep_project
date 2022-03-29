#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_DAIL_POP_SUBR_REVN_AEP_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2020-12-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_DAIL_POP_SUBR_REVN_AEP_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"


SrcTable="
DIM_CCB_CS_PKGP_EIS
DIM_CCB_CS_EIS_GRUP
DIM_DEF_CLSTR_PACK_FEE
DIM_DEF_CBS_OFFER_RANGE
DIM_DEF_CBS_CALL_TYPE_HCRY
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
SCD1_DWR_CCB_CS_CUST_PMTN
SCD1_DWR_CCB_CS_SUBR_PCN
SCD1_DWR_CCB_CS_PKPL_PCN
SCD1_DWR_CCB_CS_SPKD_PCN
FIN_POS_A_CHARGE_DAILY
FIN_POS_A_TRANSFER_DAILY
IUSAGE_USG_A_USAGE_DAILY
SUB_MAPP_PACK
#FIN_POS_3BB_A_CHARGE_DAILY_EXTRNL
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
  - Data source of ${DB_COMMON}.USG_A_USAGE_DAILY on (${DATA_DATE}) is"

## CHECK RECORDS OF DATA
VALID_QUERY=$(echo "

SELECT 
	CASE WHEN COUNT(DISTINCT SRVC_TYPE_CD) < 5 THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM
(
	SELECT 
		SRVC_TYPE_CD
		,SUM(NTWK_ACTY_CHRG_AMT) AS CHRG_AMT 
	FROM ${DB_COMMON}.USG_A_USAGE_DAILY
	WHERE DATA_DT = DATE '${DATA_DATE}'
	AND PRE_PST_NOW_PMT_CD = 1
	GROUP BY 1 
	HAVING SUM(NTWK_ACTY_CHRG_AMT) <> 0 
) AS A ;

")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi
  

# ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
# if [ $? -ne 0 ]
# then
#   CheckFlag="N"
# fi


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
