############################################################################################################################
#   ALL VARIABLE CAN DERIVED FROM MAIN SCRIPTS
#   SCRIPTS MUST RETURN POST_SCRIPT_MESSAGE
#       1. If success will return "SUCCESS"
#       2. Otherwise can return other string
#   All log file should extend from ${log_detail}.${POST_SCRIPT}
############################################################################################################################
#   OBJECTIVE
#   touch file 0 byte for each day
############################################################################################################################
TOUCH_STTS="SUCCESS"
#DIGITAL_PRODUCT_KPI_<YYYYMMDD>
if [ ! -f ${TGT_DATA_PATHNAME}/${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME} ];then
    > ${TGT_DATA_PATHNAME}/${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME}
    if [ $? -eq 0 ];then
        TOUCH_STTS="SUCCESS"
    else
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

