#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_BILL_BILL_BILL_LAST_MAIN_PACK_001.sh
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

PREV_CURR_DATE=$(date -d "- 1 day" +'%Y%m%d')

CheckFlag="Y"
##-- CHECK PROCESS AS OF CURRENT_DATE -1
for CheckProcess in BILL_T_INVOICE BILL_A_BILL_USAGE_SUMMARY SCD1_DWR_CCB_CS_PKPL_PCN SCD1_DWR_CCB_CS_SPKD_PCN DWL_PRIMARY_MSISDN_LKP
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE} #${PREV_CURR_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
