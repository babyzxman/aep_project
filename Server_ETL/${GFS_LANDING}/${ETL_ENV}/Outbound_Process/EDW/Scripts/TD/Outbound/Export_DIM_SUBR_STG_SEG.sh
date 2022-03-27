#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_DIM_SUBR_STG_SEG_M
# AUTHOR       : SumetS.
# CREATED DATE : 2014-07-11
# USAGE        : Export_DIM_SUBR_STG_SEG.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
#-- CHANGED REVISION  :
#  2020-09-08     : Nattapon B. On Header remove system table migration to Vertica
#=================================================================================================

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

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc


#-- Variable --#
FullFileName=`echo "${EXPORT_FILE_NAME}"`
OutFilePath=`dirname ${EXPORT_FILE_NAME}`"/"
Year=`echo ${G_MNTH}|cut -b 1-4`
Mnth=`echo ${G_MNTH}|cut -b 5-6`
ExportFileName="${OutFilePath}Universal_Prepaid_${Mnth}${Year}.txt"
header_file="
    'No.'               ,
    'Segment Name'      ,
    'No. of  subscriber',
    'No. of Control Subscriber'"
# ======================================================== #
# Step 1 : Export File Control							   #
# Export Path Name: /PROD/EDW/OUTPUT/CMPGN/CRISIS/SEGMENT  #
# Export File Name: Universal_Prepaid_[MonthYear].txt      #
# ======================================================== #
ExpQry_CTRL=`echo "
   SELECT MSISDN
   FROM (
      SELECT  
      --CAST(AM.ACCS_METH_VAL AS VARCHAR(20))
      CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR.MSISDN) AS VARCHAR(20)) AS MSISDN
      ,ROW_NUMBER() OVER(PARTITION BY SEG.SUBR_ID ORDER BY SUBR.SBSCRPN_END_DT desc )  AS ROW_NUMB
   	FROM ${TGTVDB}.DIM_SUBR_STG_SEG SEG
   	LEFT JOIN ${TGTVDB}.SBSCRPN_LOGIC AS SUBR 
   		ON SEG.SUBR_ID = SUBR.SUBR_ID      
   	--LEFT JOIN ${TXVDB}.ACCS_METH_SBSCRPN_HIST AS AMSH 
   	--	ON	SUBR.CURR_SBSCRPN_ID = AMSH.SBSCRPN_ID   
   	--LEFT JOIN ${TXVDB}.ACCS_METH AS AM 
   	--	ON	AMSH.ACCS_METH_ID = AM.ACCS_METH_ID 
      WHERE STG_SEG_MNTH_ID =${G_MNTH} AND ACCT_TYPE_CD = '0' AND CTRL_FLG = 'Y'
   -- QUALIFY	ROW_NUMBER() OVER(PARTITION BY SEG.SUBR_ID ORDER BY SUBR.SBSCRPN_END_DT desc )  = 1
      ) T
   WHERE T.ROW_NUMB=1
   ;
"`

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry_CTRL}" -ef "${ExportFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

if ! [ -s ${ExportFileName} ]
then
   iecho "ERR: File size 0 byte" | tee -a ${LOGFILE}
   return 9
fi

  iecho "INF: ExportFile :"| tee -a ${LOGFILE}
  iecho "       1. ${ExportFileName}" | tee -a ${LOGFILE}

# ======================================================== #
# Step 2 : Export for Sendmail 							   #
# ======================================================== #
 
ExpQry=`echo "
SELECT to_char(STG_SEG_START_DT::DATE,'DDBMMMBYYYY')||'' AS ''
FROM ${TGTVDB}.DIM_SUBR_STG_SEG
WHERE STG_SEG_MNTH_ID = ${G_MNTH}  AND ACCT_TYPE_CD = '0' LIMIT 1;

--Header
SELECT ${header_file};

--Data
SELECT COALESCE(CAST(ROW_NUMBER() OVER(ORDER BY STG_SEG_NM) AS VARCHAR(255)),'')|| '|' ||
       COALESCE(CAST(STG_SEG_NM AS VARCHAR(50)),'')|| '|' ||
       COALESCE(to_char(COUNT(*)::INTEGER,'FM999,999,999'),'')|| '|' ||
       COALESCE(to_char(SUM(CASE WHEN CTRL_FLG = 'Y' THEN 1 ELSE 0 END)::INTEGER,'FM999,999,999'),'') AS ''
FROM ${TGTVDB}.DIM_SUBR_STG_SEG
WHERE STG_SEG_MNTH_ID = ${G_MNTH} AND ACCT_TYPE_CD = '0'
GROUP BY STG_SEG_NM
ORDER BY STG_SEG_NM;

SELECT 
' '|| '|' ||'Grand Total' || '|' ||
       COALESCE(to_char(COUNT(*)::INTEGER,'FM999,999,999'),'')|| '|' ||
       COALESCE(to_char(SUM(CASE WHEN CTRL_FLG = 'Y' THEN 1 ELSE 0 END)::INTEGER,'FM999,999,999'),'') AS ''
       FROM ${TGTVDB}.DIM_SUBR_STG_SEG
WHERE STG_SEG_MNTH_ID = ${G_MNTH}  AND ACCT_TYPE_CD = '0';



"`



# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

if ! [ -s ${FullFileName} ]
then
   iecho "ERR: File size 0 byte" | tee -a ${LOGFILE}
   return 9
fi

#================ Email =====================
SUBJECT_MAIL="CMP Prepaid Segmentation Readiness"
HTML=""

STG_SEG_START_DATE="$(awk -F'|' '(NR==1){print $1}' ${FullFileName})"
MaxCol="$(awk -F'|' '(NR==2){print NF}' ${FullFileName})"
MaxRow="$(awk -F'|' 'END{print NR}' ${FullFileName})"

idxRow=2 #---Ignore the fist line
# tail +2 ${FullFileName} | while read xLine #---Ignore the fist line
#EDIT BY G-ABLE TEAM Change tail +2 to awk 'NR>1'
awk 'NR>1' ${FullFileName} | while read xLine #---Ignore the fist line
do
   #--- fomat for header as first row
   if [ ${idxRow} -eq 2 ] #---Ignore the fist line
   then
      HTML="$(cat << EOF
Content-type:text/html
<HTML>
<BODY><font face=Tahoma size=2>
<P>This email is generated by automatic job.</P>
<TABLE BORDER=3 BORDERCOLOR='BLACK'><font face=Tahoma size=2>
<TR bgcolor='#FF9900'>
EOF)"
   else
      HTML="${HTML}<TR>"
   fi

   #----- detail
   idxCol=1
   while [[ ${idxCol} -le ${MaxCol} ]]
   do
      DATA="$(echo "${xLine}" | awk -F'|' '{print $vCol}' vCol=${idxCol})"
      HTML="${HTML}<TD>${DATA}</TD>"
      let "idxCol=idxCol+1"
   done

   #----- footer
   if [ ${idxRow} -eq ${MaxRow} ]
   then
      HTML="${HTML}</TR></font></TABLE>
<P>Segment start date [${STG_SEG_START_DATE}]</P>
<P>If you have any question please contact DM-Operation team for investigate the problem. Not reply to this email address.</P>
<P>Best Regards,<BR>
Business Intelligent</P>
</font>
</BODY>
</HTML>
"
   else
      HTML="${HTML}</TR>
"
   fi

   let "idxRow=idxRow+1"
done

# Command by G-Able change solution to mutt command
# 2021-03-17
#----- Send mail
# (
#    echo "To: ${MAIL_CMP_STG_SEG}"
#    echo "MIME-Version: 1.0"
#    echo "Content-Type: multipart/mixed;"
#    echo ' boundary="PAA08673.1018277622/server.domain.com"'
#    echo "Subject: ${SUBJECT_MAIL}"
#    echo ""
#    echo "This is a MIME-encapsulated message"
#    echo ""
#    echo "--PAA08673.1018277622/server.domain.com"
#    echo "${HTML}"   
#    echo "--PAA08673.1018277622/server.domain.com"
   
# ) | /usr/lib/sendmail -t

# Change by G-Able
# sendmail to complicated setup on AEP
# 2021-03-17
mutt -e "set content_type=text/html" -s "${SUBJECT_MAIL}" "${HTML}" -c ${MAIL_CMP_STG_SEG} < /dev/null


# ======================================================== #
# Step 3 : Delete File Control							    #
# Export Path Name: /PROD/EDW/OUTPUT/CMPGN/CRISIS/SEGEMENT	#
# Export File Name: Universal_Prepaid_[MonthYear].txt     #
# ======================================================== #
var_mnth=$((10#$Mnth - 3))
if [ $var_mnth -le 0 ] ; then
    var_mnth=$((12+$var_mnth))
    var_year=$((`date +%Y` - 1))
else
    var_year=`date +%Y`
fi

if [ $var_mnth -lt 10 ]  ; then
    var_mnth="0$var_mnth"
fi

ExMnth="${var_mnth}${var_year}"
RMFileName="${OutFilePath}Universal_Prepaid_${ExMnth}.txt"
iecho "INF: RemoveFile : ${RMFileName} "
rm -f  ${RMFileName}
