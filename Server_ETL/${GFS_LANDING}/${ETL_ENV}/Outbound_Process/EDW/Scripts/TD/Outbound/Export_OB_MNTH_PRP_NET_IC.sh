#!/bin/ksh
##################################################################################################
#
# DESCRIPTION  : Generate Output File For Process OB_MNTH_NET_IC
# AUTHOR       : SumetS.
# CREATED DATE : 2012-02-16
# USAGE        : Export_OB_MNTH_NET_IC.sh [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date]"
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# Thanapol P.  : 2017-04-05 : change path of output
# 
##################################################################################################

############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ##########
##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc


TOTAL_ROWS=0

Usage()
{
	echo "usage: ${PROGNAME} [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date]"
}


if [ $# -eq 6 ];
then
	PROCESS_NAME=$1
	DB=$2
	TABLE_NAME=$3
	EXPORT_FILE=$4
	LOG_FILE_EXPORT=$5
	BUSINESSDATE=$6
else 
	Usage
	return 9
fi

DB=`echo ${DB} | tr '[:upper:]' '[:lower:]'`

##### Get Configuration file #####

. ${TDENV}/EDW/CONF/TD/Database_Component.inc

LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/_${PROCESS_NAME}.temp"

LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"

rm -f ${LogTemp} ${FileTempA}

ExportFile="${EXPORT_FILE}"
rm -f  ${ExportFile}

PathName=$(dirname "${EXPORT_FILE}")
FileName=$(basename "${EXPORT_FILE}")

 SCRIPT=`echo "	
		SELECT  COALESCE(CAST(MNTH AS VARCHAR(255)),''),
			COALESCE(CAST(CUST_NUMB AS VARCHAR(255)),''),
			COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB) AS VARCHAR(255)),''),
			COALESCE(TO_CHAR(SWON_DT,'DD/MM/YYYY'),''),
			COALESCE(TO_CHAR(SWOF_DT,'DD/MM/YYYY'),''),
			COALESCE(CAST(PACK_TYPE_GRP_NM AS VARCHAR(255)),''),
			COALESCE(CAST(PACK_TYPE_NM AS VARCHAR(255)),''),
			COALESCE(CAST(PACK_CD AS VARCHAR(255)),''),
			COALESCE(CAST(PACK_NM AS VARCHAR(255)),''),
			COALESCE(CAST(PACK_TYPE_GRP_NM_EOM AS VARCHAR(255)),''),
			COALESCE(CAST(PACK_TYPE_NM_EOM AS VARCHAR(255)),''),
			COALESCE(CAST(PACK_CD_EOM AS VARCHAR(255)),''),
			COALESCE(CAST(PACK_NM_EOM AS VARCHAR(255)),''),
			COALESCE(CAST(SPCL_TYPE_CD AS VARCHAR(255)),''),
			COALESCE(CAST(SWON_REGION_NM AS VARCHAR(255)),''),
			CAST(TO_CHAR(ZEROIFNULL(TOTAL_AMNT),'FM9999999999.9990') AS VARCHAR(255)),
			CAST(TO_CHAR(ZEROIFNULL(AMNT_IDD_OUT),'FM9999999999.9990') AS VARCHAR(255)),
			CAST(TO_CHAR(ZEROIFNULL(AMNT_IR_OUT),'FM9999999999.9990') AS VARCHAR(255)),
			CAST(ZEROIFNULL(MOU_VOICE_OF_IN) AS VARCHAR(255)),
			CAST(TO_CHAR(ZEROIFNULL(MOU_VOICE_OF_OUT),'FM9999999999.90') AS VARCHAR(255)),
			CAST(ZEROIFNULL(NCALL_SMS_OF_IN) AS VARCHAR(255)),
			CAST(TO_CHAR(ZEROIFNULL(NCALL_SMS_OF_OUT),'FM9999999999.90') AS VARCHAR(255)),
			CAST(ZEROIFNULL(NCALL_MMS_OF_IN) AS VARCHAR(255)),
			CAST(TO_CHAR(ZEROIFNULL(NCALL_MMS_OF_OUT),'FM9999999999.90') AS VARCHAR(255)),
			CAST(TO_CHAR(ZEROIFNULL(KBYTE_MMS_OF_IN),'FM9999999999.90') AS VARCHAR(255)),
			CAST(TO_CHAR(ZEROIFNULL(KBYTE_MMS_OF_OUT),'FM9999999999.90') AS VARCHAR(255))
		FROM ${TGTVDB}.OB_MNTH_PRP_NET_IC
		WHERE MNTH='${G_MNTH}'
		ORDER BY CUST_NUMB,SUBR_NUMB,PACK_TYPE_GRP_NM,PACK_TYPE_NM,PACK_NM;
                "`

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${ExportFile}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?

if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

iecho "INF: Export file (${ExportFile}) success" | tee -a ${LOGFILE}

iecho "INF: Send Mail..." | tee -a ${LOGFILE}

TOTAL_ROWS=`wc ${ExportFile}| awk '{print $1}'`

HEADER='MNTH|CUST_NUMB|SUBR_NUMB|SWON_DT|SWOF_DT|PACK_TYPE_GRP_NM|PACK_TYPE_NM|PACK_CD|PACK_NM|
        <BR>PACK_TYPE_GRP_NM_EOM|PACK_TYPE_NM_EOM|PACK_CD_EOM|PACK_NM_EOM|SPCL_TYPE_CD|
	<BR>SWON_REGION_NM|TOTAL_AMNT|AMNT_IDD_OUT|AMNT_IR_OUT|MOU_VOICE_OF_IN|MOU_VOICE_OF_OUT|
	<BR>NCALL_SMS_OF_IN|NCALL_SMS_OF_OUT|NCALL_MMS_OF_IN|NCALL_MMS_OF_OUT|KBYTE_MMS_OF_IN|KBYTE_MMS_OF_OUT'

MAIL_TO_LIST=$(grep "^MAIL_PRP_NET_IC=" ${TDENV}/EDW/CONF/TD/Group_User.cfg|awk -F'=' '{print $2}')
##MAIL_TO_LIST='Apirada@dtac.co.th,NakornD@dtac.co.th,Chinnipha.N@dtac.co.th,Pornruedee@dtac.co.th'
SUBJECT_MAIL="Data Monthly Prepaid Net IC of Month:${G_MNTH}"

(
        echo "To: ${MAIL_TO_LIST}"
        echo "MIME-Version: 1.0"
        echo "Content-Type: multipart/mixed;"
        echo ' boundary="PAA08673.1018277622/server.domain.com"'
        echo "Subject: ${SUBJECT_MAIL}"
        echo ""
        echo "This is a MIME-encapsulated message"	
        echo "--PAA08673.1018277622/server.domain.com"
	echo "Content-type:text/html"
	echo "<HTML>"
	echo "<BODY>"
	echo "<TABLE BORDER=1 BGCOLOR=0 CELLPADDING=5>"
	echo "<TR>"
	echo "<TD width=200>Data of:</TD>"
	echo "<TD>${G_MNTH}</TD>"
	echo "</TR>"

	echo "<TR>"
	echo "<TD>Output Path:</TD>"
	echo "<TD>\\\\\\\\nassnk03.isipublic.tac.co.th\Nassaf03_EDWProd\Output\User\IC_PP_NETIC</TD>"
	echo "</TR>"


	echo "<TR>"
	echo "<TD>Output EDW:</TD>"
	echo "<TD>${PathName}</TD>"
	echo "</TR>"

	echo "<TR>"
	echo "<TD>File:</TD>"
	echo "<TD>${FileName}</TD>"
	echo "</TR>"

	echo "<TR>"
	echo "<TD>Record:</TD>"
	echo "<TD>${TOTAL_ROWS}</TD>"
	echo "</TR>"

	echo "<TR>"
	echo "<TD>Header:</TD>"
	echo "<TD>${HEADER}</TD>"
	echo "</TR>"

	echo "</TABLE>"
	echo "<BR/>"
	echo "<BR/>"
	echo "<TH colspan=8 bgcolor="#FF9900"><b> Best Regards</b></TH>"
	echo "</BODY></HTML>"
        echo "--PAA08673.1018277622/server.domain.com"
) | /usr/lib/sendmail -t

# Change by G-Able
# sendmail to complicated setup on AEP
# 2021-03-17
HTML="$(cat << EOF
<HTML>
<BODY>
<TABLE BORDER=1 BGCOLOR=0 CELLPADDING=5>
<TR>
<TD width=200>Data of:</TD>
<TD>${G_MNTH}</TD>
</TR>
<TR>
<TD>Output Path:</TD>
<TD>\\\\\\\\nassnk03.isipublic.tac.co.th\Nassaf03_EDWProd\Output\User\IC_PP_NETIC</TD>
</TR>
<TR>
<TD>Output EDW:</TD>
<TD>${PathName}</TD>
</TR>
<TR>
<TD>File:</TD>
<TD>${FileName}</TD>
</TR>
<TR>
<TD>Record:</TD>
<TD>${TOTAL_ROWS}</TD>
</TR>
<TR>
<TD>Header:</TD>
<TD>${HEADER}</TD>
</TR>
</TABLE>
<BR/>
<BR/>
<TH colspan=8 bgcolor=#FF9900><b> Best Regards</b></TH>
</BODY></HTML>
EOF)"

mutt -e "set content_type=text/html" -s "${SUBJECT_MAIL}" "${HTML}" -c ${MAIL_TO_LIST} < /dev/null


ACTIVITY_COUNT=${TOTAL_ROWS}

iecho "INF: Export file complete" | tee -a ${LOGFILE}

return 0
