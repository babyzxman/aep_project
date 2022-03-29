#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_FIN_FIN_DAIL_OB_PRP_REV_SUM_001.sh 
# Parameter      : Business Date [YYYYMMDD]
# Project        : 
# Area           : FIN
# Summary period : Daily
# Author         : Sasipin S.
# Date Created   : 2021-04-08
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_FIN_FIN_DAIL_OB_PRP_REV_SUM_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

CheckFlag="Y"

##-- CHECK PROCESS AS OF BUSINESS DATE
CheckFlag="Y"
ProcTable="
DWR_DIM_USG_SVC_TYPE
FIN_CPA_A_ADJUSTMENT_DAILY
FIN_EXPK_A_ADJUSTMENT_DAILY
FIN_EXPR_A_ADJUSTMENT_DAILY
FIN_POS_A_ADJUSTMENT_DAILY
FIN_PRE_A_ADJUSTMENT_DAILY
FIN_RFND_A_ADJUSTMENT_DAILY
FIN_SOS_A_ADJUSTMENT_DAILY
REFILL_DAIL_PRP_REV
REFILL_DAIL_RFLL_SRC_SUM
REFILL_DAIL_RFLL_TRAN_AMNT
SCD1_DWR_CCB_CS_PKPL_PCN
SUB_DIM_OFFER
SUB_MAPP_PACK
USAGE_DAIL_CDR_SRC_SUM
USAGE_DAIL_USAG_PRP_REV_INFO
USAGE_USG_D_DEFND_VAL

"

echo "${ProcTable}"|grep .|grep -v ^#|\
while read Table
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
