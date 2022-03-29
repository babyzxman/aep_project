#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_VC2IM_VC2IM_DWR_NW_MAST_CELL_SITE_001.sh 
# Parameter      :
# Project        :
# Area           : SUsage
# Summary period :
# Author         : Ugrite H.
# Date Created   : 2021-10-16
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PostValidate_OLAP_VC2IM_VC2IM_DWR_NW_MAST_CELL_SITE_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

DATA_DT=$(date -d "${DATA_DATE}" +'%Y-%m-%d')

SQL_VALIDATE="
refresh dtphtb.dwr_nw_mast_cell_site;

select case when a.cnt>0 then 'Y' else 'N' end
from (select count(*) as cnt from dtphtb.dwr_nw_mast_cell_site) a;
"

err_impala=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err; > ${err_impala}
CheckResult=$( impala --quiet -q "${SQL_VALIDATE}" 2>>${err_impala} |tail -2|head -1 |awk '{print $2}' )

echo "### Query ### ${SQL_VALIDATE}"
echo "### Check result: ${CheckResult}" 

if [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
elif [ "${CheckResult}" == "Y" ];
then 
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: INFO: PostValidate completed."
else
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: PostValidate, please check data in target table"
   exit 1
fi
