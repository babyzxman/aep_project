#!/bin/ksh
####################################################################################################
## SCRIPT NAME  : prepare_ar_batch_payment_dtn.sh
## DESCRIPTION  : Scripts to prepare source file for AR_BATCH_PAYMENT_DTN
###################################################################################################

##---------------------------------
## Define Variables 
##---------------------------------

if [ $# -ne 1 ]
then
  echo "usage: ksh prepare_ar_batch_payment_dtn.sh [InputPath]"
  exit 1
fi

InputPath=$1
#OutputPath=$2
TempPath="/edge1/dtac/loaderUtil/working/tmp_cbs_dtn"
mkdir -p ${TempPath}

  ##---------------------------------
  ## Define Function
  ##---------------------------------
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo "Prepare step to uncompress and remove invalid character"
echo "  Parameter:"
echo "    Input path -> ${InputPath}"
echo "    Temp path -> ${TempPath}"
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
for file in `ls ${InputPath}/[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]_ar_batch_payment_*.DAT.Z`
do 
  tmpfilename=`echo $(basename "${file}") | cut -d"." -f1,2`

  zcat ${file} | awk 'BEGIN {FS=OFS="|"} {gsub("[^0-9]","",$8); print $0}' > ${TempPath}/${tmpfilename}
  if [ $? -ne 0 ]
  then
    echo  "ERROR: file [${file}] fail"
    exit 1
  fi
done

for file in `ls ${TempPath}/[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]_ar_batch_payment_*.DAT`
do 
  filename=`echo $(basename "${file}")`
  rm -f ${InputPath}/${filename}.Z
  mv ${file} ${InputPath}
done;

echo  "OK|0 - Set Pattern file success."
exit 0
