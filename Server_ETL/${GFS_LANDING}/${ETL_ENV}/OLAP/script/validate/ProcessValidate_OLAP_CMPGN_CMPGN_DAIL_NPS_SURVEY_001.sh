#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_CMPGN_CMPGN_DAIL_NPS_SURVEY_001.sh
# Parameter      : 
# Project        : 
# Area           : Campaign
# Summary period : 
# Author         : Maytavee J.
# Date Created   : 2021-02-04
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_CMPGN_CMPGN_DAIL_NPS_SURVEY_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
ProcTable="CMPGN_CMPGN_CONTACT
CMPGN_CMPGN_CONTACT_OFFER_REL
CMPGN_CMPGN_INFO
CMPGN_CMPGN_OFFER
SUB_SBSCRPN_LOGIC
SCD1_DWR_ISMS_STATUS_RESPONSE
SUB_DIM_SUBR_PROFL
SUB_DIM_SIM_SPCL_TYPE
VC2IM_MAST_CELL_SITE
SCD2_DWR_DEF_CLSTR_MAST_HIST
VC2IM_DIM_CALL_TYPE
CMPGN_DAIL_NPS_SURVEY_UPD"


for Table in ${ProcTable}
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
