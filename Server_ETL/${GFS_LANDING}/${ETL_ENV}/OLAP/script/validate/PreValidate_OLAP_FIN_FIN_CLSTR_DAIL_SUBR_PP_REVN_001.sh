#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_CLSTR_DAIL_SUBR_PP_REVN_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2020-12-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_CLSTR_DAIL_SUBR_PP_REVN_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
SrcTable="
DIM_DEF_MAST_PREPAID0BAHT_PKG
DIM_DEF_MAST_LONGVALIDITY_SIM
DIM_DEF_CLSTR_PP_OTHER_SIM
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
SCD1_DWR_CCB_CS_SBSP_PCN
FIN_DAIL_OB_PP_PPUS
SUB_SBSCRPN_LOGIC
USAGE_SNP_DAIL_SUBR_LOCN
SCD2_DWR_SIM_COST_PRICE_MAST_HIST
SUB_CLSTR_DAIL_NET_ADD
SUB_DAIL_PP_REVN_SBSCRPN
FIN_DAIL_SUBR_FEE_ALLC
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
