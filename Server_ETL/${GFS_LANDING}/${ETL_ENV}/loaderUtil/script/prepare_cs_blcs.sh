#!/bin/bash
####################################################################################################
## SCRIPT NAME  : prepare_cs_blcs.sh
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
    "-bd")       eval "BU_DATE_INPUT=\${$index}";     index=$((index+1)) ;;
    "-config"  ) eval "CONFIG_INPUT=\${$index}";      index=$((index+1)) ;;
    "-s3_input") eval "S3_INPUT=\${$index}";          index=$((index+1)) ;;
    "-s3_output")eval "S3_OUTPUT=\${$index}";         index=$((index+1)) ;;
    "-pattern")eval "PATTERN=\${$index}";             index=$((index+1)) ;;
    "-sed_config_file")eval "SedConfigFile=\${$index}"; index=$((index+1)) ;;
  esac
done

if [ $# -ne 2 ]
then
  echo "usage: ksh prepare_cs_blcs.sh [InputPath] [SedConfigFile]"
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
SedConfigFile=$2
TempPath="/workspace/edge1/dtac/loaderUtil/working/tmp_ccb"
mkdir -p ${TempPath}

FileName=cs_blcs.dat
FromEncoding=ISO-8859-11
ToEncoding=UTF-8

rm -f ${TempPath}/${FileName}.*

echo "1) START STEP REPLACING SPECIAL CHARACTER & CONVERT ENCODING"
list=""
for sed_cmd in `cat ${SedConfigFile}`
do
  list="${list}${sed_cmd};"
done

echo "sed list => ${list}"

sed ${list} ${InputPath}/${FileName} > ${TempPath}/${FileName}.sed
if [ $? -eq 0 ]
then
  iconv -f ${FromEncoding} -t ${ToEncoding} -c ${TempPath}/${FileName}.sed -o ${TempPath}/${FileName}.sed.conv
  if [ $? -eq 0 ]
  then
    ncol=`awk -F"|" '{print NF}' ${TempPath}/${FileName}.sed.conv | sort -u | wc -l`
    echo ${ncol}
    if [ ${ncol} -eq 1 ]
    then
      mv ${TempPath}/${FileName}.sed.conv ${InputPath}/${FileName}
      echo  "OK|0 - Prepare file Success."
      exit 0
    fi
  else
    echo "ERROR: ICONV Fail"
    exit 1
  fi
else
  echo "ERROR: Sed file Fail"
  exit 1
fi

#echo "START STEP NOT REPLACE ANY BEFORE CONVERT ENCODING"
#iconv -f ${FromEncoding} -t ${ToEncoding} -c ${InputPath}/${FileName} -o ${TempPath}/${FileName}.conv
#if [ $? -eq 0 ]
#then
#  ncol=`awk -F"|" '{print NF}' ${TempPath}/${FileName}.conv | sort -u | wc -l`
#  echo ${ncol}
#  if [ ${ncol} -eq 1 ]
#  then
#    mv ${TempPath}/${FileName}.conv ${InputPath}/${FileName}
#    echo  "OK|0 - Prepare file Success."
#    exit 0
#  fi
#fi

echo "2) START STEP FIXING ERROR RECORD"
awk -F"|" '(NF!=14) {print NR}' ${TempPath}/${FileName}.sed.conv > ${TempPath}/${FileName}.sed.conv.err
if [ $? -eq 0 ]
then
#  if [ $(wc -l ${TempPath}/${FileName}.sed.conv.err | awk '{print $1}') -gt 10 ]
#  then
#    echo "ERROR: Prepare file Fail - row error more than 10 records"
#    exit 1
#  fi

  for line in `cat ${TempPath}/${FileName}.sed.conv.err`
  do
    echo "line no = ${line}"
    awk '(NR=='${line}') {print $0}' ${InputPath}/${FileName} >> ${TempPath}/${FileName}.fix
    if [ $? -ne 0 ]
    then
      exit 1
    fi
  done

  iconv -f ${FromEncoding} -t ${ToEncoding} -c ${TempPath}/${FileName}.fix -o ${TempPath}/${FileName}.fix.conv
  if [ $? -eq 0 ]
  then
    ncol=`awk -F"|" '{print NF}' ${TempPath}/${FileName}.fix.conv | sort -u | wc -l`
    echo ${ncol}
    if [ ${ncol} -eq 1 ]
    then
      awk -F"|" '(NF==14) {print $0}' ${TempPath}/${FileName}.sed.conv >> ${TempPath}/${FileName}.fix.conv
      if [ $? -ne 0 ]
      then
        exit 1
      fi

      mv ${TempPath}/${FileName}.fix.conv ${InputPath}/${FileName}
      if [ $? -ne 0 ]
      then
        exit 1
      fi
    else
      echo "ERROR: Prepare file Fail - column count is invalid"
      exit 1
    fi
  else
    echo "ERROR: ICONV Fail"
    exit 1
  fi
else
  echo "ERROR: AWK error record Fail"
  exit 1
fi

echo  "OK|0 - Prepare file Success."
exit 0
