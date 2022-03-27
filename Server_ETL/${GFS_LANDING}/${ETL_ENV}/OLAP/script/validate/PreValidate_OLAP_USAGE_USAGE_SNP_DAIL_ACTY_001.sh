#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_USAGE_USAGE_SNP_DAIL_ACTY_001.sh
# Parameter      : 
# Project        : 
# Area           : USAGE
# Summary period : 
# Author         : Aman.M
# Date Created   : 2020-12-17
# Date Modified  : 2021-06-28 : Add process SCD1_DWR_CCB_CS_SPKD_DIY
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_USAGE_USAGE_SNP_DAIL_ACTY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# Check Source T1-ODS.
##########################################################################################
for Table in FCT_DAIL_RFLL DIM_RFLL_TYPE NTWK DIM_CALL_TYPE FINANCE_A_CHARGE_DAILY SBSCRPN_LOGIC DIM_PROD DWR_CCB_CS_SPKD_PCN DWR_CCB_CS_SPKD_DIY
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##########################################################################################
# Check Source T2-SCD or T2-Wipro.
##########################################################################################
for Table in IUSAGE_USG_A_USAGE_DAILY IUSAGE_FCT_USG_DAIL
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##########################################################################################
# Check Previous date run completed.
##########################################################################################
for Table in USAGE_SNP_DAIL_ACTY
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
if [ $? -ne 0 ]
then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
