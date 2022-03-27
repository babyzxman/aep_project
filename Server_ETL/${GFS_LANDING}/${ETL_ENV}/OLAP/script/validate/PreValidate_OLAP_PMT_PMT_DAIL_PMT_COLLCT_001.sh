#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PMT_PMT_DAIL_PMT_COLLCT_001.sh
# Parameter      : 
# Project        : 
# Area           : Payment
# Summary period : 
# Author         : Aman.M
# Date Created   : 2020-09-16
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_PMT_PMT_DAIL_PMT_COLLCT_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"


cbsTable="
DWO_CBS_ACCOUNT
DIM_CBS_DC_ACTION
DWO_CBS_OFFER_CREDIT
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
DIM_CCB_CS_CORP_SGMT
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
SCD1_DWR_CBS_AR_DIC_CHANNEL
SCD1_DWR_CBS_AR_TS_I18N_RESOURCE
PMT_POS_T_PAYMENT_POSPAID_DAILY
PMT_ADJ_T_PAYMENT_POSPAID_DAILY
SCD1_DWR_CBS_AR_DIC_TRX_TYPE
SCD1_DWR_CBS_AR_DIC_PAYMENT_METHOD
SCD1_DWR_CCB_CS_SUBR_PCN
SCD2_DWR_CCB_STATUS_HIST
SCD2_DWR_ACCT_STATUS_HIST
SCD2_DWR_ACCT_GROUP_CD_HIST
SCD1_DWR_CCB_CS_CORP_MAST
SCD1_DWR_CCB_CS_SBSP_PCN
SCD1_DWR_CBS_DC_ACCT_GRP_REL
SCD1_DWR_CBS_DC_TASK_ORDER
SCD1_DWR_CBS_OFFER_CREDIT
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


PrevTable="
PMT_DAIL_PMT_COLLCT
"
echo "${PrevTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done
 

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
