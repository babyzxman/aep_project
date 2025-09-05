##!/bin/bash
###########################################################################################
## Script Name    : VC2VCDM_DTN_WEEK_PSSG_IMPCT_SUBR_CELL_SITE.sh
## Parameter      : DATA_DATE
# Project        : Ebiz/OLAP BNIC Dashboard – DTAC Passing impact sub
## Area           : USAGE
## Summary period : Daily
## Author         : Naruebej H.
## Date Created   : 08-07-2025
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

. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

