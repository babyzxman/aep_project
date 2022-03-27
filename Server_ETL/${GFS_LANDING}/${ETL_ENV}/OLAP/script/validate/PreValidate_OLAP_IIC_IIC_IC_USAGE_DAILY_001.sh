#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IIC_SIC_IC_USAGE_DAILY_001.sh 
# Parameter      : 
# Project        : 
# Area           : IC
# Summary period : 
# Author         : Owat 
# Date Created   : 2021-05-21
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_SCD2_SCD2_DWR_DEF_MAPP_CALL_ITEM_HIST_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="N"


for Table in DWO_INTC_MMS DWO_INTC_SMS DWO_INTC_VOICE #DWO_INTC_VDO
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    exit 1
  else
    CheckFlag="Y"
  fi
done


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

CHECK_DATE=$(echo "${DATA_DATE}" |awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')

### TEST #########
#CHECK_DATE="2021-04-19"
#END_TIME="2021-04-19 09:00:00"
SPARK_MASTER_CONTROL="/gfs_landing1/dtac/OLAP/spark_engine"
#ROUND="1"
#########


SQL_STATE="select case when count(1) > 40000 then 'Y' else 'N' end  as checkflag  from dtphtb.dwl_primary_msisdn_lkp where to_date(load_Date - interval 1 day) = '${CHECK_DATE}'"

#CheckFlag=`impala -B -d "${DB_COMMON}" -q "${SQL_STATE}" |awk '{print $1}' | head -1`

CheckFlag=`spark-submit --num-executors 10 --executor-memory 70g --executor-cores 7 --driver-memory 70g  ${SPARK_MASTER_CONTROL}/spark_sql.py "${SQL_STATE}" |awk -F'|' '{print $2}' | tail -3 |  head -1 |  nawk '{gsub(/^[ ]*/,"",$0); gsub(/[ ]*$/,"",$0) ; print }'`

echo "Check flag = ${CheckFlag}"


if [ "${CheckFlag}" != "Y" ];
then
	echo "Table dtphtb.dwl_primary_msisdn_lkp is not update!"
	exit 1
fi  

if [ "${CheckFlag}" == "N" ]
then
  exit 1
fi

