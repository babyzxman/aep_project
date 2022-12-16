#!/bin/ksh 
#----------------------------------------------------------------------------------------------------
#-- SCRIPT NAME : Export_OB_BI_PREPAID_REV.sql
#-- DESCRIPTION : 
#-- AUTHOR        :  Piyanat K.
#-- CREATED DATE: 2017-09-13
#-- USAGE    
#--           ${TGTVDB} : PDUVREDW
#--
#--OUTPUT 
#--           YYYYMMDDHHMISS_BI_PREPAID_REV.txt
#----------------------------------------------------------------------------------------------------
#-- CHANGED REVISION  : 
#--  
#-- 2017-12-11  : Watcharin Ko.   IM257301 Extend scale of CHRG_DURATION and CHRG_VOLUME column from (18,2) to (19,2)
#-- 2022-12-09  : Kosin Y.        Support SR105514 CPA Partial charge
#----------------------------------------------------------------------------------------------------
#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

TOTAL_ROWS=0

Usage()
{
  echo "usage: ${PROGNAME} [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]"
}

if [ $# -eq 6 ]
then
  PROCESS_NAME=$1
  DB=$2
  TABLE_NAME=$3
  EXPORT_FILE_NAME=$4
  LOG_FILE_EXPORT=$5
  BUSINESSDATE=$6
else
  Usage
  return 9
fi

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc
 
# ======================================================================== #
# Query for get data from database							      				  			  #
# ======================================================================== #
CURR_DATE=$(date '+%Y%m%d%H%M%S')
CURR_TIME=$(date '+%H%M%S')

EXPORT_FILE_NAME=`echo  "${FullFileName}" |  sed s/235959/${CURR_TIME}/`
FullFileName=${EXPORT_FILE_NAME}

#--Header--
#--Company code, Transaction date, CDR_TYPE, Usage Service Type, CBS Offer ID, Sum of No. CDR, Sum charge duration, Sum charge amount, Sum charge volume

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
ExpQry=`echo "
SELECT
     COALESCE(TO_CHAR(A.COMP_CD),'')
     ,COALESCE(TRIM(CAST(TO_CHAR(A.DAY_ID, 'YYYYMMDD')||''  AS VARCHAR(255))),'')
     ,COALESCE(TO_CHAR(
	 	CASE
			WHEN A.SRC_TYPE = 'CONTENT' AND A.USAG_TYPE = 'Carrier billing' THEN A.SRC_TYPE||' DOB'
			WHEN A.SRC_TYPE = 'CONTENT' AND A.USAG_TYPE <> 'Carrier billing' THEN A.SRC_TYPE||' CPA'
			WHEN A.SRC_TYPE = 'FILLFEE' AND A.USAG_TYPE = 'DOB Partial' THEN A.SRC_TYPE||' DOB'
			WHEN A.SRC_TYPE = 'FILLFEE' AND A.USAG_TYPE = 'CPA Partial' THEN A.SRC_TYPE||' CPA'
			ELSE A.SRC_TYPE
		END
	),'')
     ,COALESCE(TRIM(CAST(CASE WHEN A.SRC_TYPE IN ('PLB', 'BON', 'EXM', 'EXL', 'TOU') THEN '9999' ELSE A.USG_SRVC_PROD_CD END  AS VARCHAR(255))),'')
     ,COALESCE(TRIM(CAST(COALESCE(A.OFFERID ,'') AS VARCHAR(255))),'')
     ,COALESCE(TO_CHAR(SUM(A.NCALL)::DECIMAL(18,0) ),'')
     ,COALESCE(TO_CHAR(SUM(A.CHRG_DURATION)::DECIMAL(19,2) ),'')
     ,COALESCE(TO_CHAR(SUM(
	 	CASE 
			WHEN A.USAG_TYPE = 'Carrier billing' THEN A.REVN_AMNT + DEBT_AMNT
			ELSE A.REVN_AMNT + FEE_AMNT
		END
	 )::DECIMAL(18,2) ),'')
     ,COALESCE(TO_CHAR(SUM(A.CHRG_VOLUME)::DECIMAL(19,2) ),'')

FROM  ${TGTVDB}.DAIL_CDR_SRC_SUM AS A
WHERE A.TELP_TYPE = 'P'  -- PREPAID
--AND A.SRC_TYPE NOT IN ('FILLFEE')
AND A.DAY_ID = DATE '${BUSINESSDATE}'
GROUP BY 1,2,3,4,5 ;
"`

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 8
fi
