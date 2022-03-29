#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PMT_DAIL_CORP_OVERDUE_PYMT_001.sh
# Parameter      : 
# Project        : 
# Area           : Payment
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2020-11-10
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_PMT_DAIL_CORP_OVERDUE_PYMT_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

SrcTable="
DWO_CCB_CS_DUAL_DETL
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
SUB_MAST_CORP_GRP
SCD1_DWR_CCB_CS_CUST
SCD2_DWR_ACCT_CLASS_HIST
SCD2_DWR_ACCT_GROUP_CD_HIST
SCD1_DWR_CCB_CS_DUAL_MAST
SCD1_DWR_CCB_CS_SUBR_PCN
BILL_T_INVOICE
PMT_T_PAYMENT_ALLOC_DAILY
PMT_ADJ_T_PAYMENT_POSPAID_DAILY
PMT_POS_T_PAYMENT_POSPAID_DAILY
BILL_A_WRITEOFF_INVOICE_LINE
SCD2_DWR_ACCT_DUNNING_GROUP_HIST
SCD1_DWR_DUNNING_EXTRA_CREDIT_TERM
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


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
