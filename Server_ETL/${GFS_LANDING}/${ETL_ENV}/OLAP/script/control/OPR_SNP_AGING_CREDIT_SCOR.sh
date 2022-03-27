#!/bin/bash
##########################################################################################
# Script Name    : OPR_SNP_AGING_CREDIT_SCOR.sh
# Parameter      :
# Project        :
# Area           : Operation Report
# Summary period :
# Author         : Watcharin Ko.
# Date Created   : 2021-03-03
##########################################################################################
# Change History:
# Version   Changed By            Date            Descriptions
# ---------------------------------------------------------------------------------------
# 1.0       Watcharin Ko.         02-11-2020      Initial Version
##########################################################################################

. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[16]}

SYSTEM_TIMESTAMP="$(date +'%Y%m%d_%H%M%S')"
LOG_TIMESTAMP="$(date +'%Y-%m-%d %H:%M:%S')"
#*****************************************************************************************
#  Log variable
#*****************************************************************************************


if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

ETL_SCREEN_LOG="${PATH_LOG}/Screen_${PROJECT_CODE}_${PROCESS_NAME}_${DATA_DATE}_${SYSTEM_TIMESTAMP}.log"

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

G_MNTH=$(date -d "${NEXT_DATA_DATE} -1 month" +"%Y%m")
PREV_G_MNTH=$(date -d "${NEXT_DATA_DATE} -2 month" +"%Y%m")

echo "DATA_DATE=${DATA_DATE}"
echo "G_MNTH=$G_MNTH"
echo "PREV_G_MNTH=$PREV_G_MNTH"

## ------ Validate Transaction Befor Running --------------
## -- Must Have No Data On Table, If Need Rerun Then Manual Delete Data First
  VALID_QUERY1=$(echo "SELECT CASE WHEN COUNT(*) >= 1 THEN 'Y' ELSE 'N' END AS VALIDATE_DATA FROM ( SELECT DISTINCT MNTH_ID FROM DTPVTA_OPR.SNP_AGING_CREDIT_SCOR WHERE MNTH_ID = ${G_MNTH} ) AS VLD ;")
  RESULT1=`vsql -qtc "${VALID_QUERY1}" | awk '{print $1}'`

if [ "${RESULT1}" == "N" ]; then

    ## --Execute on Feb-2017 then validate data on BILL_CYCLE_ID in Dec-2016 (C7)
    VALID_QUERY2=$(echo "SELECT CASE WHEN COUNT(*) <> 28 THEN 'N' ELSE 'Y' END AS VALIDATE_DATA 
                         FROM (
                         SELECT DISTINCT BILL_CYCLE_ID FROM DTPVTB.DWR_CBS_AR_INVOICE 
                         WHERE TRANS_TYPE IN ('BLL') 
                         AND BILL_CYCLE_ID BETWEEN CAST(${PREV_G_MNTH}||'01' AS INT) AND CAST(${PREV_G_MNTH}||'28' AS INT) 
                         GROUP BY 1) AS VLD;")
    
    RESULT2=`vsql -qtc "${VALID_QUERY2}" | awk '{print $1}'`

    if [ "${RESULT2}" == "Y" ]; then

    ## -- Check Data Aggregate
    VALID_QUERY3=$(echo "SELECT CASE WHEN COUNT(*) = 2 THEN 'Y' ELSE 'N' END AS VALIDATE_DATA 
                       FROM ( 
                       SELECT SCRIPT_NAME 
                       FROM DTPVTA_OPR.BACKUP_AGING 
                       WHERE SCRIPT_NAME IN ('CAGIV004_02.sql','CAGIV004_01.sql') 
		       AND SCRIPT_GROUP = 'ALL'
                       AND MNTH_ID = ${G_MNTH} GROUP BY 1 ) AS VLD;") 
    RESULT3=`vsql -qtc "${VALID_QUERY3}" | awk '{print $1}'`

	if [ "${RESULT3}" == "Y" ]; then

## -- Get information for Check Source
CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = '${PROCESS_NAME}';" | awk '{print $1}'`

CheckSourceFlag=`echo ${CheckList} | cut -d"|" -f1`
PreValdFlag=`echo ${CheckList} | cut -d"|" -f2`
PostValdFlag=`echo ${CheckList} | cut -d"|" -f3`

## -- Check Before Running
## -- Source SCD1 , SCD2 , T3
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
## -- Source ODS (T1)
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"

## -- Running Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

## -- Reconcile Data
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"
	
	else
		echo "##########################################################################################" | tee -a ${ETL_SCREEN_LOG}
		echo "##[${LOG_TIMESTAMP}] Screen Log : (${ETL_SCREEN_LOG}). " | tee -a ${ETL_SCREEN_LOG}
		echo "##[${LOG_TIMESTAMP}] -----------------------------------------------------" | tee -a ${ETL_SCREEN_LOG}
        	echo "##[${LOG_TIMESTAMP}] WARNING: Data Not Insert To Table (DTPVTA_OPR.BACKUP_AGING)" | tee -a ${ETL_SCREEN_LOG}
        	echo "##########################################################################################"  | tee -a ${ETL_SCREEN_LOG}
		exit 0

	fi

    else
	echo "##########################################################################################" | tee -a ${ETL_SCREEN_LOG}
	echo "##[${LOG_TIMESTAMP}] Screen Log : (${ETL_SCREEN_LOG}). " | tee -a ${ETL_SCREEN_LOG}
	echo "##[${LOG_TIMESTAMP}] -----------------------------------------------------" | tee -a ${ETL_SCREEN_LOG}
        echo "##[${LOG_TIMESTAMP}] WARNING: Compelted With No Data, Wait For The Data Of Cycle 7 Has Completed First" | tee -a ${ETL_SCREEN_LOG}
        echo "##########################################################################################"  | tee -a ${ETL_SCREEN_LOG}
        exit 0

    fi

else
  echo "##########################################################################################" | tee -a ${ETL_SCREEN_LOG}
  echo "##[${LOG_TIMESTAMP}] Screen Log : (${ETL_SCREEN_LOG}). " | tee -a ${ETL_SCREEN_LOG}
  echo "##[${LOG_TIMESTAMP}] -----------------------------------------------------" | tee -a ${ETL_SCREEN_LOG}
  echo "##[${LOG_TIMESTAMP}] WARNING: Data Already Insert To Table (DTPVTA_OPR.SNP_AGING_CREDIT_SCOR)" | tee -a ${ETL_SCREEN_LOG}
  echo "##########################################################################################"  | tee -a ${ETL_SCREEN_LOG}
  exit 0

fi

## -- End Script
