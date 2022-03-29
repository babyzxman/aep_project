#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Check_CENTER_SNDM_REC.sh                                    #
# Description    : Check existence of status file                                        #
# Parameter      : 1. process_name                                                       # 
#                  2. business_date                                                      #
# Create Date    : 31-AUG-2020                                                           #
# Author         : Puvadee I.                                                            #
# Usage          : Ebiz_OLAP_Check_CENTER_SNDM_REC.sh <process_name> <business_date>     #
##########################################################################################
#. ~/EDW/EDW.cfg
. ~${LOGNAME}/EDW.cfg
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

if [ $# -ne 2 ]
then
  echo "usage: Ebiz_OLAP_Check_CENTER_SNDM_REC.ksh <process_name> <business_date>"
  exit 1
fi


## ======= Define Variables ======= ##
process_name=`basename $1`
PROCESS_NAME=`basename $1`
business_date=$2
BUSINESS_DATE=$2


FullFileName="/gfs_landing1/OUTPUT/OUTBOUND/UAT_AEP/AEP/${process_name}_test.txt"
LOGFILE="/gfs_landing1/OUTPUT/OUTBOUND/UAT_AEP/AEP/${process_name}_test.log"

umask 002

Func_Run_Config() {
    . ${ConfigPathMySQL}/MSQL_DB_CONFIG.conf
}

Usage() {
    echo "usage: ${PROGNAME} -pn <process_name> -bd <business_date> [-w 0 -m -ld -load <file_excel>]"
    echo "option:"
    echo "   -pn : Process Name      REQUIRED"
    echo "   -bd : Business Date     FORMAT  : YYYY-MM-DD"
    echo "                           Default : Get from control framework"
    echo "   -ld : List Dependency in Process name "
    echo "   -w  : With (Minute) process name fail  "
    echo "   -m  : Mockup Data "
    echo "   -load  : Download data from excel file into database. "
    echo ""
}

Func_Display_Header() {
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "+                              M A I N                                    +" | tee -a ${LOGFILE}
    iecho "+                         ${process_name}                                    +" | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "Parameter                                                                  " | tee -a ${LOGFILE}
    iecho "Process Name      : ${PROCESS_NAME}                                        " | tee -a ${LOGFILE}
    iecho "Business Date     : ${BUSINESS_DATE}                                       " | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "INF: Process Log File is (${LOGFILE})." | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
}

# ======================================================== #
# Func_MySQL()                                             #
# ======================================================== #
# ======================================================== #
# Call FastExport Mode for Export data from MySQL          #
# ======================================================== #
Func_MySQL()
{
SCRIPT="
SELECT CONCAT(COALESCE(CAST(process_name AS CHAR),'-')
,'|',COALESCE(CAST(Reconcile_scenario AS CHAR),'-')
,'|',COALESCE(CAST(Status AS CHAR),'-')
,'|',COALESCE(CAST(Source_Value AS CHAR),'-')
,'|',COALESCE(CAST(Target_Value AS CHAR),'-')
,'|',COALESCE(CAST(target_threshold_value_min AS CHAR),'-')
,'|',COALESCE(CAST(target_threshold_value_max AS CHAR),'-')
,'|',COALESCE(CAST(target_percent_avg_diff AS CHAR),'-') 
,'|',COALESCE(CAST(to_mail AS CHAR),'-') 
) AS TXT
from (
select 
 lg.process_name
,lg.config_id
,lg.description as Reconcile_scenario
,lg.reconcile_status as Status
,max(lg.source_value) as source_value
,max(lg.target_value) as target_value
,coalesce(cfg.target_threshold_value_min ,cfg.target_threshold_value_min_warning ) as target_threshold_value_min
,coalesce(cfg.target_threshold_value_max ,cfg.target_threshold_value_max_warning ) as target_threshold_value_max
,coalesce(cfg.target_percent_avg_diff,cfg.target_percent_avg_diff_warning) as target_percent_avg_diff
,cfg.sendmail_flag 
,cfg.to_mail
 
FROM  aepprod.aep_reconcile_process_log as lg
inner join aepprod.aep_reconcile_process_config as cfg
on    lg.process_name = cfg.process_name 
and   lg.config_id = cfg.config_id
 
where  lg.process_name = '${PROCESS_NAME}'
and    lg.execution_id = '${EXECUTION_ID}'
and    cfg.to_mail = '${MAIL_LIST}'
group by 1,2,3,4,7,8,9,10,11)a;

"


echo ${SCRIPT} > /gfs_landing1/OUTPUT/OUTBOUND/UAT_AEP/AEP/aep_reconcile_process_log.sql

#echo ${SCRIPT}

mysql aepprod -h ${host} -u ${username} -e "${SCRIPT}" -r -N > ${FullFileName}

}

# ======================================================== #
# Func_Send_to_User()                                      #
# ======================================================== #

 Func_Send_to_User()       
 {
	mailsubj="${status_mail} Reconcile process ${PROCESS_NAME} as of ${business_date}"
    message_body="Reconcilation for process ${PROCESS_NAME} is ${status_mail} , Please verify reconcile result as table below."
	

   htmlfile=${OutboundLogPath}/Mail_content_${process_name}.html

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
    echo "<br/>"
    echo "<p style=\"font-family:'verdana';font-size: 12px\">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;${message_body}</p>"
    echo "<br/>"

    echo "<table style=\"margin-left: 25pt;width:90%\">"
    echo "<thead style=\"text-align: center\">"
    echo "  <tr style=\"background-color: #5DADE2; color: #FFFFFF\">"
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

        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:center\">"$2"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:center\">"$3"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:center\">"$4"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:center\">"$5"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:center\">"$6"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:center\">"$7"</td>"}'
        echo "${xLine}" | awk -F"|" '{print "<td style=\"font-size:11px;color:"$18";text-align:center\">"$8"</td>"}'
        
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

mutt -e "my_hdr Content-Type: text/html" -s "${mailsubj}" "${MAIL_LIST}" -c "" -b "nathawoot.k@ppbk-it.com" < ${htmlfile}
}

#########################################################################################################
###                                                                                                   ###
#                                       <<()  Main Program  ()>>                                        #
###                                                                                                   ###
#########################################################################################################



Func_Display_Header 
Func_Run_Config

SCRIPT_1="
SELECT CONCAT(COALESCE(CAST(to_mail AS CHAR),'-')
,'|',COALESCE(CAST(execution_id AS CHAR),'-')
) AS TXT 
FROM (
SELECT distinct
  cfg.to_mail  AS to_mail
  ,lg.execution_id AS execution_id
FROM  aepprod.aep_reconcile_process_log as lg
inner join
(select max(process_start_dttm) as process_start_dttm
 from   aepprod.aep_reconcile_process_log
 where  process_name='${PROCESS_NAME}'
 and    business_date = date '${BUSINESS_DATE}'
) mx #**ต้องเลือก reconcile รอบล่าสุดด้วย
on    lg.process_start_dttm = mx.process_start_dttm
inner join aepprod.aep_reconcile_process_config as cfg
on    lg.process_name = cfg.process_name
and   lg.config_id = cfg.config_id
 
where lg.reconcile_status IN ('FAIL','WARNING','PASS')
and   lg.process_name='${PROCESS_NAME}'
and   lg.description <> '00 Main process'
and   lg.business_date = date'${BUSINESS_DATE}'
and   cfg.sendmail_flag= 'Y')A;
"

mysql aepprod -h ${host} -u ${username} -e "${SCRIPT_1}" -r -N >/gfs_landing1/OUTPUT/OUTBOUND/UAT_AEP/AEP/P_OB_CENTER_SNDM_REC_D.txt

#Check_mail=$(cat /gfs_landing1/OUTPUT/OUTBOUND/UAT_AEP/AEP/P_OB_CENTER_SNDM_REC_D.txt | awk -F'|' '{print $1}'| sed 's/ //g')
Check_mail=$(cat /gfs_landing1/OUTPUT/OUTBOUND/UAT_AEP/AEP/P_OB_CENTER_SNDM_REC_D.txt | awk -F'|' '{print $1}')
EXECUTION_ID=$(awk '{if(NR==1){$9="NEW_FIRST_LINE"$0; print $9} ;if(NR!=1){print $9}}' /gfs_landing1/OUTPUT/OUTBOUND/UAT_AEP/AEP/P_OB_CENTER_SNDM_REC_D.txt|awk -F'|' '{print $2}'| sed 's/ //g')

echo ${Check_mail}
echo ${EXECUTION_ID}

for MAIL_LIST in ${Check_mail}
do
echo ${MAIL_LIST}
Func_MySQL

TOTAL_ROW=$(cat  ${FullFileName} | wc -l | sed 's/ //g')
#status_mail=$(cat ${FullFileName} | awk -F'|' '{print $4}'| sed 's/ //g')
#status_mail=$(${FullFileName}|awk -F'|' '{print $3}'| sed 's/ //g')
#maillist=$(awk '{if(NR==1){$9="NEW_FIRST_LINE"$0; print $9} ;if(NR!=1){print $9}}' ${FullFileName}|awk -F'|' '{print $9}'| sed 's/ //g')

if [ $(grep "FAILL" ${FullFileName} | wc -l ) -eq 1 ];then
    status_mail="FAILL"
    echo  "status_mail=${status_mail}"
elif [ $(grep "WARNING" ${FullFileName} | wc -l ) -eq 1 ];then
    status_mail="WARNING"
    echo  "status_mail=${status_mail}"
else
    status_mail="PASS"
    echo  "status_mail=${status_mail}"
fi
	

echo ${status_mail}
echo ${status_mail1} 

if [ ${TOTAL_ROW} -gt 0 ]
then

      Func_Send_to_User 
	  
fi 

done


#rm -f ${FullFileName}


   



