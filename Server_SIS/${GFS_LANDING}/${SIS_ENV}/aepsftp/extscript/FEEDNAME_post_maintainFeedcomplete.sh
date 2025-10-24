############################################################################################################################
#   ALL VARIABLE CAN DERIVED FROM MAIN SCRIPTS
#   SCRIPTS MUST RETURN POST_SCRIPT_MESSAGE
#       1. If success will return "SUCCESS"
#       2. Otherwise can return other string
#   All log file should extend from ${log_detail}.${POST_SCRIPT}
############################################################################################################################
#   OBJECTIVE
#   Script will maintain archive feedcomplete.
############################################################################################################################
BUDATE_PREV1D=$(date "-d ${BUDATE} -1 day" +%Y%m%d)
BUDATE_PREV2D=$(date "-d ${BUDATE} -2 day" +%Y%m%d)
BUDATE_PREV3D=$(date "-d ${BUDATE} -3 day" +%Y%m%d)
BUDATE_PREV4D=$(date "-d ${BUDATE} -4 day" +%Y%m%d)
BUDATE_PREV5D=$(date "-d ${BUDATE} -5 day" +%Y%m%d)

grep -v -e "^${BUDATE}|" -e "^${BUDATE_PREV1D}|" -e"^${BUDATE_PREV2D}|" -e"^${BUDATE_PREV3D}|" -e"^${BUDATE_PREV4D}|" -e"^${BUDATE_PREV5D}|" ${log_feed_sftp_success} >> ${log_feed_sftp_success}.archive.00
grep    -e "^${BUDATE}|" -e "^${BUDATE_PREV1D}|" -e"^${BUDATE_PREV2D}|" -e"^${BUDATE_PREV3D}|" -e"^${BUDATE_PREV4D}|" -e"^${BUDATE_PREV5D}|" ${log_feed_sftp_success} >> ${log_detail}.${POST_SCRIPT}.feedcomplete
if [ $? -eq 0 ];then
    mv ${log_detail}.${POST_SCRIPT}.feedcomplete ${log_feed_sftp_success}
fi
MAINTAIN_ARCHIVE_STTS="SUCCESS"
############################################################################################################################
# POST_SCRIPT_MESSAGE Require to check external execute success or not,
#                     If success, please set POST_SCRIPT_MESSAGE="SUCCESS"
#                     If have error, can be set any text 
############################################################################################################################
if [ "${MAINTAIN_ARCHIVE_STTS}" != "SUCCESS" ];then
    POST_SCRIPT_MESSAGE="ERROR: Cannot maintain archive feedcomplete"
else
    POST_SCRIPT_MESSAGE="SUCCESS"
fi

