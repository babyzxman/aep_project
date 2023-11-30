#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_D_CMPG_RD.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2023-05-25
# FILE_NAME		    : D_CMPG_RD_<YYYYMMDD>.txt.gpg
#-------------------------------------------------------------------------------------------------
##################################################################################################


############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ##########

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

TOTAL_ROWS=0

#PROGNAME=`basename $0`

Usage()
{
        echo "usage: ${PROGNAME} [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date] [Split Rows]"
}

if [ $# -ge 6 ];
then
        PROCESS_NAME=$1
        DB=$2
        TABLE_NAME=$3
        EXPORT_FILE=$4
        LOG_FILE_EXPORT=$5
        BUSINESSDATE=$6
        SplitRows=$7
else
        Usage
        return 9
fi

PathName=$(dirname "${EXPORT_FILE}")

LogTemp="${OutboundLogPath}/LOG_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/File_${PROCESS_NAME}.temp"



#LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
#LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"


Output_path="/gfs_landing1/OUTPUT/test"

rm -f ${LogTemp} ${FileTempA}



BD_MNTH=`date '+%Y%m%d' | cut -c5-6`
BD_YEAR=`date '+%Y%m%d' | cut -c1-4`
BD_DAY=`date '+%Y%m%d' | cut -c7-8`
YYYYMMDD=`echo ${BD_YEAR}${BD_MNTH}${BD_DAY}`
HH=`date "+%T"| cut -c1-2`
MM=`date "+%T"| cut -c4-5`
SS=`date "+%T"| cut -c7-8`
HHMMSS=`echo ${HH}${MM}${SS}`

DATE_DATE=`echo ${BUSINESSDATE}`



#### EXPORT file register_mmyyyy.txt #### 
FileName="D_CMPG_RD_${YYYYMMDD}.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${Output_path}/${FileName}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}D_CMPG_RD_${YYYYMMDD}.ctrl"
#iFullLogName="${Output_path}/D_CMPG_RD_<YYYYMMDD>.ctrl"


if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT=$(echo "
COMMIT;
");


#. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

#vsql -qtc "${SCRIPT}" >>  ${LOG_FILE_EXPORT}  2>&1


if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "

SELECT 
'REPORT_TYPE'
,'REDEEM_PERIOD'
,'REDEMP_DT'
,'ACCT_TYPE'
,'SBSCRPN_CLASS_TYPE'
,'PARTNER_NM'
,'REDEEM_TYPE'
,'CMPGN_NM'
,'DTAC_RWRD_SEGMENT'
,'ACTV_NSUBR'
,'REDEEMP_TXN';

--Data
-----------------------------------------
--DAU
-----------------------------------------
SELECT 'Campaign Name - DAU' AS REPORT_TYPE
,'DAU' as REDEEM_PERIOD
,'${DATE_DATE}'::Date as REDEMP_DT
,ACCT_TYPE
,SBSCRPN_CLASS_TYPE
,PARTNER_NM
,REDEEM_TYPE
,CMPGN_NM
,DTAC_RWRD_SEGMENT
,COUNT(DISTINCT SUBR_ID) AS ACTV_NSUBR
,SUM(REDEEMP_TXN) AS REDEEMP_TXN
FROM DTPVTA.CMPGN_SUBR_RWRD
WHERE REDEMP_DT = DATE'${DATE_DATE}'
AND REDEEMP_TXN > 0
GROUP BY 1,2,3,4,5,6,7,8,9
--ORDER BY 1,2,3,4,5,6,7,8,9;

UNION ALL

SELECT 'Campaign Type - DAU' AS REPORT_TYPE
,'DAU' as REDEEM_PERIOD
,'${DATE_DATE}'::Date as REDEMP_DT
,ACCT_TYPE
,SBSCRPN_CLASS_TYPE
,PARTNER_NM
,REDEEM_TYPE
,'' as CMPGN_NM
,DTAC_RWRD_SEGMENT
,COUNT(DISTINCT SUBR_ID) AS ACTV_NSUBR
,SUM(REDEEMP_TXN) AS REDEEMP_TXN
FROM DTPVTA.CMPGN_SUBR_RWRD
WHERE REDEMP_DT = DATE'${DATE_DATE}'
AND REDEEMP_TXN > 0
GROUP BY 1,2,3,4,5,6,7,8,9
--ORDER BY 1,2,3,4,5,6,7,8,9;

UNION ALL

SELECT 'Partner - DAU' AS REPORT_TYPE
,'DAU' as REDEEM_PERIOD
,'${DATE_DATE}'::Date as REDEMP_DT
,ACCT_TYPE
,SBSCRPN_CLASS_TYPE
,PARTNER_NM
,'' as REDEEM_TYPE
,'' as CMPGN_NM
,DTAC_RWRD_SEGMENT
,COUNT(DISTINCT SUBR_ID) AS ACTV_NSUBR
,SUM(REDEEMP_TXN) AS REDEEMP_TXN
FROM DTPVTA.CMPGN_SUBR_RWRD
WHERE REDEMP_DT = DATE'${DATE_DATE}'
AND REDEEMP_TXN > 0
GROUP BY 1,2,3,4,5,6,7,8,9
--ORDER BY 1,2,3,4,5,6,7,8,9;

UNION ALL

SELECT 'Total - DAU' AS REPORT_TYPE
,'DAU' as REDEEM_PERIOD
,'${DATE_DATE}'::Date as REDEMP_DT
,ACCT_TYPE
,SBSCRPN_CLASS_TYPE
,'' as PARTNER_NM
,'' as REDEEM_TYPE
,'' as CMPGN_NM
,DTAC_RWRD_SEGMENT
,COUNT(DISTINCT SUBR_ID) AS ACTV_NSUBR
,SUM(REDEEMP_TXN) AS REDEEMP_TXN
FROM DTPVTA.CMPGN_SUBR_RWRD
WHERE REDEMP_DT = DATE'${DATE_DATE}'
AND REDEEMP_TXN > 0
GROUP BY 1,2,3,4,5,6,7,8,9
--ORDER BY 1,2,3,4,5,6,7,8,9;

UNION ALL
-----------------------------------------
--MTD
-----------------------------------------
SELECT 'Campaign Name - MTD' AS REPORT_TYPE
,'MTD' as REDEEM_PERIOD
,'${DATE_DATE}'::Date as REDEMP_DT
,ACCT_TYPE
,SBSCRPN_CLASS_TYPE
,PARTNER_NM
,REDEEM_TYPE
,CMPGN_NM
,DTAC_RWRD_SEGMENT
,COUNT(DISTINCT SUBR_ID) AS ACTV_NSUBR
,SUM(REDEEMP_TXN) AS REDEEMP_TXN
FROM DTPVTA.CMPGN_SUBR_RWRD
WHERE REDEMP_DT BETWEEN TO_DATE(CONCAT(TO_CHAR(DATE'${DATE_DATE}','YYYY-MM'),'-01'),'YYYY-MM-DD')::DATE AND DATE'${DATE_DATE}'
AND REDEEMP_TXN > 0
GROUP BY 1,2,3,4,5,6,7,8,9
--ORDER BY 1,2,3,4,5,6,7,8,9;

UNION ALL

SELECT 'Campaign Type - MTD' AS REPORT_TYPE
,'MTD' as REDEEM_PERIOD
,'${DATE_DATE}'::Date as REDEMP_DT
,ACCT_TYPE
,SBSCRPN_CLASS_TYPE
,PARTNER_NM
,REDEEM_TYPE
,'' as CMPGN_NM
,DTAC_RWRD_SEGMENT
,COUNT(DISTINCT SUBR_ID) AS ACTV_NSUBR
,SUM(REDEEMP_TXN) AS REDEEMP_TXN
FROM DTPVTA.CMPGN_SUBR_RWRD
WHERE REDEMP_DT BETWEEN TO_DATE(CONCAT(TO_CHAR(DATE'${DATE_DATE}','YYYY-MM'),'-01'),'YYYY-MM-DD')::DATE AND DATE'${DATE_DATE}'
AND REDEEMP_TXN > 0
GROUP BY 1,2,3,4,5,6,7,8,9
--ORDER BY 1,2,3,4,5,6,7,8,9;

UNION ALL

SELECT 'Partner - MTD' AS REPORT_TYPE
,'MTD' as REDEEM_PERIOD
,'${DATE_DATE}'::Date as REDEMP_DT
,ACCT_TYPE
,SBSCRPN_CLASS_TYPE
,PARTNER_NM
,'' as REDEEM_TYPE
,'' as CMPGN_NM
,DTAC_RWRD_SEGMENT
,COUNT(DISTINCT SUBR_ID) AS ACTV_NSUBR
,SUM(REDEEMP_TXN) AS REDEEMP_TXN
FROM DTPVTA.CMPGN_SUBR_RWRD
WHERE REDEMP_DT BETWEEN TO_DATE(CONCAT(TO_CHAR(DATE'${DATE_DATE}','YYYY-MM'),'-01'),'YYYY-MM-DD')::DATE AND DATE'${DATE_DATE}'
AND REDEEMP_TXN > 0
GROUP BY 1,2,3,4,5,6,7,8,9
--ORDER BY 1,2,3,4,5,6,7,8,9;

UNION ALL

SELECT 'Total - MTD' AS REPORT_TYPE
,'MTD' as REDEEM_PERIOD
,'${DATE_DATE}'::Date as REDEMP_DT
,ACCT_TYPE
,SBSCRPN_CLASS_TYPE
,'' as PARTNER_NM
,'' as REDEEM_TYPE
,'' as CMPGN_NM
,DTAC_RWRD_SEGMENT
,COUNT(DISTINCT SUBR_ID) AS ACTV_NSUBR
,SUM(REDEEMP_TXN) AS REDEEMP_TXN
FROM DTPVTA.CMPGN_SUBR_RWRD
WHERE REDEMP_DT BETWEEN TO_DATE(CONCAT(TO_CHAR(DATE'${DATE_DATE}','YYYY-MM'),'-01'),'YYYY-MM-DD')::DATE AND DATE'${DATE_DATE}'
AND REDEEMP_TXN > 0
GROUP BY 1,2,3,4,5,6,7,8,9
--ORDER BY 1,2,3,4,5,6,7,8,9;

UNION ALL

-----------------------------------------
--YAU
-----------------------------------------

SELECT 'Campaign Name - YAU' AS REPORT_TYPE
,'YAU' as REDEEM_PERIOD
,'${DATE_DATE}'::Date as REDEMP_DT
,ACCT_TYPE
,SBSCRPN_CLASS_TYPE
,PARTNER_NM
,REDEEM_TYPE
,CMPGN_NM
,DTAC_RWRD_SEGMENT
,COUNT(DISTINCT SUBR_ID) AS ACTV_NSUBR
,SUM(REDEEMP_TXN) AS REDEEMP_TXN
FROM DTPVTA.CMPGN_SUBR_RWRD
WHERE REDEMP_DT BETWEEN TO_DATE(CONCAT(CONCAT(TO_CHAR(DATE'${DATE_DATE}','YYYY'),'-01'),'-01'),'YYYY-MM-DD')::DATE AND DATE'${DATE_DATE}'
AND REDEEMP_TXN > 0
GROUP BY 1,2,3,4,5,6,7,8,9
--ORDER BY 1,2,3,4,5,6,7,8,9;

UNION ALL

SELECT 'Campaign Type - YAU' AS REPORT_TYPE
,'YAU' as REDEEM_PERIOD
,'${DATE_DATE}'::Date as REDEMP_DT
,ACCT_TYPE
,SBSCRPN_CLASS_TYPE
,PARTNER_NM
,REDEEM_TYPE
,'' as CMPGN_NM
,DTAC_RWRD_SEGMENT
,COUNT(DISTINCT SUBR_ID) AS ACTV_NSUBR
,SUM(REDEEMP_TXN) AS REDEEMP_TXN
FROM DTPVTA.CMPGN_SUBR_RWRD
WHERE REDEMP_DT BETWEEN TO_DATE(CONCAT(CONCAT(TO_CHAR(DATE'${DATE_DATE}','YYYY'),'-01'),'-01'),'YYYY-MM-DD')::DATE AND DATE'${DATE_DATE}'
AND REDEEMP_TXN > 0
GROUP BY 1,2,3,4,5,6,7,8,9
--ORDER BY 1,2,3,4,5,6,7,8,9;

UNION ALL

SELECT 'Partner - YAU' AS REPORT_TYPE
,'YAU' as REDEEM_PERIOD
,'${DATE_DATE}'::Date as REDEMP_DT
,ACCT_TYPE
,SBSCRPN_CLASS_TYPE
,PARTNER_NM
,'' as REDEEM_TYPE
,'' as CMPGN_NM
,DTAC_RWRD_SEGMENT
,COUNT(DISTINCT SUBR_ID) AS ACTV_NSUBR
,SUM(REDEEMP_TXN) AS REDEEMP_TXN
FROM DTPVTA.CMPGN_SUBR_RWRD
WHERE REDEMP_DT BETWEEN TO_DATE(CONCAT(CONCAT(TO_CHAR(DATE'${DATE_DATE}','YYYY'),'-01'),'-01'),'YYYY-MM-DD')::DATE AND DATE'${DATE_DATE}'
AND REDEEMP_TXN > 0
GROUP BY 1,2,3,4,5,6,7,8,9

UNION ALL

SELECT 'Total - YAU' AS REPORT_TYPE
,'YAU' as REDEEM_PERIOD
,'${DATE_DATE}'::Date as REDEMP_DT
,ACCT_TYPE
,SBSCRPN_CLASS_TYPE
,'' as PARTNER_NM
,'' as REDEEM_TYPE
,'' as CMPGN_NM
,DTAC_RWRD_SEGMENT
,COUNT(DISTINCT SUBR_ID) AS ACTV_NSUBR
,SUM(REDEEMP_TXN) AS REDEEMP_TXN
FROM DTPVTA.CMPGN_SUBR_RWRD
WHERE REDEMP_DT BETWEEN TO_DATE(CONCAT(CONCAT(TO_CHAR(DATE'${DATE_DATE}','YYYY'),'-01'),'-01'),'YYYY-MM-DD')::DATE AND DATE'${DATE_DATE}'
AND REDEEMP_TXN > 0
GROUP BY 1,2,3,4,5,6,7,8,9
ORDER BY 1,2,3,4,5,6,7,8,9;
"`

rm -f ${FullFileName}

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
#-- Export File --#
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"



RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}
#TOTAL_ROWS_INSERT=${ACTIVITY_COUNT}
#iecho "RETURN CODE = ${RETURN_CODE}"
iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"



if [ ${TOTAL_ROWS} -gt 1 ]
then 
  #iecho "INF: Sending mail ..."
  # ======================================================== #
  # Send mail                                                #
  # ======================================================== #
  
      message_body=${OutboundLogPath}/Mail_content_${PROCESS_NAME}.html
    rm -f ${message_body}

# Create HTML for send e-mail
(
echo "<html>"
echo "<body>"
echo "Dear all,"
echo "<br/>"
echo "<p>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Please find attached Dtac Reward Redeem file.</p>"
echo ""
echo "<br/>"
echo "This email has been generated automatically from BI System. Please do not reply to this email. Any questions, please contact TechMDTACL2@TechMahindra.com."
echo "<br/>"
echo "<br/>"
echo "<p>Best Regards,<br/>"
echo "BI Data Management Team.<br/></p>"
echo ""
echo "</body>"
echo "</html>"
) > ${message_body}

echo ${message_body}
  
  #mail_to="VDPPBK03@dtac.co.th"
  #mail_cc="manthana.thongkam@dtac.co.th"
  #mail_bcc="paradee.leelasettakul@dtac.co.th"
  
  mail_to="Papinya_Yun@truecorp.co.th;Kanyarat_Jir@truecorp.co.th;Sarintip_Hav@truecorp.co.th;Arnas_Kri@truecorp.co.th;"
  #mail_to="papinya.yun@truedigital.com;Yuthasak.kit@truedigital.com;kanthanasith.sam@truedigital.com;"
  #mail_to="nathawoot.k@ppbk-it.com"
  mail_cc=""
  mail_bcc="nathawoot.k@ppbk-it.com;pornnapat.pannara@dtac.co.th;BIOperationSupportTeam@dtac.co.th;TechMDTACL2@TechMahindra.com;"
  mail_subj="Dtac Reward Redeem: as of ${DATE_DATE}"
 
  mutt -e "set content_type=text/html" -s "${mail_subj}" -c "${mail_cc}" -b "${mail_bcc}" -a "${FullFileName}" -- "${mail_to}" < ${message_body} 
  
fi




