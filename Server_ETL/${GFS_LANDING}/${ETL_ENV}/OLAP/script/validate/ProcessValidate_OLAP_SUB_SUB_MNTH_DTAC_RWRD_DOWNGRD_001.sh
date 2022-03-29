#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_MNTH_DTAC_RWRD_DOWNGRD_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Nattawut K.
# Date Created   : 2021-03-09
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_MNTH_DTAC_RWRD_DOWNGRD_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

ERROR_MSG=''
IS_COMPLETED='N'

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')


##########################################################################################
##-- CHECK PROCESS AS OF BUSINESS DATE
##########################################################################################

CheckFlag="Y"

for Table in SCD1_DWR_CCB_CS_SPKD_PCN SUB_SNP_DAIL_SUBR_PROFL SUB_DIM_OFFER SUB_SBSCRPN_LOGIC SCD1_DWR_CCB_CS_RSET_NXCL SCD2_DWR_DTAC_REWARD_SEGMENT_HIST SCD1_DWR_CCB_CS_SUBR_PCN SCD1_DWR_CCB_CS_CUST SUB_DIM_SUBR_PROFL
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##-- CHECK PROCESS AS OF MONTHS

## RECONCILE DATA
##VALID_QUERY=$(echo "
##SELECT CASE WHEN COUNT(*) = 6 THEN 'Y' ELSE 'N' END AS CHECK_ROW
##FROM (
##SELECT MNTH_ID 
##FROM DTPVTA.SUB_MNTH_DTAC_RWRD
##WHERE MNTH_ID BETWEEN TO_CHAR(CAST('${DATA_DATE}'::DATE - INTERVAL '5' MONTH AS DATE),'YYYYMM') AND  TO_CHAR('${DATA_DATE}'::DATE,'YYYYMM')
##GROUP BY 1 
##ORDER BY 1)A ;
##")
##
##
##NO_OF_RCRD=`vsql -qtc "${VALID_QUERY}" |awk '{print $1}' | head -1`
##
##
##echo "### INFO: Checking table DTPVTA.MNTH_DTAC_RWRD_REV_PRP ###"
##
##if [ ${NO_OF_RCRD} = "N" ]
##then
##	ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table DTPVTA.MNTH_DTAC_RWRD_REV_PRP  did not completed run for entirely months: Total run: 6 Months \n"
##	IS_COMPLETED="N"
##else
##	IS_COMPLETED="Y"
##	ERROR_MSG ="${ERROR_MSG}### MNTH_DTAC_RWRD_REV_PRP .... completed."
##fi
##
##echo "${IS_COMPLETED}"
##
##if [ ${IS_COMPLETED} = "N" ]
##then
##	echo -e ${ERROR_MSG}
##	CheckFlag="N"
##fi
##
#### RECONCILE DATA
##VALID_QUERY=$(echo "
##SELECT CASE WHEN COUNT(*) = 6 THEN 'Y' ELSE 'N' END AS CHECK_ROW
##FROM (
##SELECT MNTH_ID 
##FROM DTPVTA.FCT_MNTH_BILL_SUBR
##WHERE MNTH_ID BETWEEN TO_CHAR(CAST('${DATA_DATE}'::DATE - INTERVAL '5' MONTH AS DATE),'YYYYMM') AND  TO_CHAR('${DATA_DATE}'::DATE,'YYYYMM')
##GROUP BY 1 
##ORDER BY 1)A ;
##")
##
##
##NO_OF_RCRD=`vsql -qtc "${VALID_QUERY}" |awk '{print $1}' | head -1`
##
##
##
##echo "### INFO: Checking table DTPVTA.FCT_MNTH_BILL_SUBR ###"
##
##if [ ${NO_OF_RCRD} = "N" ]
##then
##	ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table DTPVTA.FCT_MNTH_BILL_SUBR  did not completed run for entirely months: Total run: 6 Months"
##	IS_COMPLETED="N"
##else
##	IS_COMPLETED="Y"
##	ERROR_MSG ="${ERROR_MSG}### FCT_MNTH_BILL_SUBR .... completed."
##fi
##
##echo "${IS_COMPLETED}"
##
##if [ ${IS_COMPLETED} = "N" ]
##then
##	echo -e ${ERROR_MSG}
##	CheckFlag="N"
##fi



if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
