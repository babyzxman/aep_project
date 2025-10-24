#!/bin/bash
#aep_cdr_timeline.sh
##################################################################################################
#
# DESCRIPTION  :
# AUTHOR       :
# CREATED DATE :
# USAGE        :
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
##################################################################################################
# LOAD Config file
##################################################################################################
umask 000 # same like chmod 777
set -o pipefail #capture fail status from previous command during use '|'

PATH_ENGINE="/gfs_landing1/dtac/OLAP/engine"
if [ -z ${PATH_ENGINE} ];then # PATH_ENGINE derived from OLAP
    HOME_SCRIPT=$(dirname $0)
else
    HOME_SCRIPT=${PATH_ENGINE}
fi
cd ${HOME_SCRIPT}
PROGRAM_CONFIG=${HOME_SCRIPT}/aep_reconcile.conf
if [ -f ${PROGRAM_CONFIG} ];then
    . ${PROGRAM_CONFIG}
else
    echo "ERROR: ${PROGRAM_CONFIG} not found."
    return 8
fi

errConrtoler()
{
    if [ ${1} -ne 0 ]
    then
       iecho "Error Line no: $2"
       exit ${1}
    fi
}

helpFnc()
{
   echo ""
   echo "Usage: $0 -feed FEEDNAME -bd BUSINESSDATE "
   echo -e "\t-feed The feed name of job."
   echo -e "\t-bd Business date, format:YYYYMMDD."
   exit 1 # Exit script after printing help
}

CODE_SAVE_CURSOR="\033[s"
CODE_RESTORE_CURSOR="\033[u"
CODE_CURSOR_IN_SCROLL_AREA="\033[1A"
COLOR_FG="\e[30m"
COLOR_BG="\e[42m"
RESTORE_FG="\e[39m"
RESTORE_BG="\e[49m"

setup_scroll_area() {
    lines=$(tput lines)
    lines=$lines-1
    # Scroll down a bit to avoid visual glitch when the screen area shrinks by one row
    echo -en "\n"

    # Save cursor
    echo -en "$CODE_SAVE_CURSOR"
    # Set scroll region (this will place the cursor in the top left)
    echo -en "\033[0;${lines}r"

    # Restore cursor but ensure its inside the scrolling area
    echo -en "$CODE_RESTORE_CURSOR"
    echo -en "$CODE_CURSOR_IN_SCROLL_AREA"

    # Start empty progress bar
    draw_progress_bar 0
}

destroy_scroll_area() {
    lines=$(tput lines)
    # Save cursor
    echo -en "$CODE_SAVE_CURSOR"
    # Set scroll region (this will place the cursor in the top left)
    echo -en "\033[0;${lines}r"

    # Restore cursor but ensure its inside the scrolling area
    echo -en "$CODE_RESTORE_CURSOR"
    echo -en "$CODE_CURSOR_IN_SCROLL_AREA"

    # We are done so clear the scroll bar
    clear_progress_bar

    # Scroll down a bit to avoid visual glitch when the screen area grows by one row
    echo -en "\n\n"
}

draw_progress_bar() {
    percentage=$1
    lines=$(tput lines)
    lines=$lines
    # Save cursor
    echo -en "$CODE_SAVE_CURSOR"

    # Move cursor position to last row
    echo -en "\033[${lines};0f"

    # Clear progress bar
    tput el

    # Draw progress bar
    print_bar_text $percentage

    # Restore cursor position
    echo -en "$CODE_RESTORE_CURSOR"
}

print_bar_text() {
    percentage=$1

    # Prepare progress bar
    remainder=$(echo "100-$percentage" | bc)
    progress_bar=$(echo -ne "["; echo -en "${COLOR_FG}${COLOR_BG}"; printf_new "#" $percentage; echo -en "${RESTORE_FG}${RESTORE_BG}"; printf_new "." $remainder; echo -ne "]");

    # Print progress bar
    if [ $1 -gt 99 ]
    then
        echo -ne "${progress_bar}"
    else
        echo -ne "${progress_bar}"
    fi
}

clear_progress_bar() {
    lines=$(tput lines)
    lines=$lines
    # Save cursor
    echo -en "$CODE_SAVE_CURSOR"

    # Move cursor position to last row
    echo -en "\033[${lines};0f"

    # clear progress bar
    tput el

    # Restore cursor position
    echo -en "$CODE_RESTORE_CURSOR"
}

printf_new() {
    str=$1
    num=$2
    v=$(printf "%-${num}s" "$str")
    echo -ne "${v// /$str}"
}

iecho()
{
    echo "[ $(date +"%Y-%m-%d %H:%M:%S") ] : $1"
}

index=1
while [ ${index} -le $# ]
do
    eval "CMD=\${$index}"
    let index=index+1
    case ${CMD} in
        "-bd" ) eval "BUSINESSDATE=\${$index}" ; let index=index+1 ;;
        "-option" ) eval "OPTION_KEY_INPUT=\${$index}" ; let index=index+1 ;;
        "-config" ) eval "CONFIG_INPUT=\${$index}" ; let index=index+1 ;;
    esac
done

# Call helpFunction in case parameters are empty
if [ -z "$BUSINESSDATE" ] # || [ -z "$FEEDNAME" ]
then
   echo "Some or all of the parameters are empty";
   helpFnc
fi

GFSPATH=/gfs_landing1/dtac
SFPTOUTPATH=${GFSPATH}/aepsftp/output/${BUSINESSDATE}
SFPTOUTLOGPATH=${GFSPATH}/aepsftp/output/log/${BUSINESSDATE}

if ! [ -d ${SFPTOUTPATH} ]
then
    mkdir ${SFPTOUTPATH}
fi

if ! [ -d ${SFPTOUTLOGPATH} ]
then
    mkdir ${SFPTOUTLOGPATH}
fi

mysqlExport()
{
    query="$1"
    outfile="$2"
    errorlog="$3"
    # --general-log --general-log-file=/var/log/mysql.general.log --log-error=/var/log/mysql.error.log
    # --delimiter=,
    mysql -h ${MYSQL_DBSERVER} -u ${MYSQL_DBUSER} -D ${MYSQL_DBNAME}  -N -e "${query}" | tr '\t' ',' > ${outfile}
}

err_overflow_message()
{
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
    iecho "Error: Line number overflow on SFTP CDR info, #: ${1}, Max:${2}"
    iecho "file: ${3}"
}

mysql_cmd()
{
    # "-N" option for retrun only query ouput
    sql_input="${1}"
    mysql_option="$2"
    echo "${sql_input}" >> ${log_detail} 2>&1
    mysql -h ${MYSQL_DBSERVER} -u ${MYSQL_DBUSER} -D ${MYSQL_DBNAME} ${mysql_option} -e "${sql_input}"
    #mysql -h 10.94.166.92 -u aepprod -D aepprod
}


ODSCDROUTPUT=${SFPTOUTPATH}/ods_cdr_timeline_info_${BUSINESSDATE}.csv
ERRLOG=${SFPTOUTLOGPATH}/mysql_export_error_${BUSINESSDATE}.log

ODS_QRY=$(echo "
select
 atbl.data_type as feed_name,
 fd_inf.prop_value as source_file_name ,
 atbl.data_date as source_date,
 atbl.process_start_date ,
 atbl.process_end_date ,
 atbl.merge_file,
 log.start_dt  as ods_start,
 log.end_dt  as ods_end
from (SELECT execution_id ,data_date, src_sys_name, data_type, file_name , merge_file , process_start_date ,process_end_date
FROM aepprod.audit_tbl
WHERE src_sys_name = 'cbs'
and data_date = '${BUSINESSDATE}'
and data_type in ('cdr_return_dtn','cdr_fill_fee_dtn','cdr_ogft_dtn','cdr_gft_dtn','cdr_vou_dtn','cdr_f_mon_dtn',
'cdr_mon_dtn','cdr_omon_dtn','cdr_omgr_dtn','cdr_mgr_dtn','cdr_omms_dtn','cdr_mms_dtn','cdr_sms_dtn','cdr_osms_dtn',
'cdr_content_dtn','cdr_ocontent_dtn','cdr_odata_dtn','cdr_data_dtn','cdr_orec_dtn','cdr_rec_dtn')
) as atbl
join aepprod.log_tbl as log
on atbl.execution_id = log.execution_id
and log.jobname ='ODS_LOAD'
join aepprod.m_elt_properties_feed as fd_inf
  on fd_inf.feed_name = atbl.data_type
  and fd_inf.prop_name = 'feed.filename'
group by 1,2,3,4,5,6,7,8
order by 1,4;")


#echo "${ODS_QRY}"
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
iecho ""
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
iecho "Start export CDR ODS timeline data on ${BUSINESSDATE}."
iecho "Output file : ${ODSCDROUTPUT}"
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
mysqlExport "${ODS_QRY}" "${ODSCDROUTPUT}" "${ERRLOG}"
iecho "Log file : ${ERRLOG}"

SFTPCDRINFO=/gfs_landing1/dtac/aepsftp/output/${BUSINESSDATE}/sftp_cdr_info_${BUSINESSDATE}.csv
CDRTMLOUT=/gfs_landing1/dtac/aepsftp/output/${BUSINESSDATE}/cdr_timeline_info_${BUSINESSDATE}.csv
SFTPLOG=/gfs_landing1/dtac/aepsftp/log/${BUSINESSDATE}

if ! [ -d ${SFTPLOG} ]
then
    mkdir ${SFTPLOG}
    chmod 777 ${SFTPLOG}
fi

echo "\"source_file_name\",\"source_datetime\",\"sftp_start\",\"sftp_end\",\"utility_start\",\"utility_end\",\"merge_file_name\",\"ods_start\",\"ods_end\"" > ${CDRTMLOUT}

setup_scroll_area
ps_start=1
ps_end=20
bugno=0
for feedstr in cdr_data_dtn cdr_odata_dtn cdr_return_dtn cdr_fill_fee_dtn cdr_ogft_dtn cdr_gft_dtn cdr_vou_dtn cdr_f_mon_dtn cdr_mon_dtn cdr_omon_dtn cdr_omgr_dtn cdr_mgr_dtn cdr_omms_dtn cdr_mms_dtn cdr_sms_dtn cdr_osms_dtn cdr_content_dtn cdr_ocontent_dtn cdr_orec_dtn cdr_rec_dtn
do
   # draw_progress_bar $(echo "(${ps_start}*100)/${ps_end}" | bc)
   # ProgressBar ${ps_start} ${ps_end} "Generating:: ${feedstr}"
    iecho "${feedstr} Generating...."
    indxLine=1

    tmp_cdr_ods_log_info=${SFTPLOG}/tmp_${feedstr}_sftp_log_info_${BUSINESSDATE}_$RANDOM.tmp
    errConrtoler $? tmp_sftp_cdr_log_info
    grep -i ${feedstr} ${ODSCDROUTPUT} > ${tmp_cdr_ods_log_info}
    errConrtoler $? grep_${feedstr}_${ODSCDROUTPUT}_${tmp_cdr_ods_log_info}
    
    cat ${tmp_cdr_ods_log_info} |
    while read line
    do
        #iecho ${line}
        dStrtUtil=$(echo "$line" | awk -F"," '{print $4}')
        errConrtoler $? 188
        dEndUtil=$(echo "$line" | awk -F"," '{print $5}')
        errConrtoler $? 190
        sMergFile=$(echo "$line" | awk -F"," '{print $6}')
        errConrtoler $? 192
        dStrtODS=$(echo "$line" | awk -F"," '{print $7}')
        errConrtoler $? 194
        dEndODS=$(echo "$line" | awk -F"," '{print $8}')
        errConrtoler $? 196
        maxNR=$(grep -i ${feedstr} ${SFTPCDRINFO} | wc -l)
        tmp_sftp_cdr_log_info=${SFTPLOG}/tmp_${feedstr}_sftp_log_info_${BUSINESSDATE}_$RANDOM.tmp

        grep -i ${feedstr} ${SFTPCDRINFO} | awk "NR>=${indxLine}" > ${tmp_sftp_cdr_log_info}
        errConrtoler $? grep_ ${feedstr}_ ${SFTPCDRINFO}_awk_NR_${indxLine}

        cat ${tmp_sftp_cdr_log_info} |
        while read sftpline
        do
            if [ ${indxLine} -gt ${maxNR} ]
            then
                err_overflow_message ${indxLine} ${maxNR} ${SFTPCDRINFO}
                exit 4
            fi
            sSrcName=$(echo $sftpline | awk -F"," '{print $3}' | awk -F'"' '{print $2}')
            errConrtoler $? 209
            dStrtSFTP=$(echo $sftpline | awk -F"," '{print $4}' | awk -F'"' '{print $2}')
             errConrtoler $? 211
            dEndSFTP=$(echo $sftpline | awk -F"," '{print $5}' | awk -F'"' '{print $2}')
             errConrtoler $? 213
    #echo "(${dSFTP})"i
            SFTPDate=$(date -d "$dStrtSFTP" +"%Y-%m-%d %H:%M:%S")
            ODSDate=$(date -d "$dStrtODS" +"%Y-%m-%d %H:%M:%S")
            UtilDate=$(date -d "$dStrtUtil" +"%Y-%m-%d %H:%M:%S")

            if [[ ${UtilDate} > ${SFTPDate} ]]
            then
                #echo "Util $UtilDate Date grate than sftp date $SFTPDate"
                #echo "\"${feedstr}\",\"${dStrtSFTP}\",\"${dEndSFTP}\",\"${dStrtUtil}\",\"${dEndUtil}\",\"${sMergFile}\",\"${dStrtODS}\",\"${dEndODS}\""
                echo "\"${sSrcName}\",\"\",\"${dStrtSFTP}\",\"${dEndSFTP}\",\"${dStrtUtil}\",\"${dEndUtil}\",\"${sMergFile}\",\"${dStrtODS}\",\"${dEndODS}\"" >> ${CDRTMLOUT}
                indxLine=$(echo ${indxLine} + 1 | bc)
            else
                #echo "Util $UtilDate Date less than sftp date $SFTPDate"
                break
            fi
        done
        rm -f ${tmp_sftp_cdr_log_info}
    done
    ps_start=$(echo ${ps_start} + 1)
    iecho "${feedstr} Completed."
    rm -f ${tmp_sftp_cdr_log_info}
done

iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
iecho "Output result: ${CDRTMLOUT}"
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"

