#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_BILL_BILL_INF_INFO_001.sh
# Parameter      :
# Project        :
# Area           : Billing
# Summary period :
# Author         : Naruebej H.
# Date Created   : 2020-12-17
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

CheckFlag="Y"
##-- CHECK PROCESS AS OF BUSINESS DATE
for CheckProcess in BILL_A_BILL_CHARGE BILL_A_BILL_USAGE_SUMMARY BILL_T_INVOICE SUB_SBSCRPN_LOGIC PMT_T_PAYMENT_ALLOC_DAILY PMT_POS_T_PAYMENT_POSPAID_DAILY PMT_ADJ_T_PAYMENT_POSPAID_DAILY SCD1_DWR_CCB_CS_SUBR_PCN SCD1_DWR_CBS_AR_DIC_REASON_CODE SCD1_DWR_CBS_AR_DIC_CHANNEL SCD1_DWR_CBS_AR_TS_I18N_RESOURCE SCD2_DWR_ACCT_CLASS_HIST
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
