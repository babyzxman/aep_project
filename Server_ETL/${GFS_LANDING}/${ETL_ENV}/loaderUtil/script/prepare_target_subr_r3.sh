#!/bin/ksh
####################################################################################################
## SCRIPT NAME  : prepare_target_subr.sh
## DESCRIPTION  : Scripts to prepare source file
###################################################################################################

##---------------------------------
## Define Variables 
##---------------------------------

if [ $# -ne 1 ]
then
  echo "usage: ksh prepare_target_subr.sh [InputPath]"
  exit 1
fi

InputPath=$1
TempPath="/edge1/dtac/loaderUtil/working/tmp_targetsubr"
mkdir -p ${TempPath}

## Convert value
cd ${InputPath}
for filename in `ls *_r?_01.dat`
do
  grup_code=`echo ${filename} | cut -d"_" -f2`

  sed "s/$/|${grup_code}/g" ${InputPath}/${filename} > ${TempPath}/${filename}
  if [ $? -ne 0 ]
  then
    echo "ERROR: Add column Fail"
    exit 1
  fi
done

for filename in `ls *_r?_01.dat`
do
  mv ${TempPath}/${filename} ${InputPath}/${filename}
  if [ $? -ne 0 ]
  then
    echo "ERROR: Move file Fail"
    exit 1
  fi
done

echo  "OK|0 - Add column Success."
exit 0
