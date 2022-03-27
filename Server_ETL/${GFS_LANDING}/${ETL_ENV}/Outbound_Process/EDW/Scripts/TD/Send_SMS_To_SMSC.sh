#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Send_SMS_To_SMSC.sh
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

##### Declare Java path #####
#JAVA_HOME=/app/java/jdk1.8.0_121
#PATH=/app/java/jdk1.8.0_121/bin:$PATH
#smpp_path=/app/java/lib/smpp
JAVA_HOME=/gfs_landing1/dtac/Outbound_Process/EDW/Scripts/TD/javasms/jdk1.8.0_121
PATH=/gfs_landing1/dtac/Outbound_Process/EDW/Scripts/TD/javasms/jdk1.8.0_121/bin:$PATH
smpp_path=/gfs_landing1/dtac/Outbound_Process/EDW/Scripts/TD/javasms/lib/smpp

## ======= Define Variables ======= ##
program_name=$(basename $0)  # script name.

max_retry_time=3       # if can't send SMS it will be retry [${max_retry_time} - 1] times.
no_sms_per_time=10       # send sms ${no_sms_per_time} times then wait 1 sec.
sleep_time=1             # send sms ${no_sms_per_time} times then wait ${sleep_time} sec.
sleep_time_for_retry=1 # sleep time (sec) for retry 

Usage()
{
  echo "usage: ${program_name} <DataFileName[Required]> <LogFileName[Required]>"
}

# Get parameter
if [ $# -eq 2 ]
then
   sms_file=${1}
   log_file=${2}
else
   Usage
   exit 8
fi

# Check file existing or not
if ! [ -e "${sms_file}" ]
then
   iecho "ERR: CAN'T FOUND FILE ${sms_file} TO SEND SMS" >> ${log_file}
   iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> ${log_file}
   exit 8
fi

iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> ${log_file}
iecho "INF: START SEND SMS FROM FILE (${sms_file}) " >> ${log_file}

tmp_file="$(echo "${log_file}" | awk -F'.' 'BEGIN{srand()}{print $1"_"'$$'"_"int(rand()*1000000)"."$2}')"

tmp_sms_file="${TempPath}/$(basename ${tmp_file}|awk -F'.' '{print $1}').tmp"
iconv -f tis620 -t UTF-8 ${sms_file} >  ${tmp_sms_file}
if [ $? -ne 0 ]
then
   iecho "ERR: CAN'T CONVERT FILE (${sms_file}) TO UTF8" >> ${log_file}
   iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> ${log_file}
   exit 8
fi

no_sms=1  # counter number of SMS that sent

# Read content file
while read -r obj
do
   no_of_column=$(echo "${obj}" | awk -F'|' '{print NF}')

   # File shoud has 3 or 4 columns
   if [ ${no_of_column} -ne 3 ] && [ ${no_of_column} -ne 4 ]
   then
      iecho "ERR: FORMAT FILE (${sms_file}) IS INCORRECT" >> ${log_file}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> ${log_file}
      exit 8
   elif [ ${no_of_column} -eq 3 ]
   then
      msisdn="$(echo "${obj}" | awk -F'|' '{print $1}')"
      message="$(echo "${obj}" | awk -F'|' '{print $2}')"
      sender="$(echo "${obj}" | awk -F'|' '{print $3}')"
   elif [ ${no_of_column} -eq 4 ]
   then
      msisdn="$(echo "${obj}" | awk -F'|' '{print $1}')"
      message="$(echo "${obj}" | awk -F'|' '{print $3}')"
      sender="$(echo "${obj}" | awk -F'|' '{print $4}')"
   fi
   
   # Change format 0XXXXXXXXX to 66XXXXXXXXX
   msisdn="$(echo "${msisdn}"|nawk '{ if (substr($0,1,2) == "66"){print $0}else{print "66"substr($0,2)} }')"

   #remove <EOM> from sender
   sender="$(echo "${sender}" | sed 's/<EOM>//')"

   iecho "INF: SEND SMS NO.${no_sms} START" >> ${log_file}

   # send sms, if can't send SMS it will be retry [${max_retry_time} - 1] times.
   for ((i=1; i <= ${max_retry_time}; i++))
   do
      # send sms to SMSC by java
      cd ${smpp_path} #change directory to path SMPP config 
      java -jar smppclient.jar -dest "${msisdn}" -message "${message}" -sender "${sender}"  >>${tmp_file} 2>&1
     
      # send sms fail, then retry
      if [ $? -ne 0 ]
      then
         if [ $i -eq ${max_retry_time} ]
         then
            iecho "ERR: CAN'T SEND SMS NO.${no_sms} TO SMSC, SEE LOG FILE (${tmp_file})" >> ${log_file} 
            iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> ${log_file}
            exit 8
         fi
         iecho "WRN: NO OF RETRY = ${i}" >> ${log_file}
         sleep ${sleep_time_for_retry}
      # send sms success
      else 
         iecho "INF: SEND SMS NO.${no_sms} DONE" >> ${log_file}
         rm -f ${tmp_file}
	 break
      fi
   done

   # send sms ${no_sms_per_time} times then wait ${sleep_time} sec.
   let "check_wait_flag=${no_sms} % ${no_sms_per_time}"
   if [ ${check_wait_flag} -eq 0 ]
   then
      iecho "INF: SLEEP ${sleep_time} SEC" >> ${log_file}
      sleep ${sleep_time}
   fi

   let "no_sms=${no_sms}+1"
      
done < "${tmp_sms_file}"

rm -f ${tmp_file}

iecho "INF: END SEND SMS" >> ${log_file}
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> ${log_file}

exit 0
