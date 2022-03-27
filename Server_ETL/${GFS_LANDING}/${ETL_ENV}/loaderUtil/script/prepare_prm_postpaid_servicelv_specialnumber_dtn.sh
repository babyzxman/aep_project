#!/bin/ksh
####################################################################################################
## SCRIPT NAME  : prepare_prm_postpaid_servicelv_specialnumber_dtn.sh
## DESCRIPTION  : Scripts to prepare source file for PRM_POSTPAID_SERVICELV_SPECIALNUMBER_DTN
###################################################################################################

##---------------------------------
## Define Variables 
##---------------------------------

if [ $# -ne 1 ]
then
  echo "usage: ksh prepare_prm_postpaid_servicelv_specialnumber_dtn.sh [InputPath]"
  exit 1
fi

InputPath=$1
#OutputPath=$2
TempPath="/edge1/dtac/loaderUtil/working/tmp_prm"
mkdir -p ${TempPath}

  ##---------------------------------
  ## Define Function
  ##---------------------------------
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo "Prepare step to uncompress and add new column"
echo "  Parameter:"
echo "    Input path -> ${InputPath}"
echo "    Temp path -> ${TempPath}"
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
for file in `ls ${InputPath}/[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]_postpaid_servicelv_specialnumber_*.DAT`
do 
  tmpfilename=`echo $(basename "${file}") | cut -d"." -f1,2`

  cat ${file} | awk -F"|" '{print $0"|66"$1}' > ${TempPath}/${tmpfilename}
  if [ $? -ne 0 ]
  then
    echo  "ERROR: file [${file}] fail"
    exit 1
  fi
done

for file in `ls ${TempPath}/[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]_postpaid_servicelv_specialnumber_*.DAT`
do 
  filename=`echo $(basename "${file}")`
  rm -f ${InputPath}/${filename}
  mv ${file} ${InputPath}
done;

echo  "OK|0 - Set Pattern file success."
exit 0
