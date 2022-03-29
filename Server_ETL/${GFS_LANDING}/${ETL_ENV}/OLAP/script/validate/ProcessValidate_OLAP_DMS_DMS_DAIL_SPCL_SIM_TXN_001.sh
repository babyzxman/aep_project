#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_DMS_DMS_DAIL_SPCL_SIM_TXN_001.sh
# Parameter      : 
# Project        : 
# Area           : DMS
# Summary period : 
# Author         : Bundit T.
# Date Created   : 2021-02-04
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_DMS_DMS_DAIL_SPCL_SIM_TXN_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in SCD2_DWR_MSISDN_SIM_SPECIAL_TYPE_HIST SCD1_DWR_CCB_RD_SIMD_VALD SCD1_DWR_CCB_RD_SIM_VALD SUB_SNP_SBSCRPN_PRP SCD2_DWR_SIM_COST_PRICE_MAST_HIST DWR_CCB_CS_SUBR_IMSI DWR_CCB_RD_CARD SCD2_DWR_MSISDN_SIM_SERIAL_HIST DMS_T_SIM_SELL_DAILY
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
