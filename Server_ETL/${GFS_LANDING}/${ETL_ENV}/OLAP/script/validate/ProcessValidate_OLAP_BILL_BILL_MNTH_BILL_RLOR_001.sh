#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_BILL_BILL_MNTH_BILL_RLOR_001.sh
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
##-- CHECK PROCESS AS OF BUSINESS DATE (CYCLE)
for CheckProcess in BILL_BILL_LAST_MAIN_PACK
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##-- CHECK PROCESS AS OF CURRENT_DATE-1
for CheckProcess in USAGE_USG_T_DEFND_VAL_BAL_SUM BILL_T_INVOICE BILL_A_BILL_USAGE_SUMMARY BILL_D_BILL_DAY_INSTC SUB_SBSCRPN_LOGIC SUB_MAPP_PACK SCD1_DWR_CCB_CS_SUBR_PCN SCD1_DWR_CBS_TS_PRODUCTSPEC SCD2_DWR_DEF_CBS_PRODUCT_RANGE_HIST SCD2_DWR_CCB_STATUS_HIST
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
