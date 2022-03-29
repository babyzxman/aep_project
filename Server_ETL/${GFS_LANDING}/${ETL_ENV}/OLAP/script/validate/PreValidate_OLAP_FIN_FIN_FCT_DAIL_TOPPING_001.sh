#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_FCT_DAIL_TOPPING_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2021-01-21
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_FCT_DAIL_TOPPING_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

SrcTable="
DIM_DEF_CBS_OFFER_RANGE
DIM_CCB_SC_USER_CHNL
DWO_MDD_OFFER_LOG
DWO_USSD_ALL_TRANS
DIM_CCB_CS_PACK_TYPE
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
SCD1_DWR_CCB_CS_PKPL_PCN
SCD1_DWR_CCB_CS_SPKD_PASS
SCD1_DWR_CCB_CS_SPKD_PCN
SCD1_DWR_CCB_SC_USER
SCD2_DWR_MDD_APP_MASTER_HIST
SCD1_DWR_MDD_APP_MASTER
SCD2_DWR_ACCT_CLASS_HIST
CMPGN_CMP_CMPGN_OFFER
CMPGN_CMP_CMPGN_RESP
FIN_CPA_A_RETURN_DAILY
FIN_POS_A_CHARGE_DAILY
FIN_PRE_A_CHARGE_DAILY
SUB_DIM_SIM_SPCL_TYPE
SUB_DIM_SUBR_PROFL
SUB_SBSCRPN_LOGIC
DMS_MAST_DMS_PRTNR_INFO
DMS_MAST_DMS_PRTNR_HRCY
ERFL_MAST_RTR_PROF
DWL_PRIMARY_MSISDN_LKP
PKG_DIM_PROD_HRCY
USAGE_SNP_DAIL_SUBR_LOCN
DMS_CLSTR_DMS_PRTNR_MAPP_CHANNEL
ERFL_MAST_RTR_USER_PROF
SCD1_DWR_DEF_MAPP_HOL_CHNL
SUB_DIM_PKG_SPLMNTRY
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


# ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
# if [ $? -ne 0 ]
# then
#   CheckFlag="N"
# fi


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
