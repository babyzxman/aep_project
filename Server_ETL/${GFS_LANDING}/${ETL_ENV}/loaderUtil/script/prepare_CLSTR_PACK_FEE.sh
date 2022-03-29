#!/bin/bash
## CLSTR_PACK_FEE
## path: /landing1/oat/USER_DATA/CLUSTER/20200216
if [ $# -ne 2 ]
then
  echo "Usage: prepare_CLSTR_PACK_FEE.sh [InputPath] [OutputPath]"
  echo "Error 1"
  exit 1
fi

INPUTPATH=$1
OUTPUTPATH=$2

for ifile in `ls ${INPUTPATH}/CLSTR_PACK_FEE*.txt `;
do
  filename=`echo ${ifile} | awk -F'/' '{print $NF}'`
  cat ${ifile} |awk 'BEGIN{FS=OFS="|"} {gsub(" - ","0", $3); gsub(",","", $3); gsub(" ","", $3); print $0}' > ${INPUTPATH}/${filename}.tmp
  mv ${INPUTPATH}/${filename}.tmp ${OUTPUTPATH}/${filename}
  echo  "OK|0 - Set Pattern file success."
done;
