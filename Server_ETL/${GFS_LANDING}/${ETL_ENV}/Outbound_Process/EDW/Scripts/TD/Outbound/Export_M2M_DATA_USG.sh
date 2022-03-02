#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : Run Outbound for Q99682 - Tools for monitor IoT SIMs
# AUTHOR           : Khachornpop W.
# CREATED DATE     : 2016-09-29
##################################################################################################
# CHANGED REVISION
##################################################################################################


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
# Query for get data from database							      										 #
# ======================================================================== #
SCRIPT="
CREATE LOCAL TEMP TABLE VOL_FCT ON COMMIT PRESERVE ROWS  AS  (
	SELECT FCT_USG.DT
    , FCT_USG.SUBR_ID
    --, FCT_USG.SUBR_TYPE
    , SUM(FCT_USG.SUM_OF_ACTL_VOL) AS ACTL_USG_DATA
    , SUM(FCT_USG.SUM_OF_CHRG_VOL) AS CHRG_USG_DATA
    FROM ${OLPDB}.FCT_USG_DAIL FCT_USG
    INNER JOIN ${TGTVDB}.DIM_CALL_TYPE DCT
    ON FCT_USG.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID
    AND DCT.CALL_NATION = 'Domestic'
    AND DCT.CALL_TYPE_AREA IN ('Basic call types', 'Application call types', 'Other call types')
    AND DCT.CALL_TYPE_CAT IN ('Non-voice', 'etc.')
    AND DCT.CALL_TYPE_GRP = 'DATA'
    WHERE FCT_USG.DT BETWEEN ADD_MONTHS(DATE'${BUSINESSDATE}',-1) AND DATE'${BUSINESSDATE}'
    GROUP BY 1,2
)  
;
 
-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

CREATE LOCAL TEMP TABLE VOL_PROFILE ON COMMIT PRESERVE ROWS  AS  (
    SELECT ACCOUNT_POP.ACCT_ID
    ,ACCOUNT_POP.BILL_DAY
    ,SUBR_PROFL.CURR_SBSCRPN_ID
    ,SUBR_PROFL.SUBR_ID
    ,SUBR_PROFL.MSISDN
    ,ORG_DEMO.ORG_GRP_CD AS ORG_GRP_CD
    FROM ${TODSDB}.SNP_ACCOUNT_POP ACCOUNT_POP
    INNER JOIN ${OLPDB}.SNP_DAIL_SUBR_PROFL SUBR_PROFL
    	ON ACCOUNT_POP.ACCT_ID = SUBR_PROFL.ACCT_ID
    LEFT JOIN ${TODSDB}.CURR_CUSTOMER CUSTOMER
        ON SUBR_PROFL.PARTY_ID = CUSTOMER.PARTY_ID

    LEFT JOIN ${TODSDB}.DIM_ORG_DEMO ORG_DEMO
        ON CUSTOMER.ORG_PARTY_ID = ORG_DEMO.ORG_PARTY_ID

    WHERE ACCOUNT_POP.DAY_ID = DATE'${BUSINESSDATE}'
    AND ACCOUNT_POP.COMP_CD ='20'
    --AND SUBR_PROFL.ACCT_TYPE_CD = '1' /* Postpaid */
    AND SUBR_PROFL.CCB_STAT_CD IN ('A','S','O') /* A = Active, S = Suspend, O = Switch Off */
    AND SUBR_PROFL.ACCT_CLASS_CD  = 'C' /* Corporate */
    AND SUBR_PROFL.DT = DATE'${BUSINESSDATE}'
)  
;
 
-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

CREATE LOCAL TEMP TABLE VOL_OUTBOUND ON COMMIT PRESERVE ROWS  AS  (
    SELECT VOL_FCT.DT
    ,VOL_FCT.SUBR_ID
    ,VOL_FCT.ACTL_USG_DATA
    ,VOL_FCT.CHRG_USG_DATA
    ,VOL_PROFILE.ACCT_ID
    ,VOL_PROFILE.BILL_DAY
    ,VOL_PROFILE.ORG_GRP_CD
    ,VOL_PROFILE.MSISDN
    ,EXTRACT(DAY FROM DATE'${BUSINESSDATE}') AS RUN_DAY
    ,CASE --WHEN RUN_DAY = BILL_DAY
    	  --	THEN CASE WHEN VOL_FCT.DT BETWEEN ADD_MONTHS(DATE'${BUSINESSDATE}',-1)+1 AND DATE'${BUSINESSDATE}' THEN '1-PASS' ELSE '1-FAIL' end
          -- WHEN RUN_DAY <= BILL_DAY
          WHEN EXTRACT(DAY FROM DATE'${BUSINESSDATE}') <= BILL_DAY
          	THEN CASE WHEN VOL_FCT.DT BETWEEN ADD_MONTHS(DATE'${BUSINESSDATE}'- EXTRACT(DAY FROM DATE'${BUSINESSDATE}'),-1)+BILL_DAY +1 AND DATE'${BUSINESSDATE}' THEN 'PASS' ELSE 'FAIL' end
          -- WHEN RUN_DAY > BILL_DAY
          WHEN EXTRACT(DAY FROM DATE'${BUSINESSDATE}') > BILL_DAY
          	THEN CASE WHEN VOL_FCT.DT BETWEEN ADD_MONTHS(DATE'${BUSINESSDATE}'- EXTRACT(DAY FROM DATE'${BUSINESSDATE}'),0)+BILL_DAY +1 AND DATE'${BUSINESSDATE}' THEN 'PASS' ELSE 'FAIL' end
    END AS CAL_FLAG
    FROM VOL_FCT
    INNER JOIN VOL_PROFILE
    ON VOL_FCT.SUBR_ID  = VOL_PROFILE.SUBR_ID
) 
;
 
-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

-- .SET ERRORLEVEL 3807 SEVERITY 0;
DROP TABLE IF EXISTS  ${STGDB}.VOL_OB_M2M_SIM_TOOL;
-- .SET ERRORLEVEL 3807 SEVERITY 8;

CREATE TABLE ${STGDB}.VOL_OB_M2M_SIM_TOOL AS SELECT *  FROM VOL_OUTBOUND;
"

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


# ================================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/OUTBOUND/M2M_SIM_TOOL/DataUsage/                            #
# Export File Name: M2MDataUsage_yyyymmdd.txt                                 #
# ================================================================================== #
YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
YYYYMM="${YYYY}${MM}"

EXPORT_FILE_NAME=${PathName}M2MDataUsage_${YYYYMM}${DD}.txt
FullFileName=${EXPORT_FILE_NAME}
EXPORT_SYNCFILE_NAME=${PathName}M2MDataUsage_${YYYYMM}${DD}.sync


ExpQry="
    SELECT COALESCE(CAST(ACCT_ID AS VARCHAR(30)),'')
    , COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',MSISDN) AS VARCHAR(30)),'')
    , COALESCE(CAST(ORG_GRP_CD AS VARCHAR(30)),'')
    , COALESCE(CAST(BILL_DAY AS VARCHAR(30)),'')
    , COALESCE(CAST(SUM(ACTL_USG_DATA) AS VARCHAR(30)),'')
    , COALESCE(CAST(SUM(CHRG_USG_DATA) AS VARCHAR(30)),'')
    , '${YYYYMM}${DD}'
    FROM ${STGDB}.VOL_OB_M2M_SIM_TOOL
    WHERE CAL_FLAG = 'PASS'
    GROUP BY ACCT_ID,MSISDN,ORG_GRP_CD,BILL_DAY;
"

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi


echo "M2MDataUsage_${YYYYMM}${DD}.txt|${ACTIVITY_COUNT}" > ${EXPORT_SYNCFILE_NAME}
