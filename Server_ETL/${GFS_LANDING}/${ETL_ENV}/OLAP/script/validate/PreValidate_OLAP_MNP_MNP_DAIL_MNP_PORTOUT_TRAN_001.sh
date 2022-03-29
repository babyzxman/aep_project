#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_MNP_MNP_DAIL_MNP_PORTOUT_TRAN_001.sh
# Parameter      : 
# Project        : 
# Area           : MNP
# Summary period : 
# Author         : Watcharin KO.
# Date Created   : 2021-01-15
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_MNP_MNP_DAIL_MNP_PORTOUT_TRAN_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source ODS Ready
CheckFlag="Y"
##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE
OdsTable="DWR_MNP_TBL_PORTOUT_ORDER
DWR_MNP_TBL_ORDER_MSISDN
dwo_mnp_ossgw_op_info
"
#dim_ccb_cs_subr_sngl
#dim_ccb_cs_subr_iec
#dim_ccb_cs_subr_amps

OdsTable=`echo "${OdsTable}"|grep -v "^#"`

for Table in ${OdsTable}
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##-- CHECK PROCESS AS OF PREVIOUS BUSINESS DATE

ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${PROCESS_NAME} ${PREV_DATA_DATE}

  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

