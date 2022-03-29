#!/bin/ksh
####################################################################################################
## SCRIPT NAME  : prepare_ussd_all_trans.sh
## DESCRIPTION  : Scripts to prepare source file for USSD_ALL_TRANS
###################################################################################################

##---------------------------------
## Define Variables 
##---------------------------------

if [ $# -ne 1 ]
then
  echo "usage: ksh prepare_ussd_all_trans.sh [InputPath]"
  exit 1
fi

InputPath=$1
#OutputPath=$2
TempPath="/edge1/dtac/loaderUtil/working/tmp_ussd"
mkdir -p ${TempPath}

rm -f ${TempPath}/USSD*_*.txt* ${TempPath}/TMPUSSD*_*.txt ${TempPath}/USSD*_*.log

  ##---------------------------------
  ## Define Function
  ##---------------------------------
Trace()
{
  typeset logfile=${LogFile:-"/dev/null"}

  echo "$(date +'[%Y-%m-%d %T]'): $@" | tee -a ${logfile}
}

Trace "INF: +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
Trace "INF: +                      prepare_ussd_all_trans.sh                          +"
Trace "INF: +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
Trace "INF: Parameter"
Trace "INF: Input path -> ${InputPath}"
#Trace "INF: Output path -> ${OutputPath}"
Trace "INF: +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"

##---------------------------------
## :- VALIDATE SOURCE FORMAT
##---------------------------------
Trace "INF: Validate timestamp and key column ..."

validstts=0
for file in `ls ${InputPath}/USSD*_*.txt`
do
  srcname=`echo "${file}" | awk -F"/" '{print $NF}'`
  errfile=`echo $(basename "${file}") | sed 's/\.txt/\.err/g'`

# Remove check NULL on column3
# awk -F"|" '($1 !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9] [0-9][0-9]:[0-9][0-9]:[0-9][0-9]/||$1==""||$2==""||$3==""||$4==""||$5=="") {print $0}' ${file} > ${TempPath}/${errfile}

  # Remove record has NULL on Column3 (USER1), column6 (SUBRNUMB)
  awk -F"|" '($3!="" && $6!="") {print $0}' ${file} > ${TempPath}/TMP${srcname}

  awk -F"|" '($1 !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9] [0-9][0-9]:[0-9][0-9]:[0-9][0-9]/||$1==""||$2==""||$4==""||$5=="") {print $0}' ${TempPath}/TMP${srcname} > ${TempPath}/${errfile}

  if [ `wc -l ${TempPath}/${errfile} | awk '{print $1}'` -gt 0 ]
  then
    Trace "ERR: [${srcname}] validate fail, see error record ${TempPath}/${errfile}"
    validstts=1
  fi
done

if [ ${validstts:-0} -eq 1 ]
then
  echo "ERROR|1 - Validate timestamp and key column fail."
  exit 1
else
  Trace "INF: Validate timestamp and key column success"
  rm -f ${TempPath}/USSD*_*.err
fi

  ##----------------------------------------
  ## :- FORMATTING DATA & REMOVE DUPLICATE
  ##----------------------------------------
Trace "INF: Formatting & Remove duplicate data ..."

for file in `ls ${TempPath}/TMPUSSD*_*.txt`
do 
  filename=`echo $(basename "${file}") | sed 's/^TMP//g'`

  #awk -F'|' '{print substr($1,1,19)"|"substr($2,1,3)"|"substr($3,1,12)"|"$4"|"$5"|"$6"|"$7"|"$8"|"$9"|"substr($10,1,10)"|"$11"|"$12"|"$13"|"$14"|"$15"|"$16"|"$17"|"$18"|"$19"|"$20"|"$21"|"$22}' ${file} | sort -u > ${TempPath}/${filename}
  awk -F'|' '{print substr($1,1,19)"|"substr($2,1,3)"|"substr($3,1,12)"|"$4"|"$5"|"$6"|"$7"|"$8"|"$9"|"substr($10,1,10)"|"$11"|"$12"|"$13"|"$14"|"$15"|"$16"|"$17"|"$18"|"$19"|"$20"|"$21"|"$22}' ${file} | sort -u | sed 's///g' > ${TempPath}/${filename}_1
  if [ $? -ne 0 ]
  then
    Trace "ERR: file [${filename}] fail"
    echo  "ERROR: file [${filename}] fail"
    exit 1
  fi
done

bgseq=0
bgpidlist=""
bgloglist=""
for file in `ls ${TempPath}/USSD*_*.txt_1`
do
  file_name=`basename ${file} | sed 's/\.txt_1/\.txt/g'`
  file_log=`echo ${file} | sed 's/\.txt_1/\.log/g'`
 # echo ${file_name}
 # echo ${file_log}

  (
  if [ `echo "${file_name}" | cut -d"_" -f1` = "USSD" ]
  then
    cat ${file} | \
    while read rline2
    do
      col13=`echo "${rline2}" | cut -d"|" -f11 | sed 's/\([\*,\+;#][\*,\+;#]*\)\([[0-9][0-9]*\)\(.*\)/\2/g'`
      nline=${rline2}"|"${col13:=-1}
      echo ${nline} >> ${TempPath}/${file_name}
    done
  else
    col13=`echo "${file_name}" | sed 's/'USSD'/''''/g' | cut -d'_' -f'1'`
    sed "s/$/|${col13}/g" ${file} > ${TempPath}/${file_name}
  fi

  if [ $? -ne 0 ]
  then 
    echo "ERR: generate ussd code [${file_name}] fail"
  fi
  ) > ${file_log} 2>&1 &

  bgpid=$! 
  bgpidlist="${bgpidlist} ${bgpid}"
  bgloglist="${bgloglist} ${file_log}"
  
  let bgseq=bgseq+1

  if [ ${bgseq} -eq 5 ]
  then
    for bgpid in ${bgpidlist}
    do
      ps -p ${bgpid} > /dev/null 2>&1
      if [ $? -eq 0 ]
      then
        wait ${pid}
        stts=$?
      fi
    done

    for bglog in ${bgloglist}
    do
      if [ `grep -ic ERR ${bglog} | awk '{print $1}'` -gt 0 ]
      then
        Trace "ERR: generate ussd code fail"
        echo  "ERROR: generate ussd code fail"
        exit 1
      else
        rm -f ${bglog}
      fi
    done

    bgpidlist=""
    bgloglist=""
    bgseq=0
  fi
done

#:- Trace backgroud process (for final round)
for pid in ${bgpidlist}
do
  ps -p ${pid} > /dev/null 2>&1
  if [ $? -eq 0 ]
  then
    wait ${pid}
    stts=$?
  fi
done

for bglog in ${bgloglist}
do
  if [ `grep -ic ERR ${bglog} | awk '{print $1}'` -gt 0 ]
  then
    Trace "ERR: generate ussd code fail"
    echo  "ERROR: generate ussd code fail"
    exit 1
  fi
done

for file in `ls ${TempPath}/USSD*_*.txt`
do 
  filename=`echo $(basename "${file}")`

  rm -f ${InputPath}/${filename}

  awk -F'|' '{print $1"|"$2"|"$3"|"$4"|"$5"|"$6"|"$7"|"$8"|"$9"|"$10"|"$11"|"$12"|"$13"|"$14"|"$15"|"$16"|"$17"|"$18"|"$19"|"$20"|"substr($23,1,6)"|"$21"|"substr($22,1,5)}' ${file} > ${InputPath}/${filename}
  if [ $? -ne 0 ]
  then
    Trace "ERR: file [${filename}] fail"
    echo  "ERROR: file [${filename}] fail"
    exit 1
  else
    Trace "INF: file [${filename}] success"
  fi
done;

Trace "INF: +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
Trace "INF: Finish Transform data for (USSD_ALL_TRAN) with successfully"
Trace "INF: +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo  "OK|0 - Set Pattern file success."
exit 0
