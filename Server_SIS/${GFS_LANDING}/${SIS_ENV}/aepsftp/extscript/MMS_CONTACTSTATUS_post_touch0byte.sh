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
TOUCH_STTS="SUCCESS"

if [ ${no_of_source:-0} -eq 0 ];then
    #<YYYYMMDD>_*ContactStatus*
    > ${TGT_DATA_PATHNAME}/${BUDATE}_Dummy_ContactStatus_touch0byte${SRC_DATA_EXTNAME}
    if [ $? -ne 0 ];then
        TOUCH_STTS="FALSE"
    fi
    #20200930_CM-2090027_OF-209000000083_ContactStatus_1.sync
    #20200930_CM-2090027_OF-209000000083_ContactStatus_1.dat|131
    echo "${BUDATE}_Dummy_ContactStatus_touch0byte${SRC_DATA_EXTNAME}|0" > ${TGT_DATA_PATHNAME}/${BUDATE}_Dummy_ContactStatus_touch0byte${SRC_CONTROL_EXTNAME}
    if [ $? -ne 0 ];then
        TOUCH_STTS="FALSE"
    fi
fi
############################################################################################################################
# POST_SCRIPT_MESSAGE Require to check external execute success or not,
#                     If success, please set POST_SCRIPT_MESSAGE="SUCCESS"
#                     If have error, can be set any text
############################################################################################################################
if [ "${TOUCH_STTS}" != "SUCCESS" ];then
    POST_SCRIPT_MESSAGE="ERROR: Cannot touch file 0 byte"
else
    POST_SCRIPT_MESSAGE="SUCCESS"
fi

