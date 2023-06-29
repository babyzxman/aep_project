#!/bin/ksh
####################################################################################################
## SCRIPT NAME  : Decrypt_File_TRU_CCAATT.sh
## DESCRIPTION  : Scripts to Decrypt source file for TRU_CCAATT_YYYYMMDD*.txt.gpg
###################################################################################################

##---------------------------------
## Define Variables 
##---------------------------------

if [ $# -ne 1 ]
then
  echo "usage: ksh Decrypt_File_TRU_CCAATT.sh [InputPath]"
  exit 1
fi

##InputPath=$1
BD=$1
InputPath=`echo /gfs_landing1/SRC_DATA/TRU/${BD}`

skip=$2
if [ ${skip} -eq 1 ]
then
  echo "skip: File Decrypt_File_TRU_CCAATT.sh [BD]"
  exit 0
fi


full_name=`echo ${InputPath}/TRU_CCAATT_[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]*.txt.gpg`
file_name=`echo ${full_name} | awk -F"/" '{print $NF}'`
export_name=`echo ${file_name} | cut -d"." -f1,2`
  ##---------------------------------
  ## Define Function
  ##---------------------------------
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo "  Decrypt source file for TRU_CCAATT_YYYYMMDD"
echo "  Parameter:"
echo "  Input path -> ${InputPath}"
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"

gpg --output ${InputPath}/${export_name} --batch --yes --passphrase aepuser@dtac --decrypt ${InputPath}/${file_name}

chmod 777 ${InputPath}/${export_name}

#gzip -d ${InputPath}/${export_name}.gz

#chmod 777 ${InputPath}/${export_name}

echo  "OK|0 - Set Pattern file success."
exit 0


