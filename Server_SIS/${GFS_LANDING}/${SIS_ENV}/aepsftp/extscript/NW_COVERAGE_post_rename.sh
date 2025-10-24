
############################################################################################################################
#   ALL VARIABLE CAN DERIVED FROM MAIN SCRIPTS
#   SCRIPTS MUST RETURN POST_SCRIPT_MESSAGE
#       1. If success will return "SUCCESS"
#       2. Otherwise can return other string
#   All log file should extend from ${log_detail}.${POST_SCRIPT}
############################################################################################################################
#   OBJECTIVE
#   Rename file to original source name
############################################################################################################################

#Input: NW_COVERAGE*_01.dat
#Output: NW_COVERAGE*.txt
RENAME_STTS=""
cd ${TGT_DATA_PATHNAME}
newfilename=$(echo "${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME}" | sed 's/_01.dat$/.txt/g')
cp ${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME} ${newfilename}
if [ $? -eq 0 ];then
    RENAME_STTS="SUCCESS"
fi

############################################################################################################################
# POST_SCRIPT_MESSAGE Require to check external execute success or not,
#                     If success, please set POST_SCRIPT_MESSAGE="SUCCESS"
#                     If have error, can be set any text
############################################################################################################################
if [ "${RENAME_STTS}" != "SUCCESS" ];then
    POST_SCRIPT_MESSAGE="ERROR: Cannot rename ${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME} to ${newfilename}"
else
    POST_SCRIPT_MESSAGE="SUCCESS"
fi

