
#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_DASH_DASH_CVM_PERF_PX_USER_MTD_001.sh
# Parameter      : DATE_DATE
# Project        : Dashboard
# Area           : Dashboard
# Summary period : Daily
# Author         : Krailas S.
# Date Created   : 2021-09-16
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_DASH_DASH_CVM_PERF_PX_USER_MTD_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2
PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')
CheckFlag="Y"

ProcTable="
DASH_GA_IC_CALLER_DAILY
"
#echo "${ProcTable}"|grep .|grep -v ^#|\
#while read Table
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done


##-- CHECK Process TABLE FILE_DATE=BUSINESS_DATE
ProcTable="
DIM_SUBR_PROFL
DIM_SIM_SPCL_TYPE
SNP_DAIL_SUBR_PROFL
DIM_OFFER
MAST_DMS_PRTNR_INFO
SNP_DAIL_SUBR_LOCN
CLSTR_DAIL_NET_ADD
CLSTR_DAIL_PP_HOL
CLSTR_DAIL_PP_CSHCARD
CLSTR_DAIL_PP_OTH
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


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

