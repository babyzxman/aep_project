#!/bin/bash
################################################################################
# Script Name : RUN_EBIZ_OLAP_PAYMENT_MART.sh
# Description : Support Summary Payment SCD1
################################################################################
. ${HOME}/setpath.sh
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$1"

if [[ "${DATA_DATE}" == "" ]]; then
    DATA_DATE=$(date --date "- 1days" +'%Y%m%d')
fi

#RUN_EBIZ_OLAP_PAYMENT_SCD1_TRANS.sh "${DATA_DATE}" &
#RUN_EBIZ_OLAP_PAYMENT_SCD1_MASTER.sh "${DATA_DATE}" &
# wait
PMT_POS_T_PAYMENT_POSPAID_DAILY.sh "${DATA_DATE}" &
PMT_ADJ_T_PAYMENT_POSPAID_DAILY.sh "${DATA_DATE}" &
PMT_T_PAYMENT_ALLOC_DAILY.sh "${DATA_DATE}" &
PMT_EVC_T_PAYMENT_PREPAID_DAILY.sh "${DATA_DATE}" &
PMT_EXT_T_PAYMENT_PREPAID_DAILY.sh "${DATA_DATE}" &
wait

PMT_DAIL_PMT.sh "${DATA_DATE}" &
PMT_DAIL_PMT_COLLCT.sh "${DATA_DATE}" &
PMT_CORP_CHEQ_INFO.sh "${DATA_DATE}" &
PMT_OB_DAIL_INV_PMT_TRNS.sh "${DATA_DATE}" &
PMT_CORP_DAIL_PMT_TXN.sh "${DATA_DATE}" &
PMT_DAIL_PMT_ALLC_COLLCT.sh "${DATA_DATE}" &
PMT_DAIL_PMT_ALLC.sh "${DATA_DATE}" &
PMT_OB_DAIL_DSHOP_RFLL.sh "${DATA_DATE}" &
wait

PMT_DAIL_PMT_CHNL.sh "${DATA_DATE}" &

#...
