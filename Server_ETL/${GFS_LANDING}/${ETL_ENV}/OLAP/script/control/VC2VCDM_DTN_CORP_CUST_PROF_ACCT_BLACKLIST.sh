##!/bin/bash
###########################################################################################
## Script Name    : VC2VCDM_DTN_CORP_CUST_PROF_ACCT_BLACKLIST.sh
## Parameter      : DATA_DATE
## Project        : Data Monetization
## Area           : Profile-ThaiID
## Summary period : Daily
## Author         : Natthamon R.
## Date Created   : 09-05-2024
###########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA="VC2VCDM"

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

echo "DATA_DATE=$DATA_DATE"

#### -- Run Transform
echo "OLAP_MASTER_CONTROL=${SPARK_MASTER_CONTROL}"

#. ${SPARK_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

. /gfs_landing1/dtac/OLAP/spark_engine_test/SPARK_Master_Control.ksh ${PROCESS_NAME}.cfg "${DATA_DATE}"






