#!/bin/ksh
####################################################################################################
##SCRIPT NAME  : prepare_ivr_cdr_endivr.sh
## DESCRIPTION  : Scripts to prepare source file
###################################################################################################

##---------------------------------
## Define Variables
##---------------------------------

if [ $# -ne 1 ]
then
  echo "usage: ksh prepare_ivr_cdr_endivr.sh [InputPath]"
  exit 1
fi

InputPath=$1
TempPath="/edge1/dtac/loaderUtil/working/tmp_ivr"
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


