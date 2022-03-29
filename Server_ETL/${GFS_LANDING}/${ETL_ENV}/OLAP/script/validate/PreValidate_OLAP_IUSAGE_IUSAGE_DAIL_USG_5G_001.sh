##########################################################################################
# Script Name    : PreValidate_OLAP_IUSAGE_IUSAGE_DAIL_USG_5G_001.sh
# Parameter      :
# Project        :
# Area           : Usage
# Summary period : DAIL_USG_5G
# Author         : Sunisa N.
# Date Created   : 2021-06-07
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_IUSAGE_Configuration.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_IUSAGE_IUSAGE_DAIL_USG_5G_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2
PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"

##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE+1
for Table in DWO_MD_USAGE_5G DWO_MD_OUSAGE_5G
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi


