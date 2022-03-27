#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_FMAI_FCT_DAIL_REVN_DETL_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2021-01-07
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_FMAI_FCT_DAIL_REVN_DETL_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

SrcTable="
DIM_DEF_CBS_OFFER_RANGE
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
SCD1_DWR_CCB_CS_CUST_PMTN
SCD1_DWR_CCB_CS_SPKD_PCN
SCD1_DWR_CCB_CS_PKPL_PCN
FIN_POS_A_CHARGE_DAILY
FIN_PRE_A_CHARGE_DAILY
FIN_CPA_A_RETURN_DAILY
SUB_SBSCRPN_LOGIC
SUB_DIM_OFFER
SUB_MAPP_PACK
FIN_DAIL_DVC_ADV_PMT
SUB_SNP_DAIL_SUBR_PROFL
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
