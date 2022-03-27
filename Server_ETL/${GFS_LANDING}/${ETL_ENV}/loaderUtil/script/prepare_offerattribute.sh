#!/bin/bash
## feed: offerattribute
if [ $# -ne 1 ]
then
  echo "Usage: prepare_offerattribute.sh [InputPath]"
  echo "Error 1"
  exit 1
fi

INPUTPATH=$1
TempPath="/edge1/dtac/loaderUtil/working/tmp_$$"
mkdir -p ${TempPath}

for ifile in `ls ${INPUTPATH}/20*_UA_OfferAttribute_DA.dat `;
do
  filename=`echo ${ifile} | awk -F'/' '{print $NF}'`
  cat ${ifile} |awk -F'|' '{printf("%s|%s|%s|%.2f|%s\n",$1,$2,$3,$4,$5)}' > ${TempPath}/${filename}
  if [ $? -ne 0 ]
  then
    echo  "ERROR: file [${ifile}] fail"
    exit 1
  fi
  mv  ${TempPath}/${filename} ${INPUTPATH}
done;
rm -r ${TempPath}
echo  "OK|0 - Prepare file success."
exit 0
