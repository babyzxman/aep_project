############################################################################################################################
#   ALL VARIABLE CAN DERIVED FROM MAIN SCRIPTS
#   SCRIPTS MUST RETURN POST_SCRIPT_MESSAGE
#       1. If success will return "SUCCESS"
#       2. Otherwise can return other string
#   All log file should extend from ${log_detail}.${POST_SCRIPT}
############################################################################################################################
#   OBJECTIVE
#   touch file 0 byte if source not found
############################################################################################################################
xSTATUS="SUCCESS"

cd ${TGT_DATA_PATHNAME}
latest_file=$(ls -1 ${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME} | tail -1)
mv ${latest_file} ${latest_file}.latest
rm ${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME}

if [ $(ls -1  ${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME}* | wc -l) -eq 1 ];then
    mv ${latest_file}.latest DIM_MAIN_PKG_${BUDATE}${SRC_DATA_EXTNAME}
else
    xSTATUS="FAILED"
fi
############################################################################################################################
# POST_SCRIPT_MESSAGE Require to check external execute success or not,
#                     If success, please set POST_SCRIPT_MESSAGE="SUCCESS"
#                     If have error, can be set any text
############################################################################################################################
if [ "${xSTATUS}" != "SUCCESS" ];then
    POST_SCRIPT_MESSAGE="ERROR: Cannot touch file 0 byte"
else
    POST_SCRIPT_MESSAGE="SUCCESS"
fi

