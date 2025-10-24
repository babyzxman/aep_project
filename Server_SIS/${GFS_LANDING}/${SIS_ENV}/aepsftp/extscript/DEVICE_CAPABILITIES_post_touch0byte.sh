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
    #Device_Capabilities-dtac_th-2020100701-??????
    echo "tac;device_make;device_model;device_hierarchy_class;device_hierarchy_group;device_hierarchy_type;os_name;ota_certified;ota_protocols;3g;network_protocols;network_frequency_bands;hsdpa_maximum_download_rate;hsupa_maximum_upload_rate;bluetooth;wlan;wimax;gps;nfc;camera;display_primary_color;display_primary_size;display_primary_touch_screen;cpu_type;input_methods;messaging_features;mms;mms_max_size;email;email_features;browser_features;video_call;video_streaming;audio_formats;audio_player;java;java_features;dual_sim;media_features;sim_format" > ${TGT_DATA_PATHNAME}/Device_Capabilities-dtac_th_${BUDATE}01_ContactStatus-000000${SRC_DATA_EXTNAME}
    if [ $? -ne 0 ];then
        TOUCH_STTS="FALSE"
    fi
    #Device_Capabilities-dtac_th-2020093001-231502.ctl
    #DATADATE=20200930
    #STARTDTTM=20200930231502
    #DATFILENROWS=256845
    #DATFILESIZE=68318554
    #DATFILE=/data/adm/dwh/20200930/Device_Capabilities-dtac_th-2020093001-231502.csv
    #CTLFILE=/data/adm/dwh/20200930/LOG/Device_Capabilities-dtac_th-2020093001-231502.ctl
    echo "DATADATE=${BUDATE}" > ${TGT_CONTROL_PATHNAME}/Device_Capabilities-dtac_th_${BUDATE}01_ContactStatus-000000${SRC_CONTROL_EXTNAME}
    echo "STARTDTTM=${BUDATE}000000" >> ${TGT_CONTROL_PATHNAME}/Device_Capabilities-dtac_th_${BUDATE}01_ContactStatus-000000${SRC_CONTROL_EXTNAME}
    echo "DATFILENROWS=0" >> ${TGT_CONTROL_PATHNAME}/Device_Capabilities-dtac_th_${BUDATE}01_ContactStatus-000000${SRC_CONTROL_EXTNAME}
    echo "DATFILESIZE=545"  >> ${TGT_CONTROL_PATHNAME}/Device_Capabilities-dtac_th_${BUDATE}01_ContactStatus-000000${SRC_CONTROL_EXTNAME}
    echo "DATFILE=${TGT_DATA_PATHNAME}/Device_Capabilities-dtac_th_${BUDATE}01_ContactStatus-000000${SRC_DATA_EXTNAME}"   >> ${TGT_CONTROL_PATHNAME}/Device_Capabilities-dtac_th_${BUDATE}01_ContactStatus-000000${SRC_CONTROL_EXTNAME}
    echo "CTLFILE=${TGT_CONTROL_PATHNAME}/Device_Capabilities-dtac_th_${BUDATE}01_ContactStatus-000000${SRC_CONTROL_EXTNAME}" >> ${TGT_CONTROL_PATHNAME}/Device_Capabilities-dtac_th_${BUDATE}01_ContactStatus-000000${SRC_CONTROL_EXTNAME}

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


