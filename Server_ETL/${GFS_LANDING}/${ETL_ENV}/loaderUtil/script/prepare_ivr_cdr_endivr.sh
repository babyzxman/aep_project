#!/bin/bash
####################################################################################################
##SCRIPT NAME  : prepare_ivr_cdr_endivr.sh
## DESCRIPTION  : Scripts to prepare source file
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
  echo "usage: ksh prepare_ivr_cdr_endivr.sh [InputPath]"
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
TempPath="/workspace/edge1/dtac/loaderUtil/working/tmp_ivr"
mkdir -p ${TempPath}

cd ${InputPath}
for filename in `ls ????????_CDR_ENDIVR.dat`
do
  tr -d '\015\032' < ${InputPath}/${filename} > ${TempPath}/${filename}
  if [ $? -ne 0 ]
  then
    echo "ERROR: Prepare file Fail"
    exit 1
  fi
done

for filename in `ls ????????_CDR_ENDIVR.dat`
do
  cut -d"|" -f1-8 ${TempPath}/${filename} > ${InputPath}/${filename}
  if [ $? -ne 0 ]
  then
    echo "ERROR: Move file Fail"
    exit 1
  fi
done

rm ${TempPath}/????????_CDR_ENDIVR.dat

echo  "OK|0 - Success."
exit 0


