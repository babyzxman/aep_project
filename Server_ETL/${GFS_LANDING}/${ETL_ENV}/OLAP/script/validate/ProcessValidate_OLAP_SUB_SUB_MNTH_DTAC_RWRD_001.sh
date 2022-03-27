#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_MNTH_DTAC_RWRD_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Nattawut K.
# Date Created   : 2021-02-17
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_MNTH_DTAC_RWRD_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

ERROR_MSG=''
IS_COMPLETED='N'

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

MNTH_ID=$(echo ${DATA_DATE} | cut -c1-6)
PREV_MNTH_ID=$(date -d "${DATA_DATE} - 31 day" +'%Y%m')
DT=$(date -d "${DATA_DATE}" +'%Y-%m-%d')


##########################################################################################
##-- CHECK PROCESS AS OF BUSINESS DATE
##########################################################################################

CheckFlag="Y"

for Table in  SUB_SNP_MNTH_SUBR_PROFL SUB_DIM_SUBR_PROFL SUB_MNTH_SNP_CUSTOMER SCD1_DWR_CCB_CS_CUST SCD1_DWR_CCB_CS_SPKD_PCN SCD1_DWR_CCB_CS_RSET_NXCL SUB_MNTH_SNP_SBSCRPN_PRP BILL_INV_INFO   
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

## VALIDATE DATA IS READY - FCT_MNTH_BILL_SUBR
MSG1="VALIDATE DATA ${DB_AGG}.FCT_MNTH_BILL_SUBR (MNTH_ID=${MNTH_ID})"

VALID_QUERY1=$(echo "
SELECT 'Y' AS VALID_FLAG
FROM (SELECT COUNT(DISTINCT BILL_CYCL) AS NO_OF_CYC
      FROM  ${DB_AGG}.FCT_MNTH_BILL_SUBR
      WHERE MNTH_ID = '${MNTH_ID}'
      AND   INV_TYPE_CD = '0'
     ) A
WHERE A.NO_OF_CYC = 7 ;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY1}" "${MSG1}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

## VALIDATE DATA IS READY - BILL_STMT_HEDR
MSG2="VALIDATE DATA ${DB_AGG}.BILL_STMT_HEDR (BILL_MNTH=${MNTH_ID})"

VALID_QUERY2=$(echo "
SELECT 'Y' AS VALID_FLAG
FROM (SELECT COUNT(DISTINCT BILL_CYCL) AS NO_OF_CYC
      FROM  ${DB_AGG}.BILL_STMT_HEDR
      WHERE BILL_MNTH = '${MNTH_ID}'
     ) A
WHERE A.NO_OF_CYC = 7 ;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY2}" "${MSG2}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi



##-- CHECK PROCESS AS OF MONTHS

## RECONCILE DATA
VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*) = 6 THEN 'Y' ELSE 'N' END AS CHECK_ROW
FROM (
SELECT MNTH_ID 
FROM DTPVTA.MNTH_DTAC_RWRD_REV_PRP
WHERE MNTH_ID BETWEEN TO_CHAR(CAST('${DATA_DATE}'::DATE - INTERVAL '5' MONTH AS DATE),'YYYYMM') AND  TO_CHAR('${DATA_DATE}'::DATE,'YYYYMM')
GROUP BY 1 
ORDER BY 1)A ;
")


NO_OF_RCRD=`vsql -qtc "${VALID_QUERY}" |awk '{print $1}' | head -1`


echo "### INFO: Checking table DTPVTA.MNTH_DTAC_RWRD_REV_PRP ###"

if [ ${NO_OF_RCRD} = "N" ]
then
	ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table DTPVTA.MNTH_DTAC_RWRD_REV_PRP  did not completed run for entirely months: Total run: 6 Months"
	IS_COMPLETED="N"
else
	IS_COMPLETED="Y"
	echo "####MNTH_DTAC_RWRD_REV_PRP .... completed."
fi

if [ ${IS_COMPLETED} = "N" ]
then
	echo -e ${ERROR_MSG}
	CheckFlag="N"
fi

## RECONCILE DATA
VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*) = 6 THEN 'Y' ELSE 'N' END AS CHECK_ROW
FROM (
SELECT MNTH_ID 
FROM DTPVTA.FCT_MNTH_BILL_SUBR
WHERE MNTH_ID BETWEEN TO_CHAR(CAST('${DATA_DATE}'::DATE - INTERVAL '5' MONTH AS DATE),'YYYYMM') AND  TO_CHAR('${DATA_DATE}'::DATE,'YYYYMM')
GROUP BY 1 
ORDER BY 1)A ;
")


NO_OF_RCRD=`vsql -qtc "${VALID_QUERY}" |awk '{print $1}' | head -1`



echo "### INFO: Checking table DTPVTA.FCT_MNTH_BILL_SUBR ###"

if [ ${NO_OF_RCRD} = "N" ]
then
	ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table DTPVTA.FCT_MNTH_BILL_SUBR  did not completed run for entirely months: Total run: 6 Months"
	IS_COMPLETED="N"
else
	IS_COMPLETED="Y"
	echo "###FCT_MNTH_BILL_SUBR .... completed."
fi

if [ ${IS_COMPLETED} = "N" ]
then
	echo -e ${ERROR_MSG}
	CheckFlag="N"
fi



if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
