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
#Batch_ExtStopBill_YYYYMMDD
Date_file=${echo ${SRC_DATA_FILENAME} | cut -c 25-26}

if [ "${Date_file}" = "30" ];then
		if [ ! -f ${SRC_DATA_PATHNAME}/${SRC_DATA_FILENAME}${SRC_CONTROL_EXTNAME} ];then
    		> ${SRC_DATA_PATHNAME}/${SRC_DATA_FILENAME}${SRC_CONTROL_EXTNAME}
			> ${TGT_DATA_PATHNAME}/${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME}
    			if [ $? -eq 0 ];then
        			TOUCH_STTS="SUCCESS"
   		 	else
        			TOUCH_STTS="FALSE"
    			fi
		fi

	elif [ "${Date_file}" = "31" ];then
		if [ ! -f ${SRC_DATA_PATHNAME}/${SRC_DATA_FILENAME}${SRC_CONTROL_EXTNAME} ];then
    		> ${SRC_DATA_PATHNAME}/${SRC_DATA_FILENAME}${SRC_CONTROL_EXTNAME}
			> ${TGT_DATA_PATHNAME}/${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME}
    			if [ $? -eq 0 ];then
        			TOUCH_STTS="SUCCESS"
    				else
        			TOUCH_STTS="FALSE"
    			fi
		fi

		elif [ "${Date_file}" = "01" ];then
			if [ ! -f ${SRC_DATA_PATHNAME}/${SRC_DATA_FILENAME}${SRC_CONTROL_EXTNAME} ];then
    			> ${SRC_DATA_PATHNAME}/${SRC_DATA_FILENAME}${SRC_CONTROL_EXTNAME}
				> ${TGT_DATA_PATHNAME}/${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME}
    				if [ $? -eq 0 ];then
        				TOUCH_STTS="SUCCESS"
    					else
        				TOUCH_STTS="FALSE"
    				fi
			fi
    else
        TOUCH_STTS="NOT GEN FILE 0 BYTE"
    fi
fi
############################################################################################################################
# POST_SCRIPT_MESSAGE Require to check external execute success or not,
#                     If success, please set POST_SCRIPT_MESSAGE="SUCCESS"
#                     If have error, can be set any text
############################################################################################################################
if [ "${TOUCH_STTS}" != "SUCCESS" ];then
	if [ "${TOUCH_STTS}" = "NOT GEN FILE 0 BYTE" ];then
    		POST_SCRIPT_MESSAGE="NOT GEN FILE 0 BYTE"
	else
		POST_SCRIPT_MESSAGE="ERROR: Cannot touch file 0 byte"
	fi
else
    POST_SCRIPT_MESSAGE="SUCCESS"
fi

