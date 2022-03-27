#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_BILL_BILL_MNTH_CURR_AGING_DETL_001.sh
# Parameter      :
# Project        :
# Area           : Billing
# Summary period :
# Author         : Naruebej H.
# Date Created   : 2020-11-04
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
for CheckProcess in BILL_T_INVOICE BILL_D_BILL_DAY_INSTC SCD2_DWR_INVOICE_BALANCE_HIST SCD2_DWR_ACCT_STATUS_HIST SCD2_DWR_ACCT_CLASS_HIST SCD2_DWR_ACCT_DUNNING_GROUP_HIST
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

