#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_BILL_BILL_MNTH_CORP_AIRTM_001.sh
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

##-- CHECK PROCESS AS OF BUSINESS_DATE
for CheckProcess in SUB_MAPP_PACK SCD2_DWR_MSISDN_SIM_SPECIAL_TYPE_HIST BILL_T_INVOICE BILL_A_BILL_USAGE_SUMMARY BILL_A_BILL_CHARGE SCD1_DWR_CCB_CS_CUST IUSAGE_USG_A_USAGE_DAILY SUSAGE_USG_T_SUB_ACCT_USAGE_DAILY VC2IM_DEF_BILL_DAY VC2IM_BILL_D_BILL_DAY_INSTC BILL_BILL_LAST_MAIN_PACK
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
