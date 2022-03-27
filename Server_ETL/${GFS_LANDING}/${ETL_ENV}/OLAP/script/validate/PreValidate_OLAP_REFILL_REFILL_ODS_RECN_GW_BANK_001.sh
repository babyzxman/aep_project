#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_REFILL_REFILL_ODS_RECN_GW_BANK_001.sh
# Parameter      : 
# Project        : 
# Area           : Refill
# Summary period : 
# Author         : Wilai P.
# Date Created   : 2021-01-19
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_REFILL_REFILL_ODS_RECN_GW_BANK_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# Check Source T1-ODS.
##########################################################################################
#DWO_BANKGW_REFILL_HCD 
for Table in DIM_BANKGW_PRTN_DETL DIM_BANKGW_PRTN_CUT_OFF DIM_BANKGW_CONFIG_PAYMENT_CHANNEL DIM_BANKGW_PMNT_CHNL DIM_BANKGW_TPUP_PKG DWO_BANKGW_REFILL_BGC DWO_BANKGW_REFILL_TESCO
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
for Table in SCD1_DWR_CBS_AR_DIC_BANK_INFO SCD1_DWR_CBS_AR_TS_I18N_RESOURCE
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
