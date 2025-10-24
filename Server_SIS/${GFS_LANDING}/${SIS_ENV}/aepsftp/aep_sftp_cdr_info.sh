#!/bin/bash
#aep_sftp_cdr.sh
##################################################################################################
#
# DESCRIPTION  : 
# AUTHOR       :  
# CREATED DATE :  
# USAGE        : 
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION

helpFnc()
{
   echo ""
   echo "Usage: $0 -feed FEEDNAME -bd BUSINESSDATE "
   echo -e "\t-feed The feed name of job."
   echo -e "\t-bd Business date, format:YYYYMMDD."
   exit 1 # Exit script after printing help
}

iecho()
{
    echo "[$(date +"%Y-%m-%d %H:%M:%S")] : $1"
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

AEPSFTPPATH=/gfs/landing/dtac/aepsftp
SFTPLOG=/var/log/aepsftp/log_process/${BUSINESSDATE}
SFTPfeedcomlPath=${AEPSFTPPATH}/feedcomplete
SFTPOUTPATH=${AEPSFTPPATH}/output/${BUSINESSDATE}

if ! [ -d ${SFTPOUTPATH} ]
then 
    mkdir ${SFTPOUTPATH}
    chmod 777 ${SFTPOUTPATH}
fi

SFTPOUTOUT=${SFTPOUTPATH}/sftp_cdr_info_${BUSINESSDATE}.csv

if [ -f ${SFTPOUTOUT} ]
then
    rm -f ${SFTPOUTOUT}
fi

iecho "+++++++++++++++++++++++++++++++++++++++++++++++"
iecho "Start get CDR SFTP log files on ${BUSINESSDATE}."
iecho "+++++++++++++++++++++++++++++++++++++++++++++++"

totalsftpfile=0
#indxstrtline=1
#indxendline=1
for feed in cdr_data_dtn cdr_odata_dtn cdr_return_dtn cdr_fill_fee_dtn cdr_ogft_dtn cdr_gft_dtn cdr_vou_dtn cdr_f_mon_dtn cdr_mon_dtn cdr_omon_dtn cdr_omgr_dtn cdr_mgr_dtn cdr_omms_dtn cdr_mms_dtn cdr_sms_dtn cdr_osms_dtn cdr_content_dtn cdr_ocontent_dtn cdr_orec_dtn cdr_rec_dtn
do
    indxstrtline=1
    indxendline=1
    roundno=1
    FEEDNAME=$(echo $feed | tr '[:lower:]' '[:upper:]')

    feedcompleteLog=${SFTPfeedcomlPath}/${FEEDNAME}.listfile

    tmp_get_cdr_source_file=${SFTPLOG}/tmp_get_cdr_source_file_${BUSINESSDATE}_$RANDOM.tmp
    grep -i ${BUSINESSDATE} ${feedcompleteLog} > ${tmp_get_cdr_source_file}

    Log_SFTP_File_Name=${SFTPLOG}/${FEEDNAME}_${BUSINESSDATE}.log

    grep -in 'Transferring data file [0-9][0-9]* files' ${Log_SFTP_File_Name} |
    while read inf
    do
        LineStart=$(echo ${inf} | awk -F":" '{print $1}')
        LineEnd=$(echo "${LineStart} + 4" | bc)
        numbfile=$(echo ${inf} | awk '{print $5}')
        indxendline=$(echo ${indxstrtline} + ${numbfile} -1 | bc)
        #echo "${indxstrtline}, ${indxendline}"
        cdr_source_name=$(awk "NR>=${indxstrtline}&&NR<=${indxendline}" ${tmp_get_cdr_source_file} | awk -F"|" '{print $2"|"$3}' | awk '{printf "%s|",$0} END {print ""}' | sed s/\|$//g )
        sftp_strt_dttm=$(echo ${inf} | egrep -o -e '\[[0-9]{4}\-[0-9]{2}\-[0-9]{2}\]\[[0-9]{2}:[0-9]{2}:[0-9]{2}\]' | sed 's/\[//g' | sed 's/\]/ /g' | awk '{$1=$1};1')
        sftp_end_dttm=$(awk "NR==${LineEnd}" ${Log_SFTP_File_Name} | egrep -o -e '\[[0-9]{4}\-[0-9]{2}\-[0-9]{2}\]\[[0-9]{2}:[0-9]{2}:[0-9]{2}\]' | sed 's/\[//g' | sed 's/\]/ /g' | awk '{$1=$1};1')
        iecho "SFTP Log: ${FEEDNAME} => Round:$roundno, Start: ${sftp_strt_dttm}, End: ${sftp_end_dttm},  Total ${numbfile} files"
        echo "\"${FEEDNAME}\",\"${BUSINESSDATE}\",\"${cdr_source_name}\",\"${sftp_strt_dttm}\",\"${sftp_end_dttm}\",\"$(date +"%Y-%m-%d %H:%M:%S")\"" >> ${SFTPOUTOUT}
        totalsftpfile=$(echo "${totalsftpfile} + ${numbfile}" | bc)
        indxstrtline=$(echo ${indxendline} + 1 | bc)
        roundno=$(echo $roundno + 1 | bc)
    done
done

# (IFS=","; printf '%s\n' "${headers[*]}")
rm -f ${tmp_get_cdr_source_file}

chmod 775 ${SFTPOUTOUT}

iecho "+++++++++++++++++++++++++++++++++++++++++++++++"
iecho "Total SFTP: ${totalsftpfile} files."
iecho "+++++++++++++++++++++++++++++++++++++++++++++++"


exit 0
 
