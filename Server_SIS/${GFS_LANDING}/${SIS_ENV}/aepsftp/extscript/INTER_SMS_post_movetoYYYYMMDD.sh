############################################################################################################################
#   ALL VARIABLE CAN DERIVED FROM MAIN SCRIPTS
#   SCRIPTS MUST RETURN POST_SCRIPT_MESSAGE
#       1. If success will return "SUCCESS"
#       2. Otherwise can return other string
#   All log file should extend from ${log_detail}.${POST_SCRIPT}
############################################################################################################################
#   OBJECTIVE
#   Script will move file from general path to YYYYMMDD by getting YYYYMMDD from file created date
#   The logic has following from Nickel4:/PROD/canopus4/usr/users/etluser/Project/CDR/Scripts/MoveSrcIntrSmsMtc.sh
############################################################################################################################

DATE_YYYY=$(echo ${BUDATE} | cut  -c1-4)
DATE_MM=$(echo ${BUDATE} | cut  -c5-6)
DATE_DD=$(echo ${BUDATE} | cut  -c7-8)

cd ${TGT_DATA_PATHNAME}
ls -la --time-style=long-iso ${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME} | grep " ${DATE_YYYY}-${DATE_MM}-${DATE_DD} [0-9][0-9]:[0-9][0-9]" > ${log_detail}.${POST_SCRIPT}.listbdfile
mkdir -p ${TGT_DATA_PATHNAME}/${BUDATE}
MOVE_STTS="SUCCESS"
while read rline
do
    filename=$(echo "${rline}" | awk '{print $8}')
    mv ${filename} ${TGT_DATA_PATHNAME}/${BUDATE}
    if [ $? -ne 0 ];then
        MOVE_STTS="FAILED"
        iecho "ERROR: Cannot mv ${filename} ${TGT_DATA_PATHNAME}/${BUDATE}" 
    fi
done < ${log_detail}.${POST_SCRIPT}.listbdfile

############################################################################################################################
# POST_SCRIPT_MESSAGE Require to check external execute success or not,
#                     If success, please set POST_SCRIPT_MESSAGE="SUCCESS"
#                     If have error, can be set any text 
############################################################################################################################
if [ "${MOVE_STTS}" != "SUCCESS" ];then
    POST_SCRIPT_MESSAGE="Some file cannot move to folder ${BUDATE}"
else
    POST_SCRIPT_MESSAGE="SUCCESS"
fi

