#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_OPR_OPR_CARD_RESV_SUMM_001.sh
# Parameter      :
# Project        :
# Area           : Subscription
# Summary period :
# Author         : Ploykwan N.
# Date Created   : 2020-10-03
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

EXEC_NAME="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"

if [ $# -ne 2 ]
then
echo "usage: ksh ${EXEC_NAME} <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

CheckFlag="Y"
##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE
for Table in RD_IMSI_GRUP RD_DEAL RD_IMSI_PRFX DIM_CCB_RD_DLRV_PCN DIM_CCB_RD_SPCL_TYPE DIM_CCB_CS_PSCD
do
ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
if [ $? -ne 0 ]
then
    CheckFlag="N"
fi
done

##-- CHECK PROCESS AS OF BUSINESS DATE
for Table in DWR_CCB_RD_CARD SCD1_DWR_CCB_RD_TELP SCD1_DWR_CCB_RD_TELP_DMMY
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
