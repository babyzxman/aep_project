#!/bin/ksh
####################################################################################################
## SCRIPT NAME  : prepare_cs_dfpm.sh
## DESCRIPTION  : Scripts to prepare source file
###################################################################################################

##---------------------------------
## Define Variables 
##---------------------------------

if [ $# -ne 1 ]
then
  echo "usage: ksh prepare_ar_invoice.sh [InputPath]"
  exit 1
fi

InputPath=$1
#OutputPath=$2
TempPath="/edge1/dtac/loaderUtil/working/tmp_ccb"
mkdir -p ${TempPath}

## Convert value
sed 's/|\\||/|replace_to_pipe|/g' ${InputPath}/cs_dfpm.dat > ${TempPath}/cs_dfpm.dat.sed
if [ $? -ne 0 ]
then
  echo "ERROR: Sed Pipe Fail"
  exit 1
fi

mv ${TempPath}/cs_dfpm.dat.sed ${InputPath}/cs_dfpm.dat
echo  "OK|0 - Sed Pipe Success."
exit 0
