#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_KAFKA_NOTI_MAX_TIME.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-08-19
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
TIME_RUN=`(date +'%Y/%m/%d %H:%M:%S')`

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
SELECT CONCAT(COALESCE(CAST(topic_name AS CHAR),'')
,'|',COALESCE(CAST(process_name AS CHAR),'')
,'|',COALESCE(CAST(process_date AS CHAR),'')
,'|',COALESCE(CAST(Process_Hour AS CHAR),'')
,'|',COALESCE(CAST(source_count AS CHAR),'')
,'|',COALESCE(CAST(target_count AS CHAR),'')
,'|',COALESCE(CAST(process_status AS CHAR),'')
,'|',COALESCE(CAST((case when process_status = 'FAIL' then '#FF0000' /*red*/else '#000000'/*black*/ end)  AS CHAR),'')
)AS TXT
from (
select topic_name
,process_name
,process_date
,CONCAT(START_check,'-',END_check) as Process_Hour
,source_count
,target_count
,case when source_count <> target_count then 'FAIL'
     when source_count = 0 then 'FAIL'
     when target_count = 0 then 'FAIL'
    else 'SUCCESS' end as process_status
 from (
select null as topic_name
,adt.data_type as process_name
,date(adt.data_date) as process_date
,time('00:00:00')+ INTERVAL HOUR(timestamp(current_timestamp) - INTERVAL 1 hour) hour as START_check
,time('00:59:59')+ INTERVAL HOUR(timestamp(current_timestamp) - INTERVAL 1 hour) hour as END_check
, coalesce(sum(adt.source_cnts),0) as source_count
, coalesce(sum(logt.processed_cnts),0) as target_count
from aepprod.audit_tbl as adt
left  join aepprod.log_tbl as logt
on    adt.data_type = logt.src_entity
and   adt.execution_id = logt.execution_id
and   adt.merge_file = logt.filename
and   logt.job_status = 'Success'
and   logt.jobname in ('VERTICA_MOVEMENT')
where adt.data_type in ('dms_sim_inventory','ptro_contact_trans_log','ptro_response_trans_log')
and adt.job_status = 'Success'
and adt.data_date = DATE'${DATE_DATE}'
and time(adt.process_end_date) BETWEEN time('00:00:00')+ INTERVAL HOUR(timestamp(current_timestamp) - INTERVAL 1 hour) hour
and time('00:59:59')+ INTERVAL HOUR(timestamp(current_timestamp) - INTERVAL 1 hour) hour 
#and adt.process_end_date between '2021-08-19 00:00:00' and '2021-08-19 17:59:59'
group by 1,2,3,4,5

UNION ALL 

select 
topic_name
,process_name
,date(process_date)
,time('00:00:00')+ INTERVAL HOUR(timestamp(current_timestamp) - INTERVAL 1 hour) hour as START_check
,time('00:59:59')+ INTERVAL HOUR(timestamp(current_timestamp) - INTERVAL 1 hour) hour as END_check
,sum(source_count) as source_count
,sum(target_count) as target_count

from aepprod.audit_tbl_stream
where  process_status = 'success'
and process_date =DATE'${DATE_DATE}'
and time(process_end_time) BETWEEN time('00:00:00')+ INTERVAL HOUR(timestamp(current_timestamp) - INTERVAL 1 hour) hour
and time('00:59:59')+ INTERVAL HOUR(timestamp(current_timestamp) - INTERVAL 1 hour) hour 
group by 1,2,3,4,5)a)B ; "


echo ${SCRIPT} > /gfs_landing1/dtac/Outbound_Process/EDW/LOG/TD/Outbound/aep_reconcile_process_log.sql

#echo ${SCRIPT}

mysql aepprod -h ${host} -u ${username} -e "${SCRIPT}" -r -N > ${FullFileName}

#if [ $(grep "FAIL" ${FullFileName} | wc -l ) -eq 1 ];then
#    status_mail="FAILL"
#    echo  "status_mail=${status_mail}"

#MYSQL_PWD=$password mysql -h $host -u $username<<<exit

	mailsubj="Mini-Batch & Near Real Time Process Alert"
    message_body=""
	

   htmlfile=/gfs_landing1/OUTPUT/OUTBOUND/UAT_AEP/AEP/Mail_content_${PROGNAME}.html

  (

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

    echo "<table style=\"margin-left: 25pt;width:80%\">"
    echo "<thead style=\"text-align: center\">"
    echo "  <tr style=\"background-color: #5DADE2; color: #FFFFFF\">"
    echo "      <th style=\"height:5px;width: 10px;font-size:18px\">Topic</th>"
    echo "      <th style=\"height:5px;width: 10px;font-size:18px\">Process Name</th>"
    echo "      <th style=\"height:5px;width: 10px;font-size:18px\">Process Date</th>"
    echo "      <th style=\"height:5px;width: 10px;font-size:18px\">Process Hour</th>"
    echo "      <th style=\"height:5px;width: 10px;font-size:18px\">source count</th>"
    echo "      <th style=\"height:5px;width: 10px;font-size:18px\">target count</th>"
    echo "  </tr>"
    echo "</thead>"

    echo "<tbody>"

    while read xLine 
    do
        echo "<tr>"

        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:16px;color:"$8";text-align:center\">"$1"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:16px;color:"$8";text-align:center\">"$2"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:16px;color:"$8";text-align:center\">"$3"</td>"}'
		echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:16px;color:"$8";text-align:center\">"$4"</td>"}'
		echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:16px;color:"$8";text-align:center\">"$5"</td>"}'
		echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:16px;color:"$8";text-align:center\">"$6"</td>"}'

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

mutt -e "my_hdr Content-Type: text/html" -s "${mailsubj}" "TrueAM.AEPL2@TCS.com; Mercury.AMDataplatform@TCS.com; BIOperationSupportTeam@dtac.co.th" -c "nathawoot.k@ppbk-it.com" < ${htmlfile}


#mutt -e "my_hdr Content-Type: text/html" -s "${mailsubj}" "nathawoot.k@ppbk-it.com" -c "" -b "nathawoot.k@ppbk-it.com" < ${htmlfile}

#else
#   status_mail="PASS"
#    echo  "status_mail=${status_mail}"
#fi

if [ ${TOTAL_ROWS} -eq 0 ]
then
    iecho "Remark: There are no data in selection. ::" | tee -a ${LOGFILE}
#	return 4;
fi 

