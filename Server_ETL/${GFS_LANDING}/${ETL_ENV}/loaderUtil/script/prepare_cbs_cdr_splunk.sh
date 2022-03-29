#!/bin/ksh
####################################################################################################
## SCRIPT NAME  : prepare_cbs_cdr_splunk.sh
## DESCRIPTION  : Scripts to prepare source file
###################################################################################################

##---------------------------------
## Define Variables
##---------------------------------

if [ $# -ne 1 ]
then
  echo "usage: ksh prepare_cbs_cdr_splunk.sh [InputPath]"
  exit 1
fi

InputPath=$1
TempPath="/edge1/dtac/loaderUtil/working/tmp_splunk"
mkdir -p ${TempPath}

## Convert value
cd ${InputPath}
for filename in `ls cbs.*.*.[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9].unl`
do
  subj=`echo ${filename} | cut -d"." -f2`

  case ${subj} in
    "datarevn"        ) append_dlmt="||||" ;;          #20
    "datarevn_post"   ) append_dlmt="" ;;              #24
    "voicerevn"       ) append_dlmt="|||||||" ;;       #17
    "voicerevn_post"  ) append_dlmt="|||" ;;           #21
    "mssgrevn"        ) append_dlmt="||||||||||" ;;    #14
    "mssgrevn_post"   ) append_dlmt="||||||" ;;        #18
    "contentrevn"     ) append_dlmt="||||||||" ;;      #16
    "contentrevn_post") append_dlmt="||||" ;;          #20
    "packfee"         ) append_dlmt="||||||||||" ;;    #14
    "packfee_post"    ) append_dlmt="||||||" ;;        #18
    "packrcurfee"     ) append_dlmt="||||||||||||" ;;  #12
    "packrcurfee_post") append_dlmt="||||||||" ;;      #16
    "topuprevn"       ) append_dlmt="|||||||||" ;;     #15
    "inboundrevn"     ) append_dlmt="||||" ;;          #20
    "jaideehaiyeam"   ) append_dlmt="||||||||||||" ;;  #12
    "jaideehaiyeamre" ) append_dlmt="||||||||||||" ;;  #12
    "prmshare"        ) append_dlmt="|||||||||||" ;;   #13
    *) echo "ERROR: ${subj} ... not defined yet"; exit 1 ;;
  esac

  echo " ${filename} ..."
  sed "s/$/${append_dlmt}|${subj}/g" ${InputPath}/${filename} > ${TempPath}/${filename}
  if [ $? -ne 0 ]
  then
    echo "ERROR: Add column Fail"
    exit 1
  fi
done

for filename in `ls cbs.*.*.[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9].unl`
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
