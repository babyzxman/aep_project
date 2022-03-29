#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_BILL_BILL_DAIL_WRITE_OFF_INV_001.sh
# Parameter      :
# Project        :
# Area           : Billing
# Summary period :
# Author         : Naruebej H.
# Date Created   : 2020-09-16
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
##-- CHECK PROCESS AS OF DATA_DATE
for CheckProcess in BILL_T_WRITEOFF BILL_A_WRITEOFF_INVOICE_LINE BILL_T_INVOICE SUB_SNP_SBSCRPN_POP SCD1_DWR_CBS_DC_ACCT_COURTCASE_INFO SCD1_DWR_CBS_AR_DIC_REASON_CODE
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
