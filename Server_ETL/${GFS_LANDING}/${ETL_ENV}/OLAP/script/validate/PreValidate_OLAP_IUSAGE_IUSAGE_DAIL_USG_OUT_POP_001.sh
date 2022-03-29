#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IUSAGE_IUSAGE_DAIL_USG_OUT_POP_001.sh
# Parameter      : 
# Project        : AEP-T3 
# Area           : IUSAGE 
# Summary period : 
# Author         : Gun T. 
# Date Created   : 2020-12-14
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_IUSAGE_IUSAGE_DAIL_USG_OUT_POP_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# Check Source T1-ODS.
##########################################################################################
## for Table in DWR_CCB_CS_SUBR_PCN DWO_PRM_NON_PAYMENT DWL_PRIMARY_MSISDN_LKP
## do
##  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
##  if [ $? -ne 0 ]
##  then
##    CheckFlag="N"
##  fi
## done
##
## if [ ${CheckFlag} = "N" ]
## then
##   exit 1
## fi

##########################################################################################
# Check Source T2-SCD or T2-Wipro.
##########################################################################################
for Table in IUSAGE_USG_A_USAGE_DAILY VC2IM_DIM_CALL_TYPE VC2IM_MAPP_OPTR VC2IM_MAST_CELL_SITE 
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

##########################################################################################
# Check Previous date run completed.
##########################################################################################
for Table in IUSAGE_DAIL_USG_OUT_POP USAGE_DAIL_USG_OUT_POP 
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ "${CheckFlag}" == "N" ]
then
  exit 1
fi

