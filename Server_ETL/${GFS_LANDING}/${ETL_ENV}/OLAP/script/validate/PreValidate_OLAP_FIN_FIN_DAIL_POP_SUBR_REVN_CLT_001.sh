#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_DAIL_POP_SUBR_REVN_CLT_001.sh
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
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_DAIL_POP_SUBR_REVN_CLT_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')
## Check Source Ready
CheckFlag="Y"
SrcTable="
DIM_DEF_CBS_OFFER_RANGE
DIM_DEF_MASTER_SALES_HIERARCHY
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
SCD1_DWR_CCB_CS_SPKD_PCN
SCD2_DWR_ACCT_GROUP_CD_HIST
SCD1_DWR_CCB_CS_CORP_MAST
FIN_DAIL_POP_SUBR_REVN
SCD1_DWR_CCB_CS_SUBR_PCN
USAGE_SNP_DAIL_SUBR_LOCN
SCD2_DWR_ACCT_CLASS_HIST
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
