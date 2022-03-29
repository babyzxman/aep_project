#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_OPR_OPR_D_CARD_ALTX_001.sh
# Parameter      :
# Project        :
# Area           : Subscription
# Summary period :
# Author         : Chusakulchat R.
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
# wait discuss business user
#for Table in IM_CCB_RD_CARD_ALTX DIM_CCB_SC_USER ODS_CCB_PY_LOCN IM_CCB_RD_TAC_BRNC CARD DIM_CCB_RD_DEAL_DETL DIM_CCB_RD_DEAL DIM_CCB_RD_DEAL_TYPE DEF_MAST_DATE 
# missing DIM_CCB_SC_USER
# missing DIM_CCB_RD_DEAL_DETL
# missing DIM_CCB_RD_DEAL
# missing DIM_CCB_RD_DEAL_TYPE
for Table in DIM_CCB_RD_CARD_ALTX DWR_CCB_SC_USER ODS_CCB_PY_LOCN CARD DIM_CCB_RD_DEAL_DETL DIM_CCB_RD_DEAL DIM_CCB_RD_DEAL_TYPE DEF_MAST_DATE DWR_CCB_RD_TAC_BRNC DWR_CCB_PY_LOCN_TYPE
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
