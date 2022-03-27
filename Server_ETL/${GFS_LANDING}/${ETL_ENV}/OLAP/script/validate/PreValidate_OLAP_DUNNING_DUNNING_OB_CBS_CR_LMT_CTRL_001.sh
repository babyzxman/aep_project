#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_DUNNING_DUNNING_OB_CBS_CR_LMT_CTRL_001.sh
# Parameter      :
# Project        :
# Area           : Dunning
# Summary period :
# Author         : Khachornpop Wongphakam
# Date Created   : 2021-02-08
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_DUNNING_DUNNING_OB_CBS_CR_LMT_CTRL_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"

TableList="
DWO_CCB_CS_BLCS
DWO_CCB_CS_SBSP_PCN
DWO_CCB_CS_SUBR_PCN
"
for Table in ${TableList}
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

##########################################################################################
# CHECK SOURCE T2-SCD OR T2-WIPRO OR SEMANTIC.
# ksh /gfs_landing1/dtac/OLAP/engine/Ebiz_OLAP_CheckJobs_Status.ksh DUNNING_OB_CBS_CR_LMT_CTRL 20210217 BILL_A_BILL_CHARGE 20210217
##########################################################################################
validate_process_list="
PMT_DAIL_PMT_ALLC
SUB_DIM_PKG_SPLMNTRY
SUB_SNP_ACCOUNT_POP
SUB_SNP_SBSCRPN_POP_UPD
SCD2_DWR_ACCT_DUNNING_GROUP_HIST
SCD1_DWR_CCB_CS_CUST
BILL_A_BILL_CHARGE
BILL_T_INVOICE
PMT_POS_T_PAYMENT_POSPAID_DAILY
"
for process_name in ${validate_process_list}
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${process_name} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done
if [ "${CheckFlag}" == "N" ]
then
  exit 1
fi
