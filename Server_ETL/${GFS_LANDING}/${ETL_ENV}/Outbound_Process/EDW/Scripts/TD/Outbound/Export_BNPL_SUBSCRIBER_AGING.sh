#!/bin/ksh
##################################################################################################
#
# DESCRIPTION             : Export_BNPL_SUBSCRIBER_AGING.sh
# AUTHOR                  : Sunisa N.
# CREATED DATE            : 2022-05-06
# USAGE                   : 
# @WAIT_PROCESS_NAME      : 
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#          
##################################################################################################

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

#-- Get Group Mail --#
. ${TDENV}/EDW/CONF/TD/Group_User.cfg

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

ACTIVITY_COUNT=0

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

Output_path=$(dirname "${EXPORT_FILE_NAME}")
Output_file="${EXPORT_FILE_NAME}"
FullFileName="${EXPORT_FILE_NAME}"

ExpQry=`echo "
SELECT	
       'Reference Number'||','||
       'Subscriber Name'||','||
       'ID NUMB'||','||
       'Contract Number'||','||
       'Indue'||','||
       '(1-30) Days'||','||	
       '(31-60) Days'||','||
       '(61-90) Days'||','||
       '(91-120) Days'||','||
       '(121-150) Days'||','||
       '(151-180) Days'||','||
       '(181-210) Days'||','||
       '(211-240) Days'||','||
       '(241-270) Days'||','||
       '(271-300) Days'||','||
       '(301-330) Days'||','||
       '(331-365) Days'||','||
       '> 365 Days'
;	

SELECT
       COALESCE(REFERENCE_NUMBER,'')||','||
       COALESCE(SUBSCRIBER_NAME,'')||','||
       '\"=\"\"'||COALESCE(ID_NUMB,'')||'\"\"\"'||','||
       COALESCE(CONTRACT_NUMBER,'')||','||
       '\"'||COALESCE(TRIM(TO_CHAR(IN_DUE, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(OVERDUE_1, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(OVERDUE_31, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(OVERDUE_61, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(OVERDUE_91, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(OVERDUE_121, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(OVERDUE_151, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(OVERDUE_181, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(OVERDUE_211, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(OVERDUE_241, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(OVERDUE_271, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(OVERDUE_301, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(OVERDUE_331, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(OVERDUE_365, '999G999G990D90')),'')||'\"'
FROM
( 
SELECT
      B.ELIGIBLE_BATCH_NUM  AS REFERENCE_NUMBER
     ,TRIM(TRIM(IFNULL(DTPVTB.SECUREACCESS('Unicode', B.CUST_FIRST_NM),''))||' '||
           TRIM(IFNULL(DTPVTB.SECUREACCESS('Unicode', B.CUST_LAST_NM),''))) AS SUBSCRIBER_NAME
     ,DTPVTB.SECUREACCESS('AlphaNumeric',B.CUST_IDFCN_NUM) AS ID_NUMB
     ,B.SALE_ORDER_ID AS CONTRACT_NUMBER 
     ,SUM(A.IN_DUE::DEC(38,2)) AS IN_DUE
     ,SUM(A.OVERDUE_1::DEC(38,2)) AS OVERDUE_1
     ,SUM(A.OVERDUE_31::DEC(38,2)) AS OVERDUE_31
     ,SUM(A.OVERDUE_61::DEC(38,2)) AS OVERDUE_61
     ,SUM(A.OVERDUE_91::DEC(38,2)) AS OVERDUE_91
     ,SUM(A.OVERDUE_121::DEC(38,2)) AS OVERDUE_121
     ,SUM(A.OVERDUE_151::DEC(38,2)) AS OVERDUE_151
     ,SUM(A.OVERDUE_181::DEC(38,2)) AS OVERDUE_181
     ,SUM(A.OVERDUE_211::DEC(38,2)) AS OVERDUE_211
     ,SUM(A.OVERDUE_241::DEC(38,2)) AS OVERDUE_241
     ,SUM(A.OVERDUE_271::DEC(38,2)) AS OVERDUE_271
     ,SUM(A.OVERDUE_301::DEC(38,2)) AS OVERDUE_301
     ,SUM(A.OVERDUE_331::DEC(38,2)) AS OVERDUE_331
     ,SUM(A.OVERDUE_365::DEC(38,2)) AS OVERDUE_365
FROM  DTPVTA_OPR.SNP_AGING_BNPL_DETL AS A
INNER JOIN DTPVTA.DIM_BNPL_ELIGIBLE_LIST AS B
ON    A.CUST_NUMB = B.ACCT_ID        
AND   A.MSISDN = B.MSISDN
AND   A.BILL_CYCLE_ID BETWEEN B.ELIGIBLE_FIRST_BILL_INSTC  AND B.ELIGIBLE_LAST_BILL_INSTC
WHERE 1=1
AND   A.MNTH_ID = TO_CHAR(DATE '${BUSINESSDATE}','YYYYMM')::INT
--AND   B.ELIGIBLE_SEND_UOB_FLG = 'Y'
AND   B.UOB_APPROVE_FLG = 'Y'
GROUP BY 1,2,3,4
) AS AGING
ORDER BY REFERENCE_NUMBER,CONTRACT_NUMBER
;
"`

# ======================================================== #
# Call FastExport Mode for Export data from vertica table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${Output_file}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9;
fi

# ======================================================== #
# Convert UTF                                              #
# ======================================================== #
#new_file=${Output_file}.new
#iconv -f iso-8859-11 -t UTF-8 ${Output_file} > ${new_file}  
#mv ${new_file} ${Output_file}

# ======================================================== #
# Send mail                                                #
# ======================================================== #
mail_to="wiruhn.kupruchiwong@dtac.co.th; nittcha@dtac.co.th; worachatr.Chavalitporn@dtac.co.th; phuttact@dtac.co.th"
mail_subj="UOB – Subscriber Aging Report as of ${BUSINESSDATE}"
mutt -s "${mail_subj}" "${mail_to}" -a ${Output_file} -b "wison.thongmun@dtac.co.th; vdsunisa@dtac.co.th" <  /dev/null

RETURN_CODE=$?
iecho  "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
if [ "${RETURN_CODE}" -ne "0" ]
then
  iecho  "ERR: Send Mail FAIL" | tee -a ${LOGFILE}
  return 9
else
  iecho  "INF: Send Mail OK" | tee -a ${LOGFILE}
  rm -f ${MSG_MAIL}
fi
iecho  "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
