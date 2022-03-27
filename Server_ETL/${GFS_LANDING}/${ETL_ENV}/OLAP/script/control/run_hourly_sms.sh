#!/bin/bash

RUN_DATE=$1
DATE_DATE=`echo ${RUN_DATE}|awk '{print substr($1,1,4)"-"substr($1,5,2)"-"substr($1,7,2)}'` 

iecho()
{
  echo "$(date +'[%Y-%m-%d][%T]'): $@"
}

##MAIN
iecho "INF: run process [P_OB_HOUR_SALE_KPI_RPT_D] ..."
ksh  /gfs_landing1/dtac/Outbound_Process/EDW/Scripts/TD/Master_Export_Outbound.sh  -pn P_OB_HOUR_SALE_KPI_RPT_D -bd ${RUN_DATE}
if [ $? -ne 0 ]
then
  iecho "ERR: run process fail"
fi

echo "\n##################################################################################################\n"

