#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_BILL_BILL_OB_MNTH_INV_HIST_001.sh
# Parameter      :
# Project        :
# Area           : Billing
# Summary period :
# Author         : Naruebej H.
# Date Created   : 2020-11-06
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_BILL_BILL_OB_MNTH_INV_HIST_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"

##-- CHECK PROCESS AS OF BUSINESS DATE
for Table in SCD1_DWR_CCB_CS_SUBR_PCN SCD2_DWR_ACCT_CLASS_HIST SCD2_DWR_CCB_STATUS_HIST BILL_INV_INFO BILL_T_INVOICE BILL_A_BILL_USAGE_SUMMARY SUB_DIM_SBSCRPN_POP SUB_SBSCRPN_LOGIC DWL_PRIMARY_MSISDN_LKP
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
