#!/bin/bash
################################################################################
# Script Name : RUN_EBIZ_OLAP_PRM_SCD1_MASTER.sh
# Description : Support Summary Partner Revenue Management SCD1
################################################################################
. ${HOME}/setpath.sh
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
DATA_DATE="$1"

if [[ "${DATA_DATE}" == "" ]]; then
    DATA_DATE=`vsql -qtc "select to_char(current_date - 1,'YYYYMMDD')"|awk '{print $1}' | head -1`
fi

ksh SCD1_DWR_PRM_POSTPAID_SERVICELV_CONTENT.sh "${DATA_DATE}" &
ksh SCD1_DWR_PRM_POSTPAID_SERVICELV_RENTAL.sh "${DATA_DATE}" &
ksh SCD1_DWR_PRM_POS_SERVICELV_SPECIALNUMBER.sh "${DATA_DATE}" &
ksh SCD1_DWR_PRM_SERVICELV_CONTENT.sh "${DATA_DATE}" &
ksh SCD1_DWR_PRM_SERVICELV_RENTAL.sh "${DATA_DATE}" &
ksh SCD1_DWR_PRM_SERVICELV_SPECIALNUMBER.sh "${DATA_DATE}" &
ksh SCD1_DWR_PRM_PARTNER_PROFILE.sh "${DATA_DATE}" &
ksh SCD1_DWR_PRM_CBS_OCS_CONTTARIFF.sh "${DATA_DATE}" &
wait

echo "--------------------- Run Done ---------------------"
