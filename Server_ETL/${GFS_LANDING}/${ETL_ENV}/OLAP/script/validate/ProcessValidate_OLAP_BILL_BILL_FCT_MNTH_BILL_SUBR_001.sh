#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_BILL_BILL_FCT_MNTH_BILL_SUBR_001.sh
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
  echo "usage: ksh PreValidate_OLAP_BILL_BILL_FCT_MNTH_BILL_SUBR_001.sh <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"

##-- CHECK PROCESS AS OF BUSINESS DATE
for Table in BILL_A_BILL_CHARGE BILL_A_BILL_USAGE_SUMMARY BILL_BILL_LAST_MAIN_PACK BILL_T_INVOICE BILL_INV_ADV_PMT SUB_MAPP_PACK SUB_MAPP_PACK_PROD SUB_SBSCRPN_LOGIC USAGE_FCT_USG_MNTH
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
