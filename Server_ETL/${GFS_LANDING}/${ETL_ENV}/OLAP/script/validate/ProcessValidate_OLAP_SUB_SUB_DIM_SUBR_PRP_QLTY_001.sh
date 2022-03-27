#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_DIM_SUBR_PRP_QLTY_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Nattawut K.
# Date Created   : 2021-03-02
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_DIM_SUBR_PRP_QLTY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_MNTH=$(date -d "${DATA_DATE} - 1 MONTH" +'%Y%m%d')
YYYY=$(awk 'BEGIN {$1=substr('"${PREV_MNTH}"', 1, 4);	print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${PREV_MNTH}"', 5, 2);	print $1 }')
DAYS_OF_MNTH=$(cal "${MM}" "${YYYY}" |awk 'NF {DAYS = $NF}; END  {print DAYS}')
PREV_END_DATE="${YYYY}${MM}${DAYS_OF_MNTH}"


## Check Source Ready
CheckFlag="Y"

for Table in SCD1_DWR_CCB_CS_SUBR_PCN SCD2_DWR_MSISDN_SIM_SPECIAL_TYPE_HIST DMS_MAST_DMS_PRTNR_INFO DMS_MAST_DMS_PRTNR_HRCY REFILL_FCT_DAIL_RFLL  SUB_DAIL_NET_ADD_SUBR USAGE_SNP_DAIL_SUBR_LOCN #DIM_RFLL_TYPE
do 
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

#for Table in SUB_MNTH_SNP_SBSCRPN_POP SUB_MNTH_SNP_SBSCRPN_PRP
#do 
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_END_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
