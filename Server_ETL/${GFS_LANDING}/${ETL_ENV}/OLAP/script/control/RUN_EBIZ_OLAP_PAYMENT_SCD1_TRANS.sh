#!/bin/bash
################################################################################
# Script Name : RUN_EBIZ_OLAP_PAYMENT_SCD1_TRANS.sh
# Description : Support Summary Payment SCD1
################################################################################
. ${HOME}/setpath.sh
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
 DATA_DATE="$1"

if [[ "${DATA_DATE}" == "" ]]; then
    DATA_DATE=`vsql -qtc "select to_char(current_date - 1,'YYYYMMDD')"|awk '{print $1}' | head -1`
fi

# Payment Transaction SCD1.
SCD1_DWR_CBS_AR_PAYMENT.sh "${DATA_DATE}"
SCD1_DWR_CBS_AR_LOG_TRX.sh "${DATA_DATE}"
SCD1_DWR_CBS_AR_CUST_PRINT_SRC.sh "${DATA_DATE}"
SCD1_DWR_CBS_AR_LOG_TRX_DETAIL.sh "${DATA_DATE}"
SCD1_DWR_CBS_AR_CREDIT_BALANCE.sh "${DATA_DATE}"

