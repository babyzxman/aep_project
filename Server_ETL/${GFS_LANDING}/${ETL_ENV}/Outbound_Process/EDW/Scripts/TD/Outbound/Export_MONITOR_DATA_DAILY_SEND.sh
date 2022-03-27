#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_MONITOR_DATA_DAILY_SEND.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: Notify_Outb_List_MONITOR_DATA_DAILY_SEND.txt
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

#### EXPORT file register_yyyymmdd.txt #### 
#FileName="Notify_Outb_List_MONITOR_DATA_DAILY_SEND.txt"
#FullFileName="${Output_path}/${FileName}"
#FullFileName=`echo "${EXPORT_FILE}"`
#OutLogPath="${Output_path}/LOG/"
#iFullLogName="${OutLogPath}Notify_Outb_List_MONITOR_DATA_DAILY_SEND.log"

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
SELECT CONCAT(COALESCE(CAST(BUSINESS_AREA AS CHAR),'')
,'|',COALESCE(CAST(SOURCE AS CHAR),'')
,'|',COALESCE(CAST(TABLE_NAME AS CHAR),'')
,'|',COALESCE(CAST(VARIABLE AS CHAR),'')
,'|',COALESCE(CAST(BUSINESSDATE AS CHAR),'')
,'|',COALESCE(CAST(VALUE AS CHAR),'')
,'|',COALESCE(CAST(D1 AS CHAR),'')
,'|',COALESCE(CAST(D2 AS CHAR),'')
,'|',COALESCE(CAST(D3 AS CHAR),'')
,'|',COALESCE(CAST(D4 AS CHAR),'')
,'|',COALESCE(CAST(D5 AS CHAR),'')
,'|',COALESCE(CAST(D6 AS CHAR),'')
,'|',COALESCE(CAST(D7 AS CHAR),'')
,'|',COALESCE(CAST(CHANGE_DOD AS CHAR),'')
,'|',COALESCE(CAST(CHANGE_AVG7DAYS AS CHAR),'')
,'|',COALESCE(CAST(THRESHOLD_WARNING AS CHAR),'')
,'|',COALESCE(CAST(REMARK AS CHAR),'')
,'|',color) AS TXT
FROM (
select 
BUSINESS_AREA
,SOURCE
,TABLE_NAME
,VARIABLE
,BUSINESSDATE
,VALUE
,D1
,D2
,D3
,D4
,D5
,D6
,D7
,CHANGE_DOD
,CHANGE_AVG7DAYS
,case when DATE'${DATE_DATE}'  = BUSINESSDATE then case when VALUE < 20000000 then 'Lower Than Threshold (20,000,000)'
														 when VALUE > 40000000 then 'Over Than Threshold (40,000,000)'
														  end 
  end as THRESHOLD_WARNING
,'' AS REMARK
,case when DATE'${DATE_DATE}'  = BUSINESSDATE then case when VALUE < 20000000 then '#FF0000' /*red*/
														 when VALUE > 40000000 then '#FF0000'/*red*/
														 else '#000000'/*black*/ end 
  end as color
 from ( 
select 'IC Caller Market Share' as BUSINESS_AREA
,'IC Voice' as SOURCE
,'DTPHTO.DWO_INTC_VOICE' as TABLE_NAME
,'No Of Record' AS VARIABLE
,DATE'${DATE_DATE}' AS BUSINESSDATE
,sum(case when DATE'${DATE_DATE}'  = business_date then target_value end) as VALUE
,sum(case when DATE'${DATE_DATE}'- INTERVAL 1 DAY = business_date then target_value end) as D1
,sum(case when DATE'${DATE_DATE}'- INTERVAL 2 DAY = business_date then target_value end) as D2
,sum(case when DATE'${DATE_DATE}'- INTERVAL 3 DAY = business_date then target_value end) as D3
,sum(case when DATE'${DATE_DATE}'- INTERVAL 4 DAY = business_date then target_value end) as D4
,sum(case when DATE'${DATE_DATE}'- INTERVAL 5 DAY = business_date then target_value end) as D5
,sum(case when DATE'${DATE_DATE}'- INTERVAL 6 DAY = business_date then target_value end) as D6
,sum(case when DATE'${DATE_DATE}'- INTERVAL 7 DAY = business_date then target_value end) as D7
,cast(sum(case when DATE'${DATE_DATE}'  = business_date then (calculated_diff_value/target_value)*100 end ) as DEC(18,2)) as CHANGE_DOD
,cast(sum(case when DATE'${DATE_DATE}'  = business_date then calculated_percent_diff end ) as DEC(18,2)) as CHANGE_AVG7DAYS
from (
select  business_date,target_value,calculated_diff_value,calculated_percent_diff
from aepprod.aep_reconcile_process_log 
where process_name = 'DWO_INTC_VOICE'
and reconcile_pattern = '03 Compare target percent'
)A )B)C;"

echo ${SCRIPT} > /gfs_landing1/dtac/Outbound_Process/EDW/LOG/TD/Outbound/aep_reconcile_process_log.sql

#echo ${SCRIPT}

mysql aepprod -h ${host} -u ${username} -e "${SCRIPT}" -r -N > ${FullFileName}

#mysql -h ${host} -u ${username } -D ${DB} -N -e "${SCRIPT}" > ${FullFileName} 2>${iFullLogName}
#result=($(MYSQL_PWD=$password mysql -h $host -N -r -u $username <<<${SCRIPT}))
#result=($(MYSQL_PWD=Aepprod@123 mysql -h RS-AEP-MRP-402 -u aepprod <<<${SCRIPT}))

#cat ${FullFileName}
#echo ${result} > ${FullFileName}

#MYSQL_PWD=$password mysql -h $host -u $username<<<exit

	mailsubj="BI Monitoring Process - Data as of ${BUSINESSDATE}"
    message_body="Please find the volume of source data and tracking historical data in below table."
	

   htmlfile=${OutboundLogPath}/Mail_content_${PROGNAME}.html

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

    echo "<table style=\"margin-left: 25pt;width:90%\">"
    echo "<thead style=\"text-align: center\">"
    echo "  <tr style=\"background-color: #5DADE2; color: #FFFFFF\">"
    echo "      <th style=\"height:5px;width: 50px;font-size:12px\">BUSINESS<br/>AREA</th>"
    echo "      <th style=\"height:5px;width: 20px;font-size:12px\">SOURCE</th>"
    echo "      <th style=\"height:5px;width: 60px;font-size:12px\">TABLE</th>"
    echo "      <th style=\"height:5px;width: 20px;font-size:12px\">VARIABLE</th>"
    echo "      <th style=\"height:5px;width: 20px;font-size:12px\">BUSINESSDATE</th>"
    echo "      <th style=\"height:5px;width: 10px;font-size:12px\">VALUE</th>"
    echo "      <th style=\"height:5px;width: 5px;font-size:12px\">D-1</th>"
    echo "      <th style=\"height:5px;width: 5px;font-size:12px\">D-2</th>"
    echo "      <th style=\"height:5px;width: 5px;font-size:12px\">D-3</th>"
    echo "      <th style=\"height:5px;width: 5px;font-size:12px\">D-4</th>"
    echo "      <th style=\"height:5px;width: 5px;font-size:12px\">D-5</th>"
    echo "      <th style=\"height:5px;width: 5px;font-size:12px\">D-6</th>"
    echo "      <th style=\"height:5px;width: 5px;font-size:12px\">D-7</th>"
    #echo "      <th style=\"height:5px;width: 40px;font-size:12px;\">%CHANGE<br/>DOD</th>"
    echo "      <th style=\"height:5px;width: 40px;font-size:12px\">%CHANGE<br/>AVG7DAYS</th>"
    echo "      <th style=\"height:5px;width: 40px;font-size:12px\">THRESHOLD<br/>WARNING</th>"
    echo "      <th style=\"height:5px;width: 40px;font-size:12px\">REMARK</th>"
    echo "  </tr>"
    echo "</thead>"

    echo "<tbody>"

    while read xLine 
    do
        echo "<tr>"

        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:center\">"$1"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:center\">"$2"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:center\">"$3"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:center\">"$4"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:right\">"$5"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:right\">"$6"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:right\">"$7"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:right\">"$8"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:right\">"$9"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:right\">"$10"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:right\">"$11"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:right\">"$12"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:right\">"$13"</td>"}'
        #echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:right\">"$14"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:right\">"$15"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:center\">"$16"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:center\">"$17"</td>"}'

        echo "</tr>"
    done < ${FullFileName}

    echo "</tbody>"
    echo "</table>"

    echo "<br/><br/>"
    echo "Best Regards,<br/>"
    echo "BI Data Management Team.<br/>"

    echo "</body>"
    echo "</html>"
  ) > ${htmlfile}
    
echo ${htmlfile}

#ToMail="BIOperationSupportTeam@dtac.co.th DM-OperationBDSDept@dtac.co.th dtn.operator@g-able.com dtn.dwh@g-able.com "

#mutt -e "my_hdr Content-Type: text/html" -s "${mailsubj}" BIOperationSupportTeam@dtac.co.th TechMDTACAEP@TechMahindra.com dtn.aep@g-able.com -c AphichartP@dtac.co.th bussakorn.wanthatham@dtac.co.th wittaya.settawat@dtac.co.th BIDevelopmentUnit@dtac.co.th BISolution&ServiceUnit@dtac.co.th -b nathawoot.k@ppbk-it.com < ${htmlfile} #

#mutt -e "my_hdr Content-Type: text/html" -s "${mailsubj}" "BIOperationSupportTeam@dtac.co.th" "TechMDTACAEP@TechMahindra.com"  -c "AphichartP@dtac.co.th" -c "bussakorn.wanthatham@dtac.co.th" -c "wittaya.settawat@dtac.co.th" -c "BIDevelopmentUnit@dtac.co.th" -c "BISolution&ServiceUnit@dtac.co.th" -b "nathawoot.k@ppbk-it.com" < ${htmlfile}

mutt -e "my_hdr Content-Type: text/html" -s "${mailsubj}" "BIOperationSupportTeam@dtac.co.th; TechMDTACAEP@TechMahindra.com; " -c "wittaya.settawat@dtac.co.th; bussakorn.wanthatham@dtac.co.th; AphichartP@dtac.co.th; BISolution&ServiceUnit@dtac.co.th; BIDevelopmentUnit@dtac.co.th;" -b "nathawoot.k@ppbk-it.com" < ${htmlfile}

if [ ${TOTAL_ROWS} -eq 0 ]
then
    iecho "Remark: There are no data in selection. ::" | tee -a ${LOGFILE}
#	return 4;
fi 
