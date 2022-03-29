#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_OPR_OPR_D_CARD_RESV_SUMM_001.sh
# Parameter      :
# Project        :
# Area           : Subscription
# Summary period :
# Author         : Ploykwan N.
# Date Created   : 2020-09-25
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
for Table in DWR_CCB_RD_CARD DWB_IMSI_PRFX MAST_SPCL_TYPE DIM_CCB_RD_DLRV_PCN DIM_CCB_RD_IMSI_GRUP DWR_CCB_RD_TELP DIM_CCB_RD_DEAL DIM_CCB_CS_PSCD DWR_CCB_RD_TELP_DMMY DEF_PVNC_AREA CARD_RESV_SUMM
do
ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
if [ $? -ne 0 ]
then
    CheckFlag="N"
fi
done

##-- CHECK PROCESS AS OF PREVIOUS BUSINESS DATE
#ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${PROCESS_NAME} ${PREV_DATA_DATE}
#if [ $? -ne 0 ]
#then
#CheckFlag="N"
#fi

if [ ${CheckFlag} = "N" ]
then
exit 1
fi
