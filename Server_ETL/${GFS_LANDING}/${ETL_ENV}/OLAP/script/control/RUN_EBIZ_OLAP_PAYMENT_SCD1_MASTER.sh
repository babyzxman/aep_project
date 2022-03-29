#!/bin/bash
################################################################################
# Script Name : RUN_EBIZ_OLAP_PAYMENT_SCD1_MASTER.sh
# Description : Support Summary Payment SCD1
################################################################################
. ${HOME}/setpath.sh
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
DATA_DATE="$1"

if [[ "${DATA_DATE}" == "" ]]; then
    DATA_DATE=`vsql -qtc "select to_char(current_date - 1,'YYYYMMDD')"|awk '{print $1}' | head -1`
fi

SCD1_DWR_CBS_AR_DIC_BANK_INFO.sh "${DATA_DATE}"
SCD1_DWR_CBS_AR_DIC_BANK_BRANCH.sh "${DATA_DATE}"
SCD1_DWR_CBS_BLL_T_BME_OPERATOR.sh "${DATA_DATE}"
SCD1_DWR_CBS_BLL_T_BME_ORGANIZATION.sh "${DATA_DATE}"
SCD1_DWR_CBS_AR_DIC_PAYMENT_METHOD.sh "${DATA_DATE}"
SCD1_DWR_CBS_AR_DIC_TRX_TYPE.sh "${DATA_DATE}"
SCD1_DWR_CBS_AR_DIC_CHANNEL.sh "${DATA_DATE}"
SCD1_DWR_CCB_CS_DUAL_MAST.sh "${DATA_DATE}"
SCD1_DWR_CBS_AR_DIC_REASON_CODE.sh "${DATA_DATE}"
SCD1_DWR_CBS_AR_TS_I18N_RESOURCE.sh "${DATA_DATE}"
SCD1_DWR_CBS_AR_REFUND.sh "${DATA_DATE}"
SCD1_DWR_CBS_AR_CUST_CHEQUE_PAYMENT.sh "${DATA_DATE}"
