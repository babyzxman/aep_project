#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PMT_PMT_OB_DAIL_CUST_STSFCTN_001.sh.sh
# Parameter      : 
# Project        : 
# Area           : Payment
# Summary period : 
# Author         : Aman.M
# Date Created   : 2020-09-16
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_PMT_PMT_OB_DAIL_CUST_STSFCTN_001.sh.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

SrcTable="
DIM_CCB_CS_COMU_CHNL
DIM_CCB_CS_SNRS_PCN
DIM_CCB_CS_SNRT
DWO_CCB_AH_HIST
"
echo "${SrcTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done


ProcTable="
DMS_MAST_DMS_PRTNR_INFO
DMS_MAST_DMS_PRTNR_HRCY
DMS_CLSTR_DMS_PRTNR_MAPP_CHANNEL
SCD1_DWR_CCB_SC_USER
SUB_SBSCRPN_LOGIC
SCD1_DWR_DTAC_REWARD_PAYMENT
SUB_DIM_SIM_SPCL_TYPE
SCD1_DWR_CCB_RD_TELP
SCD1_DWR_CCB_CS_SUBR_BLOC
PKG_DIM_PROD_HRCY
SCD1_DWR_CCB_CS_SPKD_PCN
SCD2_DWR_ACCT_CLASS_HIST
SCD1_DWR_CCB_CS_SUBR_PCN
SCD2_DWR_CCB_STATUS_HIST
PMT_POS_T_PAYMENT_POSPAID_DAILY
PMT_EVC_T_PAYMENT_PREPAID_DAILY
PMT_EXT_T_PAYMENT_PREPAID_DAILY
DWL_PRIMARY_MSISDN_LKP
SUB_DAIL_NET_ADD_SUBR
SCD1_DWR_CCB_CS_PKPL_PCN
SCD1_DWR_CCB_CS_CUST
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
