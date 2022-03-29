#!/bin/bash
##########################################################################################
# Script Name    : IC_RERATED_CDR.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - IC_RERATED_CDR
# Summary period : Monthly/Daily
# Author         : Anon Y.
# Date Created   : 2020-07-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh


## cd /usr/home/aepuser/OLAP/script/control
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA='IIC'



if [[ "${DATA_DATE}" == "" ]]; then
    DATA_DATE=`vsql -qtc "select to_char(current_date,'YYYYMMDD')"|awk '{print $1}' | head -1`
fi

CheckSourceFlag=Y
PreValdFlag=Y
PostValdFlag=Y

echo "DATA_DATE=$DATA_DATE"
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"

## -- Check Before Run
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"

#. ${OLAP_MASTER_CONTROL} IC_LATEST_CALL1.cfg "${DATA_DATE}"


## Func_Run_Validate "${AREA}" "IC_LATEST_CALL" "Pre" "${PreValdFlag}" "${DATA_DATE}"


# ksh /gfs_landing1/dtac/spark/shell/run_sync_h2v.sh DTPHTT.DAIL_LATEST_IC_CALLER DAIL_LATEST_IC_CALLER
#spark-shell -classpath "/gfs_landing1/dev/vertica/SparkConnector/lib/vertica-jdbc-9.2.1-0.jar:/gfs_landing1/dev/vertica/SparkConnector/lib/vertica-spark2.1_scala2.11.jar" -I /gfs_landing1/dtac/spark/scala/vsql.scala --conf spark.driver.args="DTPHTT.DAIL_LATEST_IC_CALLER DAIL_LATEST_IC_CALLER"


. ${OLAP_MASTER_CONTROL} IC_LATEST_CALL2_Resubmit.cfg "${DATA_DATE}"

## Ebiz_OLAP_Master_Control.ksh IC_USAGE_DAILY.cfg "${DATA_DATE}"
## -- END SCRIPT

