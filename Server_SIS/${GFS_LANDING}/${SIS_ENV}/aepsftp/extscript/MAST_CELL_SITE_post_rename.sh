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
#${log_detail}.listgetdatafile
RENAME_STTS="SUCCESS"

cd ${TGT_DATA_PATHNAME}
if [ ! -s ${log_detail}.listgetdatafile ]; then
        RENAME_STTS="FAILED"
else
        if [ ! -d original ]; then
                mkdir original
        fi

        cat ${log_detail}.listgetdatafile | \
        while read rline
        do
                org_filename=$(basename ${rline})
                #filename=`echo $org_filename |cut -f1 -d.`
                #fileext=`echo $org_filename |cut -f2 -d.`
                #cp ${org_filename} ${filename}_${BUDATE}.${fileext}
                cp ${org_filename} mast_cell_site_00_01.csv
                if [ $? -ne 0 ];then
                        RENAME_STTS="FAILED"
                else
                        mv ${org_filename} original/
                fi
        done
        cd -
fi

############################################################################################################################
# POST_SCRIPT_MESSAGE Require to check external execute success or not,
#                     If success, please set POST_SCRIPT_MESSAGE="SUCCESS"
#                     If have error, can be set any text
############################################################################################################################
if [ "${RENAME_STTS}" != "SUCCESS" ];then
	POST_SCRIPT_MESSAGE="ERROR: Cannot rename ${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME} to ${YYYYMMDDHHMMSS}_${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME}"
else
	POST_SCRIPT_MESSAGE="SUCCESS"
fi
echo "RENAME_STTS: $RENAME_STTS"
echo "POST_SCRIPT_MESSAGE: $POST_SCRIPT_MESSAGE"
