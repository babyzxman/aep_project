#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_OPR_OPR_SBSCRBR_PMT_INFO_UPD71_001.sh
# Parameter      :
# Project        :
# Area           : Subscription
# Summary period :
# Author         : Ploykwan N.
# Date Created   : 2020-12-15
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
# for Table in
# do
# ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
# if [ $? -ne 0 ]
# then
#    CheckFlag="N"
# fi
# done

##-- CHECK PROCESS AS OF BUSINESS DATE
for Table in SCD1_DWR_CBS_AR_PAYMENT SCD1_DWR_CBS_AR_LOG_TRX SCD1_DWR_CBS_AR_LOG_TRX_DETAIL SCD1_DWR_CBS_AR_CUST_PRINT_SRC vc2im_dwr_cbs_account SCD1_DWR_CBS_BLL_T_BME_ORGANIZATION SCD1_DWR_CBS_BLL_TS_AUTHFIELD SCD1_DWR_CBS_AR_DIC_BANK_INFO SCD1_DWR_CBS_AR_TS_I18N_RESOURCE SCD1_DWR_CBS_AR_DIC_TRX_TYPE SCD1_DWR_CBS_AR_DIC_CHANNEL SCD1_DWR_CBS_AR_DIC_PAYMENT_METHOD SCD1_DWR_CBS_AR_DIC_REASON_CODE SCD1_DWR_CBS_AR_LOG_REQUEST SCD1_DWR_CCB_CS_CUST vc2im_dim_co_type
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
