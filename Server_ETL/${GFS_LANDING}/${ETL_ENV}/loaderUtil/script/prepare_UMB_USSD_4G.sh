#!/bin/bash
## UMB_USSD_4G
## path: /landing1/SRC_DATA/USSD/UMB/USSD4G/20221219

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
  echo "Usage: prepare_UMB_USSD_4G.sh [InputPath]"
  echo "Error 1"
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

INPUTPATH=NEW_PATH
#OUTPUTPATH=$2

for ifile in `ls ${INPUTPATH}/20[0-9][0-9][0-9][0-9][0-9][0-9]_USSD4G*.txt`;
do
  filename=`echo ${ifile} | awk -F'/' '{print $NF}'`

cat ${ifile} |awk -F"," '($1==862 && $4!="" && $4 !~ /ipsmgw/) {split($12,mcc,"="); split($12,mnc,"="); split($5,x,"#;"); print $0","substr($4,7,11)","substr(mcc[2],1,3)","substr(mnc[2],4,2)","substr(x[1],7)}' > ${ifile}.tmp

cat ${ifile} |awk -F"," '($1==863 && $4 !~ /ipsmgw/) {split($12,mcc,"mcc"); split($12,mnc,"mnc"); split($4,x,"#;"); print $0","substr($5,7,11)","substr(mcc[2],1,3)","substr(mnc[2],4,2)","substr(x[1],7)}' >> ${ifile}.tmp

cat ${ifile} |awk -F"," '(($1==862 && ($4=="" || $4 ~ /ipsmgw/)) || ($1==863 && $4 ~ /ipsmgw/)) {print $0",,,,"}' >> ${ifile}.tmp

mv ${ifile}.tmp ${INPUTPATH}/${filename}
  
echo ${INPUTPATH}
 echo  "OK|0 - Set Pattern file success."
done;


