#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_USAGE_USAGE_OB_USSD_SELL_D_001.sh
# Parameter      : 
# Project        : 
# Area           : Usage
# Summary period : 
# Author         : Paradee L.
# Date Created   : 2021-03-19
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

NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"

##-- CHECK PROCESS AS OF BUSINESS DATE
for CheckProcess in SCD1_DWR_CCB_CS_SUBR_PCN SCD1_DWR_CCB_CS_PKPL_PCN SCD1_DWR_CCB_CS_SPKD_PCN SCD1_DWR_CCB_CS_SPKD_PASS SCD1_DWR_DPDP_SERVICE_PROFILE_REPORT SCD1_DWR_DPDP_BUNDLE_PROFILE_REPORT SCD1_DWR_DPDP_PRODUCT_PROFILE_REPORT SCD1_DWR_DPDP_SUBSCRIPTION_PROFILE_REPORT SUB_MAPP_PACK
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
