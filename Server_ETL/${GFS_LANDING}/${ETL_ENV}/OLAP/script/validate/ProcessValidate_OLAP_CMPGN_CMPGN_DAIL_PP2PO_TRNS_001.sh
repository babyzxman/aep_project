#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_CMPGN_CMPGN_DAIL_PP2PO_TRNS_001.sh
# Parameter      : 
# Project        : 
# Area           : Campaign
# Summary period : 
# Author         : Sunisa N.
# Date Created   : 2020-12-01
# Date Modified  : 2021-06-23 : Add dependency process SUB_SNP_SBSCRPN_POP_UPD
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_CMPGN_CMPGN_DAIL_PP2PO_TRNS_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

ProcTable="SUB_SNP_SBSCRPN_POP
SUB_SNP_SBSCRPN_POP_UPD
SUB_SBSCRPN_LOGIC
SUB_DIM_PKG_MAIN
SUB_DIM_OFFER
CMPGN_CMP_CMPGN_RESP
CMPGN_CMP_CMPGN_CONTACT
CMPGN_CMP_CMPGN_OFFER
CMPGN_DAIL_CMPGN_TRNS"

for Table in  ${ProcTable}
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
