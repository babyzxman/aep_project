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
hr="$(date +%k)"
if [ $hr -le 8 ]; then
   rnd='r1'
elif [ $hr -le 10 ]; then
   rnd='r2'
elif [ $hr -le 12 ]; then
   rnd='r3'
elif [ $hr -le 14 ]; then
   rnd='r4'
elif [ $hr -le 16 ]; then
   rnd='r5'
else
   rnd='r6'
fi
echo "Schedule HR: $hr"
echo "Round: $rnd"

cd ${TGT_DATA_PATHNAME}
str_prefix=`echo ${SRC_DATA_PATHNAME} |nawk -F'/' '{print $NF}'`
if [ ! -s ${log_detail}.listgetdatafile ]; then
	touch ${BUDATE}_${str_prefix}_TARGET_SUBR_${rnd}_01.dat
        chmod 744 ${BUDATE}_${str_prefix}_TARGET_SUBR_${rnd}_01.dat
	if [ $? -ne 0 ];then
		RENAME_STTS="FAILED"
	fi
else
	if [ ! -d original ]; then
   	   mkdir original
	fi
        fcmd=${str_prefix}_command.txt; > $fcmd
        echo "cd ${SRC_DATA_PATHNAME}
if [ ! -d ./backup ];
then
  mkdir ./backup
fi
if [ ! -d ./backup/${BUDATE} ];
then
  mkdir ./backup/${BUDATE}
fi
" >> $fcmd
	
	cat ${log_detail}.listgetdatafile | \
	while read rline
	do
		org_filename=$(basename ${rline})
                filename=`echo $org_filename |cut -f1 -d.`
		#cp ${org_filename} ${BUDATE}_${org_filename}
		cp ${org_filename} ${BUDATE}_${str_prefix}_${filename}_${rnd}_01.dat
                dos2unix ${BUDATE}_${str_prefix}_${filename}_${rnd}_01.dat
		if [ $? -ne 0 ];then
			RENAME_STTS="FAILED"
		else
			mv ${org_filename} original/${str_prefix}_${org_filename}
                        echo "mv ${org_filename} ./backup/${BUDATE}/${org_filename}" >> $fcmd
		fi
	done
        ssh ${SRC_HOST_CONFIG_EVAL} < $fcmd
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
