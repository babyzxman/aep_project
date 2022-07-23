#!/bin/ksh
##################################################################################################
#
# DESCRIPTION             : Export_BNPL_POSTPAID_REVENUE.sh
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
Output_name=$(basename "${EXPORT_FILE_NAME}")
Output_file="${EXPORT_FILE_NAME}"
Output_file_detail="${Output_path}/$(echo "${Output_name}"|cut -d'.' -f1)_detail.$(echo "${Output_name}"|cut -d'.' -f2)"
FullFileName="${EXPORT_FILE_NAME} ${Output_file_detail}"

ExpQry=`echo "
SELECT	
       'Invoice Month'||','||
       ''||','||
       ''||','||
       'Total'||','||
       'Cycle 1'||','||
       'Cycle 2'||','||
       'Cycle 3'||','||
       'Cycle 4'||','||
       'Cycle 5'||','||
       'Cycle 6'||','||
       'Cycle 7'
;	

SELECT
       COALESCE(CAST(INV_MNTH AS VARCHAR(10)),'')||','||
       COALESCE(CALL_TYPE_GRP,'')||','||
       COALESCE(USG_SRVC_PROD_NM,'')||','||
       '\"'||COALESCE(TRIM(TO_CHAR(TOTAL, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CYCLE_1, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CYCLE_2, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CYCLE_3, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CYCLE_4, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CYCLE_5, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CYCLE_6, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CYCLE_7, '999G999G990D90')),'')||'\"'
FROM
(
SELECT
       A.INV_MNTH
      ,A.CALL_TYPE_GRP
      ,CASE WHEN A.BNPL_COLOR IS NOT NULL 
            THEN CASE WHEN B.UOB_APPROVE_FLG = 'Y' 
                      THEN 'Device Buy Now Pay Later - '||A.BNPL_COLOR||' UOB'
                      ELSE 'Device Buy Now Pay Later - '||A.BNPL_COLOR
                 END
            ELSE 'Unknown'
       END AS USG_SRVC_PROD_NM
      ,SUM(A.CHRG_AMNT) AS TOTAL
      ,SUM(CASE WHEN A.BILL_CYC_ID = 1 THEN A.CHRG_AMNT ELSE 0.00 END) AS CYCLE_1
      ,SUM(CASE WHEN A.BILL_CYC_ID = 2 THEN A.CHRG_AMNT ELSE 0.00 END) AS CYCLE_2
      ,SUM(CASE WHEN A.BILL_CYC_ID = 3 THEN A.CHRG_AMNT ELSE 0.00 END) AS CYCLE_3
      ,SUM(CASE WHEN A.BILL_CYC_ID = 4 THEN A.CHRG_AMNT ELSE 0.00 END) AS CYCLE_4
      ,SUM(CASE WHEN A.BILL_CYC_ID = 5 THEN A.CHRG_AMNT ELSE 0.00 END) AS CYCLE_5
      ,SUM(CASE WHEN A.BILL_CYC_ID = 6 THEN A.CHRG_AMNT ELSE 0.00 END) AS CYCLE_6
      ,SUM(CASE WHEN A.BILL_CYC_ID = 7 THEN A.CHRG_AMNT ELSE 0.00 END) AS CYCLE_7
FROM  DTPVTA.MNTH_BILL_BNPL_DETL AS A
LEFT  JOIN DTPVTA.DIM_BNPL_ELIGIBLE_LIST AS B
ON    A.SBSCRPN_ID = B.SBSCRPN_ID
AND   A.BILL_DAY_INSTC_ID BETWEEN B.ELIGIBLE_FIRST_BILL_INSTC AND B.ELIGIBLE_LAST_BILL_INSTC
WHERE A.INV_MNTH BETWEEN TO_CHAR(ADD_MONTHS(DATE '${BUSINESSDATE}',-1),'YYYYMM')::INT AND TO_CHAR(DATE '${BUSINESSDATE}','YYYYMM')::INT
GROUP BY 1,2,3
) AS REVN
ORDER BY INV_MNTH,USG_SRVC_PROD_NM;
"`

ExpQryDetail=`echo "
SELECT
       'Customer Number'||','||
       'Subscriber Number'||','||
       ''||','||
       ''||','||
       'Total'||','||
       'Cycle 1'||','||
       'Cycle 2'||','||
       'Cycle 3'||','||
       'Cycle 4'||','||
       'Cycle 5'||','||
       'Cycle 6'||','||
       'Cycle 7'
;

SELECT
       COALESCE(TRIM(CAST(ACCT_ID AS VARCHAR(10))),'')||','||
       '\"=\"\"'||COALESCE(TRIM(CAST(MSISDN AS VARCHAR(20))),'')||'\"\"\"'||','||
       COALESCE(CALL_TYPE_GRP,'')||','||
       COALESCE(USG_SRVC_PROD_NM,'')||','||
       '\"'||COALESCE(TRIM(TO_CHAR(TOTAL, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CYCLE_1, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CYCLE_2, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CYCLE_3, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CYCLE_4, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CYCLE_5, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CYCLE_6, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CYCLE_7, '999G999G990D90')),'')||'\"'
FROM
(
SELECT
       A.ACCT_ID 
      ,DTPVTB.SECUREACCESS('AlphaNumeric',A.MSISDN) AS MSISDN
      ,A.CALL_TYPE_GRP 
      ,CASE WHEN A.BNPL_COLOR IS NOT NULL 
            THEN CASE WHEN B.UOB_APPROVE_FLG = 'Y' THEN 'Device Buy Now Pay Later - '||A.BNPL_COLOR||' UOB'
                      ELSE 'Device Buy Now Pay Later - '||A.BNPL_COLOR
                 END
            ELSE 'Unknown'
       END AS USG_SRVC_PROD_NM 
      ,SUM(A.CHRG_AMNT) AS TOTAL
      ,SUM(CASE WHEN A.BILL_CYC_ID = 1 THEN A.CHRG_AMNT ELSE 0.00 END) AS CYCLE_1
      ,SUM(CASE WHEN A.BILL_CYC_ID = 2 THEN A.CHRG_AMNT ELSE 0.00 END) AS CYCLE_2
      ,SUM(CASE WHEN A.BILL_CYC_ID = 3 THEN A.CHRG_AMNT ELSE 0.00 END) AS CYCLE_3
      ,SUM(CASE WHEN A.BILL_CYC_ID = 4 THEN A.CHRG_AMNT ELSE 0.00 END) AS CYCLE_4
      ,SUM(CASE WHEN A.BILL_CYC_ID = 5 THEN A.CHRG_AMNT ELSE 0.00 END) AS CYCLE_5
      ,SUM(CASE WHEN A.BILL_CYC_ID = 6 THEN A.CHRG_AMNT ELSE 0.00 END) AS CYCLE_6
      ,SUM(CASE WHEN A.BILL_CYC_ID = 7 THEN A.CHRG_AMNT ELSE 0.00 END) AS CYCLE_7
FROM  DTPVTA.MNTH_BILL_BNPL_DETL AS A
LEFT  JOIN DTPVTA.DIM_BNPL_ELIGIBLE_LIST AS B
ON    A.SBSCRPN_ID = B.SBSCRPN_ID
AND   A.BILL_DAY_INSTC_ID BETWEEN B.ELIGIBLE_FIRST_BILL_INSTC AND B.ELIGIBLE_LAST_BILL_INSTC
WHERE A.INV_MNTH = TO_CHAR(DATE '${BUSINESSDATE}','YYYYMM')::INT
GROUP BY 1,2,3,4
) REVN
ORDER BY USG_SRVC_PROD_NM,ACCT_ID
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
# Call FastExport Mode for Export data from vertica table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQryDetail}" -ef "${Output_file_detail}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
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
mail_to="Kosin Yodped <kosin.yodped@dtac.co.th>"
mail_subj="BNPL – Postpaid Revenue (018) Report as of ${BUSINESSDATE}"
mutt -s "${mail_subj}" "${mail_to}" -a ${Output_file} -a ${Output_file_detail} -c "vdsunisa@dtac.co.th"<  /dev/null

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
