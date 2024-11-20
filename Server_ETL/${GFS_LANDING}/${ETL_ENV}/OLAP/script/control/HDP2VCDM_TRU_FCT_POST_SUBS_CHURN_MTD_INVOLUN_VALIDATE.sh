##!/bin/bash
###########################################################################################
## Script Name    : HDP2VCDM_TRU_FCT_POST_SUBS_CHURN_MTD_INVOLUN_VALIDATE.sh
## Parameter      : 1.PRCS_NM
##                  2.DATA_DATE
##                  3.FLAG_FORCE_RUN
## Project        : Data Monetization
## Area           : HDP2VCDM
## Summary period : Daily
## Date Created   : 06-08-2024
###########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

export PROCESS_NAME="$1"
export DATA_DATE="$2"
export AREA="HDP2VCDM"
export refreshed_date=""
export FLAG_STATUS="N"

if [[ "${DATA_DATE}" == "" ]]; then
  DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

echo "DATA_DATE=$DATA_DATE"

#### -- Run Transform
echo "OLAP_MASTER_CONTROL=${SPARK_MASTER_CONTROL}"
echo ". /gfs_landing1/dtac/OLAP/script/control/TRU_Prevalidate_Dependency.sh ${PROCESS_NAME} ${DATA_DATE}"
. /gfs_landing1/dtac/OLAP/script/control/TRU_Prevalidate_Dependency.sh ${PROCESS_NAME} ${DATA_DATE}

Func_Run_Pre_Validate