#!/bin/ksh
####################################################################################################
## SCRIPT NAME  : addSpecificCharEOL.sh
## DESCRIPTION  : To add input character at the end of the line every record
###################################################################################################

##---------------------------------
## Define Variables 
##---------------------------------

if [ $# -ne 3 ]
then
  echo "usage: ksh addSpecificCharEOL.sh [InputPath] [FeedName] [Specific Character]"
  exit 1
fi

InputPath=$1
FeedName=$2
SpecificChar=$3

WorkingPath="/edge1/dtac/loaderUtil/working/source"
TempPath="${WorkingPath}/tmp_addSpecificCharEOL/${FEED_NAME}"
mkdir -p "${TempPath}"

for file in ${InputPath}/*.*
do
  filename="$(basename ${file})"
  cat ${file} | sed -e 's/$/'${SpecificChar}'/g' > ${TempPath}/${filename}
  if [ $? -ne 0 ]
  then
    echo  "ERROR: file [${file}] fail"
    exit 1
  fi
done

mv ${TempPath}/*.* ${InputPath}

echo  "OK|0 - Add Specific Character success."
exit 0
