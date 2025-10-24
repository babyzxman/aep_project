#!/bin/bash
####################################################################################################
## DESCRIPTION  : Scripts to transform source file for UMB Log
## CREATE       : ugrite.hita@dtac.co.th
## MODIFY       :
###################################################################################################

RENAME_STTS="SUCCESS"
BusinessDate=${BUDATE}

if [ "z${BusinessDate}" = "z" ]&&[ $# -ne 1 ];
then
  echo "Usage: $(basename $0) -bd yyyymmdd"
  RENAME_STTS="FAILED"
  #exit 1
else
 if [ "z${BusinessDate}" = "z" ]; then
    BusinessDate=$1
 fi
fi

TransformUMB()
{
  xfile=$1

  #replace month
  sed 's/ม\.ค\./01/g;s/ก\.พ\./02/g;s/มี\.ค\./03/g;s/เม\.ย\./04/g;s/พ\.ค\./05/g;s/มิ\.ย\./06/g;s/ก\.ค\./07/g;s/ส\.ค\./08/g;s/ก\.ย\./09/g;s/ต\.ค\./10/g;s/พ\.ย\./11/g;s/ธ\.ค\./12/g' ${xfile} > ${xfile}.bk
  mv ${xfile}.bk ${xfile}

  #replace year
  #typeset -2Z ncyy=$(echo $(date +'%y'))
  #typeset -2Z npyy=$(echo $(date +'%y')-1|bc)
  #typeset -2Z nnyy=$(echo $(date +'%y')+1|bc)
  #typeset -2Z ocyy=$(echo ${ncyy}+543|bc)
  #typeset -2Z opyy=$(echo ${npyy}+543|bc)
  #typeset -2Z onyy=$(echo ${nnyy}+543|bc)

  #replace year
  ncyy=$(echo $(date +'%y') | awk '{printf("%02d", $1)}')
  npyy=$(echo $(date +'%y')-1|bc | awk '{printf("%02d", $1)}')
  nnyy=$(echo $(date +'%y')+1|bc | awk '{printf("%02d", $1)}')
  ocyy=$(echo ${ncyy}+543|bc |rev |cut -c1-2 |rev | awk '{printf("%02d", $1)}')
  opyy=$(echo ${npyy}+543|bc |rev |cut -c1-2 |rev | awk '{printf("%02d", $1)}')
  onyy=$(echo ${nnyy}+543|bc |rev |cut -c1-2 |rev | awk '{printf("%02d", $1)}')

  sed "s/-${ocyy}/-${ncyy}/g;s/-${opyy}/-${npyy}/g;s/-${onyy}/-${nnyy}/g" ${xfile} > ${xfile}.bk
  mv ${xfile}.bk ${xfile}
}

##--------------------------------
## MAIN PROGRAM
##---------------------------------

curr_path=`pwd`
cd ${TGT_DATA_PATHNAME}
if [ ! -d original ]; then
   mkdir original
fi
if [ ! -d temp ]; then
   mkdir temp
fi

mv UMB_*_${BusinessDate}.* ./temp
cd ./temp

echo "INF: begin transform umb log file"
echo "INF: source file is not ready to load, preparing ..."

for SrcFile in `ls UMB_*_${BusinessDate}.*`;
do
  echo "File: $SrcFile"
  if [ ! -f ${SrcFile} ]
  then
    echo "ERR: file doesn't exist , please contact source owner"
    RENAME_STTS="FAILED"
    #exit 1
  fi

  TrnFile=${SrcFile}.trn
  cp ${SrcFile} ${TrnFile}
  TransformUMB ${TrnFile}
  if [ $? -ne 0 ]
  then
    echo "ERR: transform file -> [${SrcFile}] fail"
    RENAME_STTS="FAILED"
    break
    #exit 1
  else
    echo "INF: transform file -> [${SrcFile}] success"
  fi
  #mv ${SrcFile} ${SrcFile}.btf
  mv ${SrcFile} ../original
  mv ${TrnFile} ${SrcFile}
  chmod 755 ${SrcFile}
  mv ${SrcFile} ${TGT_DATA_PATHNAME}
done
echo "INF:-----------------------------"
echo "INF: source file is ready to load"
#exit 0
############################################################################################################################
# POST_SCRIPT_MESSAGE Require to check external execute success or not,
#                     If success, please set POST_SCRIPT_MESSAGE="SUCCESS"
#                     If have error, can be set any text
############################################################################################################################
if [ "${RENAME_STTS}" != "SUCCESS" ];then
    POST_SCRIPT_MESSAGE="ERROR: Cannot transform file UMB_LOG"
else
    POST_SCRIPT_MESSAGE="SUCCESS"
fi

