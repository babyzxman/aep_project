#!/bin/bash
##########################################################################################
# Script Name    : VCDM_STG_DTN_DWO_PHX_CBS_CDR_MON.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : VCDM - VCDM_STG_DTN_DWO_PHX_CBS_CDR_MON
# Summary period : Daily
# Author         : Naruebej H.
# Date Created   : 2025-09-03
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_${PROJECT_CODE}_${AREA_CODE}_Configuration.ksh

cd ${PATH_OLAP_CONTROL}

#export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[35]}
																						   

echo "DATA_DATE=${DATA_DATE}"
echo "AREA=${AREA}"
echo "PROCESS_NAME=${PROCESS_NAME}"

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

echo "DATA_DATE2=${DATA_DATE}"
## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"


export HADOOP_OPTS="$HADOOP_OPTS -Dcom.amazonaws.sdk.disableCertChecking=true"

hdfs dfs \
 $S3_ACCSS_OPTION \
-Dfs.s3a.path.style.access=true \
-Dfs.s3a.connection.ssl.enabled=true \
-Dfs.s3a.endpoint=$S3_ENDPOINT \
-Dfs.s3a.connection.request.timeout=60 \
-Dfs.s3a.connection.timeout=60 \
-Dmapreduce.map.java.opts=" -Dcom.amazonaws.sdk.disableCertChecking=true " \
-rm -R "s3a://prd-datamart-vertica-outbound-bc/src_aep_hdp/single_loyalty/DWO_PHX_CBS_CDR_MON/"
