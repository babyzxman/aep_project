#!/bin/bash
####################################################################################################
## SCRIPT NAME  : prepare_trns_se_1st.sh
## DESCRIPTION  : Scripts to prepare source file for AR_LOG_TRX_DETAIL
###################################################################################################

##---------------------------------
## Define Variables 
##---------------------------------

index=1
while [ ${index} -le $# ]; do
  eval "CMD=\${$index}"
  index=$((index+1))
  case "${CMD}" in
    "-feed"    ) eval "FEEDNAME_INPUT=\${$index}";    index=$((index+1)) ;;
    "-feedlist") eval "FEEDLIST_INPUT=\${$index}";    index=$((index+1)) ;;
    "-bd")       eval "BU_DATE_INPUT=\${$index}";            index=$((index+1)) ;;
    "-config"  ) eval "CONFIG_INPUT=\${$index}";      index=$((index+1)) ;;
    "-s3_input") eval "S3_INPUT=\${$index}";          index=$((index+1)) ;;
    "-s3_output")eval "S3_OUTPUT=\${$index}";         index=$((index+1)) ;;
    "-pattern")eval "PATTERN=\${$index}";         index=$((index+1)) ;;
  esac
done

if [ $# -ne 1 ]
then
  echo "usage: prepare_trns_se_1st.sh  [InputPath]"
  exit 1
fi

finalize() {
  status=$?
  if [ $status -eq 0 ]; then
    DEST_BUCKET=$(echo "$S3_OUTPUT" | awk -F/ '{print $3}')
      # Extract the path after bucket
    RELATIVE_PATH=$(echo "$S3_OUTPUT" | cut -d'/' -f4-)
    MC_PATH="s3-bde-ne/${BUCKET}/${RELATIVE_PATH}"
    mc mv -r --insecure $NEW_PATH $MC_PATH
    # e.g., upload success log
  else
    echo "[FINALIZE] ❌ Failure: do common action"
    rm -f $NEW_PATH
    # e.g., cleanup temp files or send alert
  fi
  exit $status
}
trap finalize EXIT

mc alias set s3-bde-ne https://itdp-s3-ne.dtacnetwork.co.th:9000/ 60S247SDR4JYA9CTJ2WPGL2MLV36TI4LZBS WH3TJ16Y4Q95J5QWICKM25ZIG61SOL1QH8VRG3 --insecure

BUCKET=$(echo "$S3_INPUT" | awk -F/ '{print $3}')
# Extract the path after bucket
RELATIVE_PATH=$(echo "$S3_INPUT" | cut -d'/' -f4-)
MC_PATH="s3-bde-ne/${BUCKET}/${RELATIVE_PATH}"
NEW_PATH="${S3_INPUT/s3a:\/\/prd-lh-stream2//workspace}"

mc find --insecure "$MC_PATH" --name "$PATTERN" \
  --exec "mc cp -q --insecure {} \"$NEW_PATH/\""

InputPath=NEW_PATH
TempPath="/workspace/edge1/dtac/loaderUtil/working/tmp_$$"
mkdir -p ${TempPath}

##---------------------------------
## Define Function
##---------------------------------
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo "Prepare step to uncompress and add new column"
echo "  Parameter:"
echo "    Input path -> ${InputPath}"
echo "    Temp path  -> ${TempPath}"
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
for file in `ls ${InputPath}/TRN_1_*.txt`
do 
  tmpfilename=`echo $(basename "${file}") `
  header=`head -1 ${file} | awk -F'|' '{print $1"|"$2"|"$3"|"$4"|"$5"|"$6"|"$7$8}' ` # 8 Fields
  tailer=`tail -1 ${file}` # 3 Fields
  added="|${header}|${tailer}|"

  cat ${file} | awk -F'|' '{print $1"|"$2"|"$3"|"$4$5"|"$6"|"$7"|"$8"|"$9"|"$10"|"$11"|"$12}' | sed s/$/${added}/ > ${TempPath}/${tmpfilename}
  if [ $? -ne 0 ]
  then
    echo  "ERROR: file [${file}] fail"
    exit 1
  fi
done

for file in `ls ${TempPath}/TRN_1_*.txt`
do 
  mv -f ${file} ${InputPath}
done;

rm -r ${TempPath}

echo  "OK|0 - Set Pattern file success."
exit 0
