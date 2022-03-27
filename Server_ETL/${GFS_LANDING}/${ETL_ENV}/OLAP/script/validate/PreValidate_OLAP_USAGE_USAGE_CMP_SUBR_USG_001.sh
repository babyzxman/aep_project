#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_USAGE_USAGE_CMP_SUBR_USG_001.sh
# Parameter      : 
# Project        : DTAC - AEP
# Area           : Usage
# Summary period : Daily
# Author         : Chutima K.
# Date Created   : 2020-12-24
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
 
if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_USAGE_USAGE_CMP_SUBR_USG_001.sh <PROCESS_NAME> <DATA_DATE>"
fi
 
PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
 
## Check Source Ready
CheckFlag="Y"
 
##########################################################################################
# CHECK SOURCE T1-ODS.
##########################################################################################
for Table in DIM_OFFER DIM_PROD DIM_RFLL_TYPE
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ "${CheckFlag}" == "N" ]
then
  exit 1
fi

##########################################################################################
# CHECK SOURCE T2-SCD OR T2-WIPRO.
##########################################################################################
for Table in IUSAGE_FCT_USG_DAIL VC2IM_DIM_CALL_TYPE IUSAGE_FCT_IR_USG VC2IM_SBSCRPN_LOGIC USAGE_SNP_DAIL_ACTY SUB_CMP_SUBR_PROF REFILL_FCT_DAIL_RFLL FIN_POS_A_CHARGE_DAILY FIN_PRE_A_CHARGE_DAILY
#USAGE_FCT_USG_DAIL USAGE_DIM_CALL_TYPE USAGE_DIM_OFFER USAGE_FCT_IR_USG USAGE_SBSCRPN_LOGIC USAGE_DIM_PROD USAGE_SNP_DAIL_ACTY USAGE_FCT_DAIL_RFLL USAGE_DIM_RFLL_TYPE USAGE_CMP_SUBR_PROF USAGE_SNP_DAIL_SLNT USAGE_FINANCE_A_CHARGE_DAILY
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ "${CheckFlag}" == "N" ]
then
  exit 1
fi

##########################################################################################
# CHECK PREVIOUS DATE RUN COMPLETED.
##########################################################################################
for Table in USAGE_CMP_SUBR_USG
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
if [ $? -ne 0 ]
then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
