#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_DIM_SUBR_GA_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : KRAILAS S.
# Date Created   : 2021-02-26
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_DIM_SUBR_GA_001.sh <PROCESS_NAME> <DATA_DATE>"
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

for Table in DMS_CLSTR_DMS_PRTNR_MAPP_CHANNEL SUB_DAIL_NET_ADD_SUBR SUB_DIM_SBSCRPN_PRP SUB_DIM_SIM_SPCL_TYPE SUB_DIM_SUBR_PROFL  DMS_MAST_DMS_PRTNR_ADDR  DMS_MAST_DMS_PRTNR_HRCY  DMS_MAST_DMS_PRTNR_INFO  DMS_MAST_DMS_SALE_INFO SUB_SNP_CUSTOMER  SUB_SNP_DAIL_SUBR_PROFL SCD1_DWR_CCB_CS_PMPT_REGN SCD1_DWR_CCB_CS_PTRG_TRNS SCD1_DWR_CCB_SC_USER SCD2_DWR_DEF_CLSTR_MAST_HIST SCD1_DWR_DEF_MAP_PARTNER_LOCN SCD2_DWR_SBSCRPN_DEVICE_HIST DMS_MAST_DRS_SALES_HRCY
do 
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##for Table in SUB_DIM_SUBR_GA
##do 
##  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_END_DATE}
##  if [ $? -ne 0 ]
##  then
##    CheckFlag="N"
##  fi
##done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
