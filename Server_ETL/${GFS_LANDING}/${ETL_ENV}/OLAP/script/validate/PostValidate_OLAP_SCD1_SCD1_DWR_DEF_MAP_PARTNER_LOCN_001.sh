#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_SCD2_SCD2_DWR_DEF_MAP_PARTNER_LOCN_001.sh
# Parameter      :
# Project        :
# Area           : SALES
# Summary period :
# Author         : Sasipin S.
# Date Created   : 2021-01-20
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

MNTH_ID=$(echo ${DATA_DATE} | cut -c1-6)
PREV_MNTH_ID=$(date -d "${DATA_DATE} - 30 day" +'%Y%m')

CheckFlag="Y"

MSG="RECONCILE ZONE_NM"

## RECONCILE DATA
VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(DISTINCT ODS_MAP.ZONE_NM) > 0 THEN 'N' ELSE 'Y' END AS FLAG
FROM  ${DB_BASE}.DWR_DEF_MAP_PARTNER_LOCN as ODS_MAP
LEFT  JOIN (SELECT PO_ZONE_EN AS ZONE_EN
            FROM  ${DB_BASE}.DWR_DEF_CLSTR_MAST_HIST
            WHERE RCRD_END_DT = '9999-12-31 23:59:59'
            AND   PROVINCE_CD < 0
            GROUP BY 1
           ) AS CLSTR_MAST
ON    ODS_MAP.ZONE_NM = CLSTR_MAST.ZONE_EN
WHERE UPPER(ODS_MAP.CHNL_TYPE_NM) = 'POSTPAID VAN'
AND   CLSTR_MAST.ZONE_EN IS NULL
;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
