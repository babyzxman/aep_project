#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_USAGE_USAGE_NIL_USG_DETL_001.sh
# Parameter      : 
# Project        : 
# Area           : MINING
# Summary period : 
# Author         : Bundit T.
# Date Created   : 2021-02-25
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_USAGE_USAGE_NIL_USG_DETL_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in SCD1_DWR_CCB_CS_SUBR_PCN SUB_DIM_SWTCH_OFF_RSN SUB_SBSCRPN_LOGIC SCD1_DWR_CCB_CS_CUST SUB_SNP_SBSCRPN_POP PMT_DAIL_PMT BILL_INV_INFO USAGE_DAIL_SLNT_INCM_POP USAGE_DAIL_SLNT_OUT_POP BILL_T_INVOICE SCD1_DWR_CBS_AR_LOG_TRX_DETAIL 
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