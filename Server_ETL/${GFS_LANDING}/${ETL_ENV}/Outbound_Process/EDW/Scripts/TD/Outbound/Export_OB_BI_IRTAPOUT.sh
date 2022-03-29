#!/bin/ksh  
#----------------------------------------------------------------------------------------------------
#-- SCRIPT NAME : Export_OB_BI_IRTAPOUT.sql
#-- DESCRIPTION : 
#-- AUTHOR        :  Piyanat K.
#-- CREATED DATE: 2017-09-13
#-- USAGE    
#--           ${TGTVDB} : PDUVREDW
#--
#--OUTPUT 
#--           YYYYMMDDHHMISS_BI_IRTAPOUT.txt
#----------------------------------------------------------------------------------------------------
#-- CHANGED REVISION  : 
#--  2018-11-19		Kosin Y.	: SD322519 GFA-RA changing field in IR � TapOut
#--  2019-04-09	    Kosin Y.	: SR322436 modify program without �CAST� at summary of charge amount field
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
 SCRIPT=`echo "

-- .SET ERRORLEVEL 3807 SEVERITY 0;
	DROP TABLE IF EXISTS  ${STGDB}.TMP_OB_IRTAPOUT;
-- .SET ERRORLEVEL 3807 SEVERITY 8; 

CREATE TABLE ${STGDB}.TMP_OB_IRTAPOUT  AS 
(
  SELECT
      '20'                                   AS COMP_CD      ,
      TO_CHAR(A.STRT_CALL_DTTM , 'YYYYMMDD') AS DAY_ID       ,
      'PRE'                                  AS TELP_TYPE    ,
      COALESCE(A.OPTR_CODE, '')              AS OPTR_CODE    ,
      COALESCE(A.CNTY_CODE, '')              AS CNTY_CODE    ,
      COALESCE(A.SERVICE_TYPE , '')          AS SERVICE_TYPE ,
      COUNT(*)                               AS NCALL        ,
      SUM
          (
              CASE
                  WHEN A.CHRG_ITEM IN ('E', 'D')
                      THEN CAST(A.ACTL_UNIT AS DECIMAL(18, 2))
                      ELSE 0.00
              END
          )
      AS ACTL_DURN ,
      SUM
          (
              CASE
                  WHEN A.CHRG_ITEM IN ('E', 'D')
                      THEN CAST(A.CHRG_UNIT AS DECIMAL(18, 2))
                      ELSE 0.00
              END
          )
      AS CHRG_DURN ,
      SUM
          (
              CASE
                  WHEN A.CHRG_ITEM = 'X'
                      THEN CAST(A.ACTL_UNIT AS DECIMAL(18, 2))
                      ELSE 0.00
              END
          )
      AS ACTL_VOLM ,
      SUM
          (
              CASE
                  WHEN A.CHRG_ITEM = 'X'
                      THEN CAST(A.CHRG_UNIT AS DECIMAL(18, 2))
                      ELSE 0.00
              END
          )
                          AS CHRG_VOLM ,
      SUM(A.CHRG_AMNT)    AS CHRG_AMNT ,
      SUM(A.TAP_SDR_COST) AS TAP_SDR_COST
  FROM
      ${DB_ODS}.DWO_PRM_TAP_DATA_RECORD A
  WHERE
      A.FILE_DATE            = DATE '${BUSINESSDATE}' + 1
      AND A.TAP_FILE_NAME LIKE 'CDTHA%'
  GROUP BY
       TO_CHAR(A.STRT_CALL_DTTM , 'YYYYMMDD'),
      A.OPTR_CODE     ,
      A.CNTY_CODE     ,
      A.SERVICE_TYPE
)   ;
 
"`

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
    return 9
fi
 

CURR_DATE=$(date '+%Y%m%d%H%M%S')
CURR_TIME=$(date '+%H%M%S')

EXPORT_FILE_NAME=`echo  "${FullFileName}" |  sed s/235959/${CURR_TIME}/`
FullFileName=${EXPORT_FILE_NAME}

#--Header--
#--Company code ,Business date ,Operator Code  ,Country Code ,Service Type ,Sum of no. CDR ,Sum of actual duration ,Sum of charge duration ,Sum of Actual Volume ,Sum of charge volume ,Sum of charge amount ,Sum of charge amount SDR

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
ExpQry=`echo " 

SELECT
     COALESCE(TO_CHAR(A.COMP_CD),'')
     ,COALESCE(A.DAY_ID || '','')
     ,COALESCE(TO_CHAR(A.TELP_TYPE),'')
     ,COALESCE(TO_CHAR(A.OPTR_CODE),'')
     ,COALESCE(TO_CHAR(A.CNTY_CODE),'')
     ,COALESCE(TO_CHAR(A.SERVICE_TYPE),'')
     ,COALESCE(TO_CHAR(A.NCALL::DECIMAL(18,0) ),'')
     ,COALESCE(TO_CHAR(ACTL_DURN::DECIMAL(18,2)),'')
     ,COALESCE(TO_CHAR(CHRG_DURN::DECIMAL(18,2)),'')
     ,COALESCE(TO_CHAR(ACTL_VOLM::DECIMAL(18,2)),'')
     ,COALESCE(TO_CHAR(CHRG_VOLM::DECIMAL(18,2)),'')
     ,COALESCE(TO_CHAR(CHRG_AMNT::DECIMAL(18,2)),'')
     ,COALESCE(TO_CHAR(TAP_SDR_COST::DECIMAL(18,2)),'')
  
FROM  ${STGDB}.TMP_OB_IRTAPOUT  AS A;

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
