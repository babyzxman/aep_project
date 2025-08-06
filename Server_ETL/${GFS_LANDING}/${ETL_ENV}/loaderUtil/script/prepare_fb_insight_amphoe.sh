#!/bin/ksh
####################################################################################################
## SCRIPT NAME  : prepare_fb_insight_amphoe.sh
## DESCRIPTION  : Scripts to prepare source file
###################################################################################################

##---------------------------------
## Define Variables 
##---------------------------------

InputPath=$1
TempPath="/edge1/dtac/loaderUtil/working/tmp_fb_insight_amphoe"
mkdir -p ${TempPath}

## Convert value
cd ${InputPath}
for filename in `ls FB_INSIGHT_AMPHOE*.csv`
do
  ##grup_code=`echo ${filename} | cut -d"_" -f2`

 awk -F'"' -v OFS='' '{ for (i=2; i<=NF; i+=2) gsub(",", "", $i) } 1'  ${InputPath}/${filename} > ${TempPath}/${filename}
sed -i 's/,/|/g' ${TempPath}/${filename} 
sed -i 's/Amphoe //g' ${TempPath}/${filename} 
sed -i 's/ Changwat/,/g' ${TempPath}/${filename} 
sed -i 's/ Bangkok/, Bangkok/g' ${TempPath}/${filename}

  if [ $? -ne 0 ]
  then
    echo "ERROR: Add column Fail"
    exit 1
  fi
done

for filename in `ls FB_INSIGHT_AMPHOE*.csv`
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
