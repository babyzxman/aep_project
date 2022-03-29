#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Checknull_E2E.ksh                                           #
# Description    : Check null value of some coumn in source file                         #
# Create Date    : 28-AUG-2020                                                           #
# Author         :  I.                                                            #
##########################################################################################

usage()
{
   echo "++++++++++++++++++++++++  Usage Information ++++++++++++++++++++++++++++++"
   echo "Mode 1: "
   echo "For execute all feed name from config use command:"
   echo "    ksh Ebiz_OLAP_Checknull_E2E.ksh -exec all"
   echo "Mode 2: "
   echo "For execute all feed name from config use command:"
   echo "    ksh Ebiz_OLAP_Checknull_E2E.ksh -d <yyyymmdd>"
   echo "Mode 3: "
   echo "For execute by feed name and specify date use command:"
   echo "    ksh Ebiz_OLAP_Checknull_E2E.ksh -fn <feed name> -d <yyyymmdd>"
   echo "Mode 4: "
   echo "For execute by only feed name (use default current date) use command:"
   echo "    ksh Ebiz_OLAP_Checknull_E2E.ksh -fn <feed name>"
   echo "+++++++++++++++++++++++++++ Information ++++++++++++++++++++++++++++++++++"
   echo
   exit 0
}

get_input_param() {

  index=1
  while [ ${index} -le $# ]
  do
        eval "cmd=\${$index}"
        case ${cmd} in 
              -fn)   let index=index+1; eval "input_param_feedName=\${$index}" ;;
              -d)    let index=index+1; eval "input_param_date=\${$index}"  ;;
              -exec) let index=index+1; eval "input_param_exec=\${$index}"  ;;
              *) usage;;
        esac
        let index=index+1
  done

  if [ "%${input_param_feedName}" == "%" ]&&[ "%${input_param_date}" == "%" ]&&[ "%${input_param_exec}" == "%" ]
  then
    # read answer from user for continue
    read -t 10 -p "Do you want to excute all Feed Name from Configuration file (y/n): " ur_answer
    echo
    if [ "${ur_answer}" == "Y" ]||[ "${ur_answer}" == "y" ]
    then
        echo "Confirm, Excute by read all configuration file. Starting..."
    else
        usage
    fi
    read -t 10 -p "Please specify date<yyyymmdd> of source file or press enter for current date: " ur_date
    input_param_date=${ur_date}
    echo
  fi

    curDate=$(date +"%Y%m%d")
    dateval=${input_param_date:-${curDate}}
    dateYrMnth=$(echo ${dateval} | cut -c1-6)
    dateYr=$(echo ${dateval} | cut -c1-4)
    feedname=${input_param_feedName}
}

tm_echo()
{
    echo "# [$(date +"%Y%m%d %T")] $1" | tee -a ${logfile}
}

Start_inf()
{
    echo "##############################################################################" | tee -a ${logfile}
    echo "#                   Check Null Value of specify column"                         | tee -a ${logfile}
    echo "#                                  E2E                 "                        | tee -a ${logfile}
    echo "##############################################################################" | tee -a ${logfile}
}

count_col_val()
{
    f_src_file=$1
    f_colloc=$2

    totCountcol=0
    ls -1 ${f_src_file} | while read fname 
    do
        # Check type of file 
        zipfileflag=$(file ${fname} | awk '{print $2}' | cut -c1-8)
        
        if [ "${zipfileflag}" == "compress" ]
        then
            openfilemethod="zcat ${fname}"
        else
            openfilemethod="cat ${fname}"
        fi
        
        CountColVal=$(eval ${openfilemethod} | awk -v pcm=${f_colloc} -F"|" '{print $pcm}' | awk NF | wc -l)
        totCountcol=$(echo ${totCountcol} + ${CountColVal} | bc)
    done
    echo ${totCountcol}
}

count_line()
{
    f_src_file=$1
    f_colloc=$2

    totCountline=0
    ls -1 ${f_src_file} | while read fname 
    do
        # Check type of file 
        zipfileflag=$(file ${fname} | awk '{print $2}' | cut -c1-8)
        
        if [[ "${zipfileflag}" == "compress" ]] 
        then
            Countline=$(zcat ${fname} | wc -l)
        else
            Countline=$(cat ${fname} | wc -l)
        fi
        totCountline=$(echo ${totCountline} + ${Countline} | bc)
    done
    echo ${totCountline}
}

#######################################################
# Main Program
#######################################################
logfile=$(pwd)/$(basename $0).$(date +"%Y%m%d%H%M%S").log
#--------------------------------------------------------------------------------------------------
#:- Initialize log file
#--------------------------------------------------------------------------------------------------
> ${logfile}
get_input_param $@
Start_inf
tm_echo "Input parameter"
if [ "%${input_param_feedName}" != "%" ]; then tm_echo "Parameter Feed name : ${input_param_feedName}"; fi
if [ "%${input_param_date}"     != "%" ]; then tm_echo "Parameter Date : ${input_param_date}";      fi
if [ "%${input_param_exec}"     != "%" ]; then tm_echo "Parameter Exec : ${input_param_exec}";      fi
tm_echo "-----------------------------------------------------"

conf_file=list_check_null_E2E.txt
CountColVal=0

# input config
# feed name|position column|column name|flag|encoding|path file
# ar_autopay_response|7|bank_acct_name|y|Unicode|/gfs_landing1/SRC_DATA/CBS/DTAC/AR_POP/<YYYYMMDD>/<YYYYMMDD>_AR_AUTOPAY_RESPONSE_*.DAT.Z

if ! [ -f ${conf_file} ]
then
    tm_echo "Cannot found configuration of check null source file"
    tm_echo "Please check: ${conf_file} location"
    exit 4
fi

if [ "${feedname}" == "" ]
then
    cmdVal="cat ${conf_file}"
    outfile=Result_check_null_E2E_${dateval}.txt
else
    cmdVal="grep -i ${feedname}\| ${conf_file}"
    # Check feed name are exists in config file
    chk_fd=$(eval ${cmdVal})
    if [ "%${chk_fd}" == "%" ]
    then
        tm_echo "Cannot found this \"${feedname}\" value in \"${conf_file}\" configuration file."
        tm_echo "Please check your feed name and try again."
        exit 4
    fi
    outfile=Result_check_null_E2E_of_${feedname}_${dateval}.txt
fi

#--------------------------------------------------------------------------------------------------
#:- Initialize output file
#--------------------------------------------------------------------------------------------------
> ${outfile}

eval ${cmdVal} | awk NF | while read l_feedconf
do
    #colloc=$(grep -i ${feedname} ${conf_file} | awk -f"|" '{print $2}')
    ifeedname=$(echo ${l_feedconf} | awk -F"|" '{print $1}')
    icolloc=$(echo ${l_feedconf} | awk -F"|" '{print $2}')
    collocnm=$(echo ${l_feedconf} | awk -F"|" '{print $3}')
    encodetxt=$(echo ${l_feedconf} | awk -F"|" '{print $5}')
    # column postion + 1 เพราะเค้า start จาก 0  awk นับ 1
    colloc=$(echo ${icolloc} + 1 | bc)
    #src_file=$(grep -i ${feedname} ${conf_file} | awk -f"|" '{print $6}' | sed s/<YYYYMMDD>/dateval/g )
    src_file=$(echo ${l_feedconf} | awk -F"|" '{print $6}' | sed "s/<YYYYMMDD>/${dateval}/g" | sed "s/<YYYYMM>/${dateYrMnth}/g" | sed "s/<YYYY>/${dateYr}/g")

    if [ -f ${src_file} ]
    then
        
        totCountVal=$(count_col_val ${src_file} ${colloc})
        totline=$(count_line ${src_file} ${colloc})
        
        # check require variable
        tm_echo "Checking null value of:"
        tm_echo "    Source path: ${src_file%/*}"
        tm_echo "    Source file: ${src_file##*/}"
        tm_echo "    Column name: ${collocnm}"
        tm_echo "    Column position: ${colloc}"
        tm_echo "    Total Line of file: ${totline}"
        tm_echo "    Count value of column: ${totCountVal}"
        if [ "${totline}" == "0" ]&&[ "${totCountVal}" == "0" ]
        then
            comp_txt="Source file is empty"
        elif [ "${totline}" == "${totCountVal}" ]
        then
            comp_txt="This column OK, Total line are ${totline}"
        else
            comp_txt="This column have null value, Total line are ${totline}"
        fi
    else
        tm_echo "Not found source file: ${src_file}"
        comp_txt="Source file doesn't exists, ${src_file##*/}"
        totCountVal=""
    fi
    dateval_dash_fmt=$(echo ${dateval} | awk '{print substr($1,1,4)"-"substr($1,5,2)"-"substr($1,7,2)}')
    echo "${ifeedname}|${icolloc}|${collocnm}|${encodetxt}|${totCountVal}|${totline}|${dateval_dash_fmt}" >> ${outfile}
done

tm_echo "#######################################################"
tm_echo "You can see the out put file: $outfile"
tm_echo "#######################################################"

exit 0

