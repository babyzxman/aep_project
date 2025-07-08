##!/bin/bash
###########################################################################################
## Script Name    : VC2VCDM_DTN_EDMTMP_DIM_PKG_SPLMNTRY_STG01.sh
## Parameter      : DATA_DATE
# Project        : True convergence
# Area           : Profile
# Summary period : Daily 
# Author         : Naruebej H.
# Date Created   : 2025-07-01
###########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA='VC2VCDM';

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi


## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

