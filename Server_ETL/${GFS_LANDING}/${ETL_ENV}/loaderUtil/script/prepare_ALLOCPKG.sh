#!/bin/bash
## data on dev: /landing1/oat/USER_DATA/PKG_HRCY/ALLOCATION/20200216
##
##ALLOCPKG
##Path: /landing1/oat/USER_DATA/CLUSTER/20200216
if [ $# -ne 2 ]
then
  echo "Usage: prepare_ALLOCPKG.sh [InputPath] [OutputPath]"
  echo "Error 1"
  exit 1
fi

INPUTPATH=$1
OUTPUTPATH=$2
for ifile in `ls ${INPUTPATH}/ALLOCPKG*.csv`;
do
 filename=`echo ${ifile} | awk -F'/' '{print $NF}'`
 cat ${ifile} |awk 'BEGIN{FS=","; OFS="|"} \
  {gsub("-","0", $4); gsub(" ","", $4);\
   gsub("-","0", $5); gsub(" ","", $5);\
   gsub("-","0", $6); gsub(" ","", $6);\
   gsub("-","0", $7); gsub(" ","", $7);\
   gsub("-","0", $8); gsub(" ","", $8);\
   gsub("-","0", $9); gsub(" ","", $9);\
   gsub("-","0", $10);gsub(" ","", $10);\
   gsub("-","0", $11);gsub(" ","", $11);\
   gsub("-","0", $12);gsub(" ","", $12);\
   print $0}' > ${ifile}.tmp
 mv ${ifile}.tmp ${OUTPUTPATH}/${filename}
echo  "OK|0 - Set Pattern file success."

done;
