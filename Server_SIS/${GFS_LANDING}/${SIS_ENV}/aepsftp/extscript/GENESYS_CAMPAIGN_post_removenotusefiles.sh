############################################################################################################################
#   ALL VARIABLE CAN DERIVED FROM MAIN SCRIPTS
#   SCRIPTS MUST RETURN POST_SCRIPT_MESSAGE
#       1. If success will return "SUCCESS"
#       2. Otherwise can return other string
#   All log file should extend from ${log_detail}.${POST_SCRIPT}
############################################################################################################################
#   OBJECTIVE
#   Remove not use file from target path
############################################################################################################################
cd ${TGT_DATA_PATHNAME}
notusefiles=("LOYALTY_*_WELCOME UPSELL_*_MNP_PORT")
for f in ${notusefiles}; do
  list=$(ls *${f}*.txt 2>&1)
  if [[ $list == *"No such file"* ]]; then
    echo $list
  else
    for file in ${list}; do
      echo "REMOVE ${file} PROCESSING"
      if rm ${file} ; then
        echo "REMOVE ${file} SUCCESS"
      else
        echo "REMOVE ${file} FAILED"
      fi
    done
  fi
done
cd -
############################################################################################################################
# POST_SCRIPT_MESSAGE Require to check external execute success or not,
#                     If success, please set POST_SCRIPT_MESSAGE="SUCCESS"
#                     If have error, can be set any text
############################################################################################################################
POST_SCRIPT_MESSAGE="PROCESSING DONE"
# if [ "${REMOVE_STTS}" != "SUCCESS" ];then
#     POST_SCRIPT_MESSAGE="ERROR: Cannot remove file"
# else
#     POST_SCRIPT_MESSAGE="SUCCESS"
# fi