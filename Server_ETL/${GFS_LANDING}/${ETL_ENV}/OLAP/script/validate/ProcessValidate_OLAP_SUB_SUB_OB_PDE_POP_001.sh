#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_OB_PDE_POP_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Krailas S.
# Date Created   : 2021-02-22
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_OB_PDE_POP_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in SCD1_DWR_CCB_CS_SUBR_PCN SCD1_DWR_CCB_CS_CUST SCD1_DWR_CCB_CS_CORP_MAST SCD1_DWR_CCB_CS_CUST_PMTN SCD1_DWR_CCB_CS_SPKD_PCN SCD1_DWR_CCB_CS_PKGP_PCN SCD1_DWR_CCB_SC_USER SCD1_DWR_CCB_PY_LOCN SCD1_DWR_CCB_PY_LOCN_TYPE SCD1_DWR_CCB_RD_CARD SCD2_DWR_CUSTOMER_PARTY_ADDR_HIST SCD2_DWR_ACCT_BILLING_ADDR_HIST SUB_D_PROFILE_DEALER DWR_CCB_CS_PKPL_PCN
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
