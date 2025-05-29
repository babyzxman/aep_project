#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_CDR_LOAD_MAX_TIME.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-07-19
# FILE_NAME			: CDR_LOAD_MAX_TIME.txt
#-------------------------------------------------------------------------------------------------
##################################################################################################


############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ##########

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc
. ${TDENV}/EDW/CONF/TD/Database_Component.inc
. ${ConfigPathMySQL}/MSQL_DB_CONFIG.conf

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


DATE_DATE=${BUSINESSDATE}
PathName=$(dirname "${EXPORT_FILE}")

LogTemp="${OutboundLogPath}/LOG_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/File_${PROCESS_NAME}.temp"



#LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
#LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"


#Output_path="/gfs_landing1/OUTPUT/OUTBOUND/UAT_AEP/AEP"

rm -f ${LogTemp} ${FileTempA}



BD_MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
BD_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_DAY=`echo ${BUSINESS_DATE} | cut -c9-10`
TIME_RUN=`(date +'%Y-%m-%d %H:%M:%S')`

echo "${TIME_RUN}"

#### EXPORT file register_yyyymmdd.txt #### 
#FileName="CDR_LOAD_MAX_TIME.txt"
#FullFileName="${Output_path}/${FileName}"
#FullFileName=`echo "${EXPORT_FILE}"`
#OutLogPath="${Output_path}/LOG/"
#iFullLogName="${OutLogPath}CDR_LOAD_MAX_TIME.log"

if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi


ExpQry=`echo "
SELECT 1;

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
#iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"

if [ ${RETURN_CODE} -ne 0 ]
then
	 iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
	 iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
	 return 9;
 fi
 
# ======================================================== #
# Call FastExport Mode for Export data from MySQL          #
# ======================================================== #
SCRIPT="
SELECT CONCAT(COALESCE(CAST(data_type AS CHAR),'')
,'|',COALESCE(CAST(data_Date AS CHAR),'')
,'|',COALESCE(CAST(STATUS AS CHAR),'')
,'|',COALESCE(CAST((case when STATUS = 'FAIL' then '#FF0000' /*red*/else '#000000'/*black*/ end)  AS CHAR),'')
)AS TXT
from (
select date(data_Date) as BD
,data_type
,data_Date
,TIMEDIFF(CURRENT_TIMESTAMP, data_Date) as diff 
,CAST(TIME_TO_SEC(TIMEDIFF(CURRENT_TIMESTAMP, data_Date))/60 AS DEC(18,2))  as minus
,CASE WHEN CAST(TIME_TO_SEC(TIMEDIFF(CURRENT_TIMESTAMP, data_Date))/60 AS DEC(18,2)) < 30 THEN 'PASS' ELSE 'FAIL' END  as STATUS
from (
select distinct(data_type) as data_type
, max(process_end_date)  as data_Date
from audit_tbl 
where data_date=DATE'${DATE_DATE}'
/*DATE(CASE WHEN DATE'${DATE_DATE}' = DATE(CURRENT_TIMESTAMP) AND TIME(CURRENT_TIMESTAMP) BETWEEN TIME('01:35:00') AND TIME('09:04:59') THEN DATE'${DATE_DATE}'-1
                 ELSE DATE'${DATE_DATE}' END )*/
and data_type like 'cdr_%' 
and data_type not in ('cdr_type','cdr_cor_wifi') 
group by 1)a)B; "

echo ${SCRIPT} > /gfs_landing1/dtac/Outbound_Process/EDW/LOG/TD/Outbound/aep_reconcile_process_log.sql

#echo ${SCRIPT}

mysql aepprod -h ${host} -u ${username} -e "${SCRIPT}" -r -N > ${FullFileName}

#mysql -h ${host} -u ${username } -D ${DB} -N -e "${SCRIPT}" > ${FullFileName} 2>${iFullLogName}
#result=($(MYSQL_PWD=$password mysql -h $host -N -r -u $username <<<${SCRIPT}))
#result=($(MYSQL_PWD=Aepprod@123 mysql -h RS-AEP-MRP-402 -u aepprod <<<${SCRIPT}))

#cat ${FullFileName}
#echo ${result} > ${FullFileName}

#MYSQL_PWD=$password mysql -h $host -u $username<<<exit

	mailsubj="Query check CDR LOADER MAX TIME DAILY as of(${TIME_RUN})"
    message_body=""
	

   htmlfile=${OutboundLogPath}/Mail_content_CDR_LOAD_MAX_TIME.html

  (
    ##echo "From: dtac-BI <dtac-BI@dtac.co.th>"
    ##echo "To: ${ToMail}"
    ##echo "Cc: ${CcMail}"
    ##echo "Bcc:"
    ##echo "Subject: ${mailsubj}"
    ##echo "MIME-Version: 1.0"
    ##echo "Content-Type: text/html;"
    ##echo "Content-Disposition: inline"

    echo "<html>"
    echo "<head>"
    ########################## Style Sheet ##########################
    echo "<style>"
    echo "table, tr, td ,th { border: 1px solid black; border-collapse: collapse;}"
    echo "th, tr, td { padding: 2px; }"
    echo "strong { font-weight: bold; }"
    echo "</style>"

    echo "</head>"
    echo "<body>"
    echo "<strong>Dear All,</strong>"
    echo "<br/><br/>"
    echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; ${message_body}"
    echo "<br/><br/>"

    echo "<table style=\"margin-left: 25pt;width:50%\">"
    echo "<thead style=\"text-align: center\">"
    echo "  <tr style=\"background-color: #5DADE2; color: #FFFFFF\">"
    echo "      <th style=\"height:5px;width: 10px;font-size:18px\">DATA_TYPE</th>"
    echo "      <th style=\"height:5px;width: 10px;font-size:18px\">MAX <br/>(PROCESS_END_DATE)</th>"
    echo "      <th style=\"height:5px;width: 10px;font-size:18px\">STATUS</th>"
    echo "  </tr>"
    echo "</thead>"

    echo "<tbody>"

    while read xLine 
    do
        echo "<tr>"

        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:16px;color:"$4";text-align:center\">"$1"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:16px;color:"$4";text-align:center\">"$2"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:16px;color:"$4";text-align:center\">"$3"</td>"}'

        echo "</tr>"
    done < ${FullFileName}

    echo "</tbody>"
    echo "</table>"

    echo "<br/><br/>"
    echo "Best Regards,<br/>"
    echo "BI Operation Support Team.<br/>"

    echo "</body>"
    echo "</html>"
  ) > ${htmlfile}
    
echo ${htmlfile}

#ToMail="BIOperationSupportTeam@dtac.co.th DM-OperationBDSDept@dtac.co.th dtn.operator@g-able.com dtn.dwh@g-able.com "

#mutt -e "my_hdr Content-Type: text/html" -s "${mailsubj}" BIOperationSupportTeam@dtac.co.th TechMDTACAEP@TechMahindra.com dtn.aep@g-able.com -c AphichartP@dtac.co.th bussakorn.wanthatham@dtac.co.th wittaya.settawat@dtac.co.th BIDevelopmentUnit@dtac.co.th BISolution&ServiceUnit@dtac.co.th -b nathawoot.k@ppbk-it.com < ${htmlfile} #

mutt -e "my_hdr Content-Type: text/html" -s "${mailsubj}" "trueam.aepl2@tcs.com; BIOperationSupportTeam@dtac.co.th" -b "nathawoot.k@ppbk-it.com" < ${htmlfile}

#mutt -e "my_hdr Content-Type: text/html" -s "${mailsubj}" "nathawoot.k@ppbk-it.com" -c "anon.y@ppbk-it.com" -b "nathawoot.k@ppbk-it.com" < ${htmlfile}

if [ ${TOTAL_ROWS} -eq 0 ]
then
    iecho "Remark: There are no data in selection. ::" | tee -a ${LOGFILE}
#	return 4;
fi 