#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_MINING_MINING_ADS_CUST_MNTH_001.sh
# Parameter      : 
# Project        : 
# Area           : SUB
# Summary period : 
# Author         : Sasipin S. 
# Date Created   : 2021-01-21
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_MINING_MINING_ADS_CUST_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in DIM_CCB_CS_SPRS_PCN DIM_CCB_CS_RQCD DIM_CCB_SC_USER_CHNL DIM_CCB_RD_AREA DIM_CCB_CS_SNRS_PCN DIM_CCB_CS_SNRT
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

for Table in SCD1_DWR_CBS_AR_DIC_CHANNEL MINING_BS_CUST_MNTH DMS_DAIL_SIM_SELL_OUT_SUBR DMS_MAST_DMS_PRTNR_ADDR SUB_SBSCRPN_LOGIC DMS_MAST_DMS_PRTNR_INFO SCD2_DWR_ACCT_IDFCN_HIST SUB_SNP_ACCOUNT_POP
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
