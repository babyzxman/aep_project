#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_CMPGN_CMPGN_CMPGN_OFFER_HIST_ATTRIB__001.sh
# Parameter      : 
# Project        : 
# Area           : Campaign
# Summary period : 
# Author         : Sunisa N.
# Date Created   : 2020-12-09
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_CMPGN_CMPGN_CMPGN_OFFER_HIST_ATTRIB__001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"
##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE
OdsTable="DIM_CMT_CAMPAIGNTREATMENT
DWO_CMT_CONTACTHIST_SUBR
DIM_CMT_CONTACTSTATUS
DIM_CMT_CAMPAIGNTARGETCELLS
DIM_CMT_CAMPAIGNOFFERLISTMEMBER
DWO_CMT_DTLCONTACTHIST_SUBR
DWO_CMT_OFFERHISTATTRIB
DIM_CMT_CAMPAIGNTREATMENT
DIM_CMT_ATTRIBUTEDEF"

for Table in ${OdsTable}
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##-- CHECK PROCESS AS OF PREVIOUS BUSINESS DATE
##ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${PROCESS_NAME} ${PREV_DATA_DATE}
##if [ $? -ne 0 ]
##then
##  CheckFlag="N"
##fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

