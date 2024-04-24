##!/bin/bash
###########################################################################################
## Script Name    : ORA2VCDM_DIM_IDNT_MAPPING.sh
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
#echo "OLAP_MASTER_CONTROL=${SPARK_MASTER_CONTROL}"

#. ${SPARK_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"


spark-submit --master yarn \
--deploy-mode client \
 --num-executors 5  \
--executor-memory 10g \
--executor-cores 2 \
--jars '/landing1/dtac-dev/oracle/ojdbc8.jar,/landing1/dtac-dev/vertica/SparkConnector/lib/vertica-jdbc-12.0.4-0.jar,/landing1/dtac-dev/vertica/SparkConnector/lib/vertica-spark2.1_scala2.11.jar' \
--conf spark.yarn.maxAppAttempts=1 \
--conf spark.sql.broadcastTimeout=900 \
/landing1/dtac-dev/OLAP/script/transform/Transform_OLAP_ORA2VCDM_ORA2VCDM_DIM_IDNT_MAPPING_001.py /landing1/dtac-dev/OLAP/config/Ebiz_OLAP_Global_Environment.ksh

