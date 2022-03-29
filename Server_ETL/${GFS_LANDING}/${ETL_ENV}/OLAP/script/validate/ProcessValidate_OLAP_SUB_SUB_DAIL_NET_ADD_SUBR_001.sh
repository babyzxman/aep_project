#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_DAIL_NET_ADD_SUBR_001.sh
# Parameter      : 
# Project        : 
# Area           : Profile
# Summary period : 
# Author         : Sunisa N.
# Date Created   : 2021_01-14
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_DAIL_NET_ADD_SUBR_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
ProcTable="SCD1_DWR_CCB_CS_SUBR_PCN
SCD1_DWR_CCB_CS_CUST
SCD1_DWR_CCB_CS_SPKD_PCN
SCD2_DWR_CCB_SC_USER_HIST
SCD2_DWR_CCB_STATUS_HIST
SCD2_DWR_ACCT_GROUP_CD_HIST
SCD1_DWR_DMS_PARTNER_PROFILE
SCD1_DWR_DMS_PARTNER_SALES_MAPPING
SCD1_DWR_DMS_PARTNER_PROFILE
DWR_MNP_TBL_ORDER_MSISDN
DWR_MNP_TBL_PORTIN_ORDER
DWR_MNP_TBL_MSISDN_SIM
#DMS_DIM_SPCL_SIM
DMS_MAST_DMS_PRTNR_INFO
DMS_MAST_DMS_PRTNR_ADDR
DMS_MAST_DMS_PRTNR_HRCY
DMS_DAIL_SIM_SELL_OUT_SUBR
DMS_CLSTR_DMS_PRTNR_MAPP_CHANNEL
SUB_MAST_CORP_GRP
SUB_SBSCRPN_LOGIC"

echo "${ProcTable}"|grep -v ^#|\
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
