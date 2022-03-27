#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_BILL_BILL_A_UNBILL_USAGE_SUMMARY_001.sh
# Parameter      : 
# Project        : 
# Area           : Billing
# Summary period : 
# Author         : Paradee L.
# Date Created   : 2020-09-16
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_BILL_BILL_A_UNBILL_USAGE_SUMMARY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

CheckFlag="Y"
##-- CHECK PROCESS AS OF BUSINESS DATE
for CheckProcess in SCD1_DWR_CCB_CS_DUAL_MAST SCD1_DWR_CCB_CS_PKPL_PCN SCD2_DWR_CBS_BILLCYCLEID_HIST DWL_PRIMARY_MSISDN_LKP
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
