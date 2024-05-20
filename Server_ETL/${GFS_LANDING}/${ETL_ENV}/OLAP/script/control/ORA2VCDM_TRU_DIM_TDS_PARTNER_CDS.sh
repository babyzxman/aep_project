##!/bin/bash
###########################################################################################
## Script Name    : ORA2VCDM_TRU_DIM_TDS_PARTNER_CDS.sh
## Parameter      : DATA_DATE
## Project        : Data Monetization
## Area           : Profile-ThaiID
## Summary period : Daily
## Author         : Apipa K.
## Date Created   : 08-03-2024
###########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA="ORA2VCDM"

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

echo "DATA_DATE=$DATA_DATE"

#### -- Run Transform
echo "OLAP_MASTER_CONTROL=${SPARK_MASTER_CONTROL}"

#. ${SPARK_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

. /gfs_landing1/dtac/OLAP/spark_engine_test/SPARK_Master_Control.ksh ${PROCESS_NAME}.cfg "${DATA_DATE}"

#spark-submit --master yarn \
#--deploy-mode cluster \
#--jars '/gfs_landing1/dtac/oracle/ojdbc8.jar,/gfs_landing1/dtac/spark/lib/vertica-jdbc-9.2.1-0.jar,/gfs_landing1/dtac/spark/lib/vertica-spark2.1_scala2.11.jar' \
#--conf 'spark.executor.extraJavaOptions=-Dcom.amazonaws.sdk.disableCertChecking=true' \
#--conf 'spark.driver.extraJavaOptions=-Dcom.amazonaws.sdk.disableCertChecking=true' \
#/gfs_landing1/dtac/OLAP/script/transform/Transform_OLAP_ORA2VCDM_ORA2VCDM_TRU_DIM_TDS_PARTNER_CDS_001.py




