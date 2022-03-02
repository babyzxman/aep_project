#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Master_Sent_SMS.sh
# DESCRIPTION      :
# AUTHOR           : SumetS.
# CREATED DATE     : 2017-03-16
#-------------------------------------------------------------------------------------------------
# Parameter 1      : Data File name (Delimeter is '|' and no header file) has columns as belows [Required]
#                         Column 1     : MSISDN (Start with 0 or 66)                [Required]
#                                        Ex. 08XXXXXXXX or 668XXXXXXXX
#                         Column 2     : Language Type (E033=English Or E034=Thai)  [Optional]
#                         Column 3     : Message                                    [Required]
#                         Column 4     : Sender Name                                [Required]
# Parameter 2      : Log File name [Optional]
##################################################################################################

############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

## ======= Define Variables ======= ##
program_name=$(basename $0)  # script name.
sms_child_script_name="Send_SMS_To_SMSC.sh"
sms_lock_file="${ScriptPath}/SMS.LCK"

max_wait_loop=15      # Max wait loop to send SMS
sleep_time=20         # if some process sending SMS, need to sleep ${sleep_time} sec

Usage()
{
  echo "usage: ${program_name} <DataFileName[Required]> <LogFileName [Optional]>"
}

# Get parameter
if [ $# -eq 1 ] || [ $# -eq 2 ]
then
   sms_file="${1}"
   log_file="${2}"
else
   Usage
   exit 8
fi

if [ "z${log_file}" = "z" ]
then
   log_file="$(echo "${TempPath}"/LOGSMS.log | awk -F'.' -v date="$(date +"%Y%m%d")" '{print $1"_"date"."$2}')"
   log_file_detail=$(dirname ${log_file})/$(basename ${log_file}|awk -F'.' '{print "sms_"$1"."$2}')
else
   log_file_detail=$(dirname ${log_file})/$(basename ${log_file}|awk -F'.' '{print "sms_"$1"."$2}')
fi

if ! [ -e "${sms_lock_file}" ]
then
   iecho "ERR: CAN'T FOUND LOCK FILE ${sms_lock_file}" | tee -a ${log_file}
   iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${log_file}
   exit 8
fi

iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${log_file}
iecho "INF: SEND SMS START" | tee -a ${log_file}

for (( i=1; i<=${max_wait_loop}; i++ ))
do
   (
      flock -n 9 || exit 1
      ksh ${ScriptPath}/${sms_child_script_name} "${sms_file}" "${log_file_detail}"
      if [ $? -ne 0 ]
      then 
         exit 2
      fi
      sleep 10
   ) 9>${sms_lock_file}
   return_code=$?
   if [ ${return_code} -eq 1 ]
   then 
      iecho "INF: SOME PROCESS SENDING SMS, NEED TO SLEEP ${sleep_time} SEC" | tee -a ${log_file}
      sleep ${sleep_time}
   elif [ ${return_code} -eq 2 ]
   then
      iecho "ERR: CAN'T SEND SMS, SEE LOG FILE (${log_file_detail})" | tee -a ${log_file}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${log_file}
      exit 8
   else 
      iecho "INF: SEND SMS DONE, SEE LOG FILE (${log_file_detail})" | tee -a ${log_file}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${log_file}
      exit 0
   fi
done

iecho "ERR: CAN'T SEND SMS BECAUSE TIME OVER" | tee -a ${log_file}
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${log_file}
exit 8
