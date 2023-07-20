#!/bin/ksh
######################################################################################################
## SCRIPT NAME  : Decrypt_File_T_SUBSCRIBER_SURVEY.sh
## DESCRIPTION  : Decrypt source file for T_SUBSCRIBER_SURVEY_YYYYMMDD_HHMMSS.txt.gpg
##              : No Decrypt source file for T_SUBSCRIBER_SURVEY_YYYYMMDD_HHMMSS.txt.gpg.sync
######################################################################################################

################################################################
# Define Global Function
################################################################

iecho()
{
  echo "`date +[%Y-%m-%d][%H:%M:%S]`: $@"
}

Usage()
{
  iecho "usage: ksh Decrypt_File_T_SUBSCRIBER_SURVEY.sh [BD]"
}

skip()
{
  iecho "skip: File Decrypt_File_T_SUBSCRIBER_SURVEY.sh [BD]"
}


##---------------------------------
## Define Variables 
##---------------------------------

if [ $# -le 1 ]
then
  BD=$1
  skip=$2
else
  Usage
  exit 1
fi

if [ ${skip} ]
then
  skip
  exit 0
fi

InputPath=`echo /gfs_landing1/SRC_DATA/CMPGN/NPS/${BD}`
#full_name=`echo ${InputPath}/T_SUBSCRIBER_SURVEY_[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]*.txt.gpg`
#full_name_sync=`echo ${InputPath}/T_SUBSCRIBER_SURVEY_[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]*.txt.gpg.sync`

T_FullFileName=`echo ${InputPath}/T_SUBSCRIBER_SURVEY_[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]*.txt.gpg`
T_FullSyncName=`echo ${InputPath}/T_SUBSCRIBER_SURVEY_[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]*.txt.gpg.sync`

FullFileName=`echo ${T_FullFileName} | sed 's/.gpg//g'`
#FullSyncName=`echo ${T_FullSyncName} | sed 's/.gpg//g'`
FullSyncName=`echo ${T_FullSyncName} `
FileName=`echo ${FullFileName} | awk -F"/" '{print $NF}' | sed 's/.gpg//g'`
#SyncName=`echo ${FullSyncName} | awk -F"/" '{print $NF}' | sed 's/.gpg//g'`
SyncName=`echo ${FullSyncName} | awk -F"/" '{print $NF}' `

log_name=$(basename "$T_FullFileName" | cut -d. -f1)
log_file="${InputPath}/log_${log_name}.log"

for filename in $T_FullFileName 
do

file_name=`echo ${filename} | awk -F"/" '{print $NF}'`
DecryptFile=$(echo "${filename}" |sed 's/.gpg//g')

iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
iecho "  Decrypt source file ${file_name}"
iecho "  Parameter:"
iecho "  Input path -> ${InputPath}"
iecho "  Business date -> ${BD}"

##---------------------------------
## Define Function
##---------------------------------
#gpg --output ${DecryptFile} --batch --yes --passphrase aepuser@dtac --decrypt ${filename}
gpg --output ${DecryptFile} --batch --yes --passphrase aepuser@dtac --decrypt ${filename} > ${log_file} 2>&1

RETURN_CODE=$?

#echo $RETURN_CODE

if [ ${RETURN_CODE} -eq 0 ]
then
  chmod 777 ${DecryptFile}
  DecryptFileName=`echo ${DecryptFile} | awk -F"/" '{print $NF}'`
  iecho "  Target file -> ${DecryptFileName}"
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
fi

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: gpg file (${file_name}) Fail" 
  iecho "ERR: log (${log_file})"
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
exit 1 
fi

done

ACTIVITY_COUNT=`wc -l ${FullFileName} | tail -1 | awk '{print$1}'`
RECORD_COUNT=`expr $ACTIVITY_COUNT - 1`
Sync_ROWs=`awk -F'|' '{print $2}' ${FullSyncName} | sed 's/\r$//'`


if [ $RECORD_COUNT -ne $Sync_ROWs ]
then
  iecho "ERR: Data and Sync not match!"
  iecho "ERR: File ${FileName} ${RECORD_COUNT} Rows"
  iecho "ERR: Sync ${SyncName} ${Sync_ROWs} Rows"
exit 1
fi

rm -f ${log_file}

echo "OK|0 - Set Pattern file success."
exit 0
