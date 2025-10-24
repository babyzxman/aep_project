#!/bin/bash
####################################################################################################
## SCRIPT NAME  : check_device_capabilities.sh
## DESCRIPTION  : Verify source Device_Capabilities, no duplicate feature for each model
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
  echo "usage: ksh check_device_capabilities.sh [InputPath]"
  exit 1
fi

mc alias set s3-bde-ne https://itdp-s3-ne.dtacnetwork.co.th:9000/ 60S247SDR4JYA9CTJ2WPGL2MLV36TI4LZBS WH3TJ16Y4Q95J5QWICKM25ZIG61SOL1QH8VRG3 --insecure

BUCKET=$(echo "$S3_INPUT" | awk -F/ '{print $3}')
# Extract the path after bucket
RELATIVE_PATH=$(echo "$S3_INPUT" | cut -d'/' -f4-)
MC_PATH="s3-bde-ne/${BUCKET}/${RELATIVE_PATH}"
NEW_PATH="${S3_INPUT/s3a:\/\/prd-lh-stream2//workspace}"

mc find --insecure "$MC_PATH" --name "$PATTERN" \
  --exec "mc cp -q --insecure {} \"$NEW_PATH/\""

InputPath=NEW_PATH

TempPath="/workspace/gfs_landing1/dtac/temp"
mkdir -p ${TempPath}

ResultFile=${TempPath}/check_device_capabilities.`date +%Y%m%d`
rm -f ${ResultFile}

## ----------------------- ##
## Check duplicate feature ##
## ----------------------- ##
cat ${InputPath}/Device_Capabilities-dtac_th-20[0-9][0-9][0-9][0-9][0-9][0-9]*.csv |\
  nawk -F';' '{a=$2";"$3; $1=""; $2=""; $3=""; print a";"$0}' |\
  nawk -F'   ' 'BEGIN {breed[""]=0; owner[""]=0;} {if(owner[$1 $2]==0) {owner[$1 $2]++; breed[$1]+=1;}} END {for(i in breed) {if(i!="" && breed[i]>1) {print breed[i],"@"i;}}}' |\
  nawk -F' @' '{print $2$1}' > ${ResultFile}

row_err=`wc -l ${ResultFile} | awk '{print $1}'`
if [ ${row_err} -gt 0 ]
then
  echo "ERROR: Found duplicate feature (${ResultFile})"
  rm -f ${NEW_PATH}
  exit 1
else
  echo "OK|INFO: No duplicate feature"
  rm -f ${ResultFile}
  DEST_BUCKET=$(echo "$S3_OUTPUT" | awk -F/ '{print $3}')
  # Extract the path after bucket
  RELATIVE_PATH=$(echo "$S3_OUTPUT" | cut -d'/' -f4-)
  MC_PATH="s3-bde-ne/${BUCKET}/${RELATIVE_PATH}"
  mc mv -r --insecure $NEW_PATH $MC_PATH
  exit 0
fi
