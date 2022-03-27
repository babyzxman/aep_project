#!/bin/ksh
####################################################################################################
## SCRIPT NAME  : check_device_capabilities.sh
## DESCRIPTION  : Verify source Device_Capabilities, no duplicate feature for each model
###################################################################################################

##---------------------------------
## Define Variables
##---------------------------------

if [ $# -ne 1 ]
then
  echo "usage: ksh check_device_capabilities.sh [InputPath]"
  exit 1
fi

InputPath=$1

TempPath="/gfs_landing1/dtac/temp"
mkdir -p ${TempPath}

ResultFile=${TempPath}/check_device_capabilities.`date +%Y%m%d`
rm -f ${ResultFile}

## ----------------------- ##
## Check duplicate feature ##
## ----------------------- ##
cat ${InputPath}/Device_Capabilities-dtac_th-20[0-9][0-9][0-9][0-9][0-9][0-9]*.csv |\
  nawk -F';' '{a=$2";"$3; $1=""; $2=""; $3=""; print a";"$0}' |\
  nawk -F'   ' 'BEGIN {breed[""]=0; owner[""]=0;} {if(owner[$1 $2]==0) {owner[$1 $2]++; breed[$1]+=1;}} END {for(i in breed) {if(i!="" && breed[i]>1) {print breed[i],"@"i;}}}' |\
  nawk -F' @' '{print $2$1}' > ${ResultFile}

row_err=`wc -l ${ResultFile} | awk '{print $1}'`
if [ ${row_err} -gt 0 ]
then
  echo "ERROR: Found duplicate feature (${ResultFile})"
  exit 1
else
  echo "OK|INFO: No duplicate feature"
  rm -f ${ResultFile}
  exit 0
fi

