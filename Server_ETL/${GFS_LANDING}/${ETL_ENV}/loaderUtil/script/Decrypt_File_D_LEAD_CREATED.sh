#!/bin/ksh
####################################################################################################
## SCRIPT NAME  : Decrypt_File_D_LEAD_CREATED.sh
## DESCRIPTION  : Scripts to Decrypt source file for D_LEAD_CREATED_YYYYMMDD_HHMMSS.txt.gpg
###################################################################################################

##---------------------------------
## Define Variables 
##---------------------------------

if [ $# -ne 1 ]
then
  echo "usage: ksh Decrypt_File_D_LEAD_CREATED.sh [InputPath]"
  exit 1
fi

InputPath=$1

full_name=`echo ${InputPath}/D_LEAD_CREATED_[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]*.txt.gpg`
file_name=`echo ${full_name} | awk -F"/" '{print $NF}'`
export_name=`echo ${file_name} | cut -d"." -f1,2`
  ##---------------------------------
  ## Define Function
  ##---------------------------------
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo "  Decrypt source file for D_LEAD_CREATED_YYYYMMDD_HHMMSS"
echo "  Parameter:"
echo "  Input path -> ${InputPath}"
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"

gpg --output ${InputPath}/${export_name} --batch --yes --passphrase aepuser@dtac --decrypt ${InputPath}/${file_name}

chmod 777 ${InputPath}/${export_name}

echo  "OK|0 - Set Pattern file success."
exit 0


