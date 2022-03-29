#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IUSAGE_IUSAGE_TMP_VOL_DAIL_POP_SUBR_REVN_DTN_001.sh
# Parameter      : 
# Project        : 
# Area           : Usage
# Summary period : 
# Author         : Chutima K.
# Date Created   : 2020-12-21
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
 
if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_IUSAGE_IUSAGE_TMP_VOL_DAIL_POP_SUBR_REVN_DTN_001.sh <PROCESS_NAME> <DATA_DATE>"
fi
 
PROCESS_NAME=$1
DATA_DATE=$2
 
PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
 
## Check Source Ready
CheckFlag="Y"

##-- CHECK PROCESS AS OF BUSINESS DATE
for CheckProcess in VC2IM_DIM_CCB_CS_PKGP_EIS VC2IM_DIM_CCB_CS_EIS_GRUP VC2IM_DIM_DEF_CBS_OFFER_RANGE VC2IM_MAPP_POCKET VC2IM_ODS_DEF_CLSTR_PACK_FEE VC2IM_MAPP_PACK VC2IM_DWR_CCB_CS_CUST_PMTN VC2IM_DWR_CCB_CS_SUBR_PCN VC2IM_DWR_CCB_CS_PKPL_PCN 
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done
 
if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

##########################################################################################
# Check Source T2-SCD or T2-Wipro.
##########################################################################################
for Table in DWR_CHRG_TARIFF_INFO_VCE DWR_CHRG_TARIFF_INFO_SMS DWR_CHRG_TARIFF_INFO_MMS DWR_CHRG_TARIFF_INFO_DTA
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ "${CheckFlag}" == "N" ]
then
  exit 1
fi

##########################################################################################
# Check Source T1-ODS.
##########################################################################################
for Table in DWO_CBS_CDR_OREC DWO_CBS_CDR_OSMS DWO_CBS_CDR_OMMS DWO_CBS_CDR_ODATA DWO_CBS_CDR_OCONTENT DWO_CBS_CDR_OMON DWO_CBS_CDR_OMGR DIM_CBS_TS_PRODUCTOFFER USG_T_SUB_ACCT_USAGE_DAILY
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ "${CheckFlag}" == "N" ]
then
  exit 1
fi

