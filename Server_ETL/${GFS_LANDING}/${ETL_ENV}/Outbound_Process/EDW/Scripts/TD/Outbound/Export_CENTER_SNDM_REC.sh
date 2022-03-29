#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: Notify_Outb_List_.txt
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
# Func_MySQL()                                             #
# ======================================================== #
# ======================================================== #
# Call FastExport Mode for Export data from MySQL          #
# ======================================================== #
Func_MySQL()
{
SCRIPT="
SELECT CONCAT(COALESCE(CAST(process_name AS CHAR),'')
,'|',COALESCE(CAST(business_date AS CHAR),'')
,'|',COALESCE(CAST(Reconcile_scenario AS CHAR),'')
,'|',COALESCE(CAST(Status AS CHAR),'')
,'|',COALESCE(CAST(Source_Value AS CHAR),'')
,'|',COALESCE(CAST(Target_Value AS CHAR),'')
,'|',COALESCE(CAST(Target_Min AS CHAR),'')
,'|',COALESCE(CAST(Target_Max AS CHAR),'')
,'|',COALESCE(CAST(Avg_Diff AS CHAR),'') 
) AS TXT
from (
select process_name
,business_date 
,description as Reconcile_scenario	
,reconcile_status as Status	
,source_value as Source_Value	
,target_value as Target_Value	
,target_threshold_value_min as Target_Min	
,target_threshold_value_max as Target_Max	
,target_percent_avg_diff as Avg_Diff
from aepprod.aep_reconcile_process_log
where business_date = DATE'${DATE_DATE}'
AND description <> '00 Main process'
and  process_name = '${CheckProcess}')a;"


echo ${SCRIPT} > /gfs_landing1/dtac/Outbound_Process/EDW/LOG/TD/Outbound/aep_reconcile_process_log.sql

#echo ${SCRIPT}

mysql aepprod -h ${host} -u ${username} -e "${SCRIPT}" -r -N > ${FullFileName}

}


# ======================================================== #
# Func_Send_to_User()                                      #
# ======================================================== #

 Func_Send_to_User()       
 {

#mysql -h ${host} -u ${username } -D ${DB} -N -e "${SCRIPT}" > ${FullFileName} 2>${iFullLogName}
#result=($(MYSQL_PWD=$password mysql -h $host -N -r -u $username <<<${SCRIPT}))
#result=($(MYSQL_PWD=Aepprod@123 mysql -h RS-AEP-MRP-402 -u aepprod <<<${SCRIPT}))

#cat ${FullFileName}
#echo ${result} > ${FullFileName}

#MYSQL_PWD=$password mysql -h $host -u $username<<<exit

	mailsubj="[FAIL,WARNING] Reconcile process ${CheckProcess} as of ${DATE_DATE}"
    message_body="Reconcilation for process ${CheckProcess} , Please verify reconcile result as table below."
	

   htmlfile=${OutboundLogPath}/Mail_content_${CheckProcess}.html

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
    echo "      <th style=\"height:5px;width: 50px;font-size:12px\">process_name</th>"
    echo "      <th style=\"height:5px;width: 20px;font-size:12px\">business_date</th>"
    echo "      <th style=\"height:5px;width: 60px;font-size:12px\">Reconcile_scenario</th>"
    echo "      <th style=\"height:5px;width: 20px;font-size:12px\">Status</th>"
    echo "      <th style=\"height:5px;width: 20px;font-size:12px\">Source_Value</th>"
    echo "      <th style=\"height:5px;width: 10px;font-size:12px\">Target_Value</th>"
    echo "      <th style=\"height:5px;width: 5px;font-size:12px\">Target_Min</th>"
    echo "      <th style=\"height:5px;width: 5px;font-size:12px\">Target_Max</th>"
    echo "      <th style=\"height:5px;width: 5px;font-size:12px\">Avg %Diff</th>"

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

#mutt -e "my_hdr Content-Type: text/html" -s "${mailsubj}" "BIOperationSupportTeam@dtac.co.th" "TechMDTACAEP@TechMahindra.com" "dtn.aep@g-able.com" -c "AphichartP@dtac.co.th" -c "bussakorn.wanthatham@dtac.co.th" -c "wittaya.settawat@dtac.co.th" -c "BIDevelopmentUnit@dtac.co.th" -c "BISolution&ServiceUnit@dtac.co.th" -b "nathawoot.k@ppbk-it.com" < ${htmlfile}

mutt -e "my_hdr Content-Type: text/html" -s "${mailsubj}" "nathawoot.k@ppbk-it.com" -c "nathawoot.k@ppbk-it.com" -b "nathawoot.k@ppbk-it.com" < ${htmlfile}
}

#########################################################################################################
###                                                                                                   ###
#                                       <<()  Main Program  ()>>                                        #
###                                                                                                   ###
#########################################################################################################
rm -f /gfs_landing1/dtac/Outbound_Process/EDW/LOG/TD/Outbound/P_OB_CENTER_SNDM_REC_D.txt

mysql aepprod -h ${host} -u ${username} -e "select distinct process_name from aep_reconcile_process_config where process_name in ('DWO_INTC_VOICE','SUB_DAIL_POP_PKG_UPSLL')" -r -N >>/gfs_landing1/dtac/Outbound_Process/EDW/LOG/TD/Outbound/P_OB_CENTER_SNDM_REC_D.txt

 CheckProcess_name=$(cat /gfs_landing1/dtac/Outbound_Process/EDW/LOG/TD/Outbound/P_OB_CENTER_SNDM_REC_D.txt)
 

for CheckProcess in ${CheckProcess_name}
do
  Func_MySQL
ABC=$(cat  ${FullFileName} | wc -l | sed 's/ //g')
echo ${ABC}
if [ ${ABC} -gt 0 ]
then
      Func_Send_to_User 
fi 
  

done
   

if [ ${TOTAL_ROWS} -eq 0 ]
then
    iecho "Remark: There are no data in selection. ::" | tee -a ${LOGFILE}
#	return 4;
fi 
