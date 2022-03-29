#!/bin/ksh
####################################################################################################
## SCRIPT NAME  : prepare_trns_se_1st.sh
## DESCRIPTION  : Scripts to prepare source file for AR_LOG_TRX_DETAIL
###################################################################################################

##---------------------------------
## Define Variables 
##---------------------------------

if [ $# -ne 1 ]
then
  echo "usage: prepare_trns_se_1st.sh  [InputPath]"
  exit 1
fi

InputPath=$1
TempPath="/edge1/dtac/loaderUtil/working/tmp_$$"
mkdir -p ${TempPath}

##---------------------------------
## Define Function
##---------------------------------
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo "Prepare step to uncompress and add new column"
echo "  Parameter:"
echo "    Input path -> ${InputPath}"
echo "    Temp path  -> ${TempPath}"
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
for file in `ls ${InputPath}/TRN_1_*.txt`
do 
  tmpfilename=`echo $(basename "${file}") `
  header=`head -1 ${file} | awk -F'|' '{print $1"|"$2"|"$3"|"$4"|"$5"|"$6"|"$7$8}' ` # 8 Fields
  tailer=`tail -1 ${file}` # 3 Fields
  added="|${header}|${tailer}|"

  cat ${file} | awk -F'|' '{print $1"|"$2"|"$3"|"$4$5"|"$6"|"$7"|"$8"|"$9"|"$10"|"$11"|"$12}' | sed s/$/${added}/ > ${TempPath}/${tmpfilename}
  if [ $? -ne 0 ]
  then
    echo  "ERROR: file [${file}] fail"
    exit 1
  fi
done

for file in `ls ${TempPath}/TRN_1_*.txt`
do 
  mv -f ${file} ${InputPath}
done;

rm -r ${TempPath}

echo  "OK|0 - Set Pattern file success."
exit 0
