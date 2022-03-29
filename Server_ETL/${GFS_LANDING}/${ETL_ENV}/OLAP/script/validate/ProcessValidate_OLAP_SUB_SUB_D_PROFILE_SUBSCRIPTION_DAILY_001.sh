#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_D_PROFILE_SUBSCRIPTION_DAILY_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Nattawut K.
# Date Created   : 2020-09-29
# Date Modified  : 2021-06-24 : Add process SCD1_DWR_CCB_CS_SPKD_DIY
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_D_PROFILE_SUBSCRIPTION_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for CheckProcess in DWR_CBS_ACCOUNT DWR_CCB_CS_SUBR_IMSI DWR_CCB_RD_CARD SCD1_DWR_CCB_CS_CLUB_MMBR SCD1_DWR_CCB_CS_CORP_MAST SCD1_DWR_CCB_CS_CSBI SCD1_DWR_CCB_CS_CUST SCD1_DWR_CCB_CS_CUST_PMTN SCD1_DWR_CCB_CS_PKPL_PCN SCD1_DWR_CCB_CS_PMPT_REGN SCD1_DWR_CCB_CS_SBSP_PCN SCD1_DWR_CCB_CS_SPKD_PASS SCD1_DWR_CCB_CS_SPKD_PCN SCD1_DWR_CCB_CS_SPKD_DIY SCD1_DWR_CCB_CS_SUBR_BLOC SCD1_DWR_CCB_RD_HRDW_PCN SCD1_DWR_CCB_SC_USER SCD1_DWR_CCB_CS_SUBR_PCN SUB_SBSCRPN_LOGIC SUB_A_MAIN_PACK_DAILY SCD2_DWR_MSISDN_SIM_SPECIAL_TYPE_HIST SCD1_DWR_CCB_CS_PTRW_BRTH SCD1_DWR_CCB_CS_PMPT_RWRD SCD2_DWR_CCB_STATUS_HIST SCD2_DWR_PREPAID_STATUS_HIST SCD2_DWR_PREPAID_EXPIRE_HIST SCD2_DWR_SBSCRPN_DEVICE_HIST SCD2_DWR_SIM_ACTVN_HIST SCD1_DWR_CBS_BLL_OCS_ACCOUNT_EXT SCD1_DWR_CBS_OFFER_CREDIT SCD2_DWR_DTAC_REWARD_SEGMENT_HIST FIN_BAL_A_BALANCE_DAILY FIN_DEBT_SOS_A_BALANCE_DAILY #SUB_DIM_DVC  #SUB_D_PREV_DTAC_SWON 'One time load'   # --wait check CVM_MASTER_DEVICE

do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

## Check Source Ready CBS
for CheckProcess in BILL_T_INVOICE SUB_SUBR_FACE_RECOG_STTS SUB_SUBR_FACE_RECOG_STTS_UPD #DMS_FCT_DAIL_DVC_SELL

do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${PREV_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
