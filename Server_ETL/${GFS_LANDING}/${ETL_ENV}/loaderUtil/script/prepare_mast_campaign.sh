#!/bin/bash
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

finalize() {
  status=$?
  if [ $status -eq 0 ]; then
    DEST_BUCKET=$(echo "$S3_OUTPUT" | awk -F/ '{print $3}')
      # Extract the path after bucket
    RELATIVE_PATH=$(echo "$S3_OUTPUT" | cut -d'/' -f4-)
    MC_PATH="s3-bde-ne/${DEST_BUCKET}/${RELATIVE_PATH}"
    mc mv -r --insecure $NEW_PATH/* $MC_PATH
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

FILE_PATH=$NEW_PATH
v_file_path="${FILE_PATH}/*"
FEED_NAME=$FEEDNAME_INPUT;

export PATH_WORKING="/workspace/edge1/dtac/loaderUtil/working"
export PATH_TEMP_DIR="${PATH_WORKING}/tmp_removeSpecificWords/${FEED_NAME}"
mkdir -p "${PATH_TEMP_DIR}"

for file in ${v_file_path}
do
	v_file_name="$(basename ${file})"
	cat ${file} | tr -d '\n' | sed 's/\x0d/\x0d\x0a/g' > "${PATH_TEMP_DIR}/${v_file_name}"
 
  
done

v_tmp_file="${PATH_TEMP_DIR}/*"
 mv ${v_tmp_file} ${FILE_PATH}

echo  "OK|0 - Remove Specific Words success."
exit 0
