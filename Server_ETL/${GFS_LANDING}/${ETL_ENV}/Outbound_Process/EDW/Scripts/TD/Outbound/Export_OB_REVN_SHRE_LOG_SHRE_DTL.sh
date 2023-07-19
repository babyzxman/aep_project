#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_OB_REVN_SHRE_LOG_SHRE_DTL.sh
# AUTHOR		: Laddawan Taemdee
# CREATED DATE		: 2009-11-05
# USAGE			: Export_OB_REVN_SHRE_LOG_SHRE_DTL_M.sh [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2013-09-23 | Chokchai Th. | Add aggregating of ${STGDB}.OB_FILE_LOG_SHRE join ${STGDB}.OB_SHRE_FOOTER for CBS
# 2014-04-29 | Chokchai Th. | Changed in section of "Export file_name" from "a.CO_TYPE_CD=b.CO_TYPE_CD" to "COALESCE(a.CO_TYPE_CD,0)=COALESCE(b.CO_TYPE_CD,0)" to avoid null value .
# 2014-07-10    : Khachornpop W. : Using ORG_NM instead ORG_PARTY_ID because 1 partner have 2 id (CCB,CBS)
# 2017-03-17 | Thanapol P.  | change path output of user.
# 2023-07-19 | Chantanat M | Add else if(length($2)==38) a=a+substr($2,15,10);  
##################################################################################################

############# Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ###########
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc


TOTAL_ROWS=0

Usage()
{
	echo "usage: ${PROGNAME} [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date]"
}


if [ $# -eq 6 ];
then
	PROCESS_NAME=$1
	DB=$2
	TABLE_NAME=$3
	EXPORT_FILE=$4
	LOG_FILE_EXPORT=$5
	BUSINESSDATE=$6
else
	Usage
	return 9
fi

DB=`echo ${DB} | tr '[:upper:]' '[:lower:]'`

##### Get Configuration file #####

. ${TDENV}/EDW/CONF/TD/Database_Component.inc



Day="$(echo "${BUSINESSDATE}" | cut -c9-10)"
Month="$(echo "${BUSINESSDATE}" | cut -c6-7)"
Year="$(echo "${BUSINESSDATE}" | cut -c1-4)"


PathName=$(dirname "${EXPORT_FILE}")
FileName=$(basename "${EXPORT_FILE}")

LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/Outbound_${PROCESS_NAME}_test.temp"
FileTempA3="${OutboundLogPath}/Outbound_${PROCESS_NAME}footer.temp"

LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"
LogFileName="${OutboundLogPath}/File_name.txt"

PathName=$(dirname "${EXPORT_FILE}" )

OutFilePath="${PathName}/"
OutFileName="LogShare_${Month}${Year}.log"

rm -f ${PathName}/*2_${Month}${Year}.txt*
rm -f ${tmpLogfile}
rm -f ${PathName}/Chk_LogShare_${Month}${Year}.log

##******************************************************************
##--create path output
#echo "check PathName=${PathName}" ##Chok must remove when deploy
if ! [ -d ${PathName} ]
  then
     mkdir -p ${PathName} ${OutFilePath}/LOG
fi
##******************************************************************


######################Export file_name###########################
SCRIPT=`echo "SELECT ('H' || A.END_OF_MNTH || A.PROC_DATE || COALESCE(A.OPTR_CODE,'')) || '|' || (COALESCE(CAST(A.INVC_NUMB AS CHAR(14)),'') ||
       TO_CHAR(CAST((CAST(SUM(CAST(A.NTWK_ACTY_ACTL_AMT AS DECIMAL(18, 2))) AS DEC(18, 2)) * 100) AS INTEGER ), 'FM000000000') ||
       TO_CHAR(CAST((CAST(SUM(CAST(A.NTWK_ACTY_SHRE_AMT AS DECIMAL(18, 2))) AS DEC(18, 2)) * 100) AS INTEGER ), 'FM000000000') ||
       COALESCE(A.OPTR_CODE,'')) || '|' || COALESCE(TRIM(A.FILE_NAME),'') || '|' || 'F' ||
       TO_CHAR(SUM(B.TOTL_REC),'FM000000') ||
       TO_CHAR(SUM(B.NTWK_ACTY_ACTL_AMT) * 100,'FM0000000000') ||
       TO_CHAR(SUM(B.NTWK_ACTY_SHRE_AMT) * 100,'FM0000000000') AS ''
FROM ${DB_AGG}.OB_FILE_LOG_SHRE A
JOIN ${DB_AGG}.MAPP_VAS_PRVD MAPP
ON A.ORG_PARTY_ID = MAPP.PARTY_ID
JOIN ( SELECT PRVD.ORG_NM,BLPD_CODE,SUB_APPL_CODE,CO_TYPE_CD
            ,SUM(TOTL_REC)TOTL_REC
            ,SUM(NTWK_ACTY_ACTL_AMT)NTWK_ACTY_ACTL_AMT
            ,SUM(NTWK_ACTY_SHRE_AMT)NTWK_ACTY_SHRE_AMT
        FROM ${DB_AGG}.OB_SHRE_FOOTER FOOTER
        JOIN ${DB_AGG}.MAPP_VAS_PRVD PRVD
        ON FOOTER.ORG_PARTY_ID = PRVD.PARTY_ID
        GROUP BY 1,2,3,4 ) B
	ON MAPP.ORG_NM=B.ORG_NM
	AND A.BLPD_CODE=B.BLPD_CODE
	AND A.SUB_APPL_CODE=B.SUB_APPL_CODE
	AND COALESCE(A.CO_TYPE_CD,0)=COALESCE(B.CO_TYPE_CD,0)
GROUP BY A.FILE_NAME, A.END_OF_MNTH, A.PROC_DATE, A.OPTR_CODE, A.INVC_NUMB
ORDER BY A.FILE_NAME, A.END_OF_MNTH, A.PROC_DATE, A.OPTR_CODE, A.INVC_NUMB;"`

STGEFILE=${PathName}/LogChk_LogShare.`date +%Y%m%d%H%M%S`.$$.$RANDOM

SRC_FILE_HERD=${PathName}/SRC_FILE_HERD.txt
SUM_FILE=${PathName}/sum_amnt_file.txt
FILENAME_LIST=${PathName}/FILENAME_LIST.txt
F_filename=${PathName}/fullfilename_share.txt

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${STGEFILE}" -lf "${LOG_FILE_EXPORT}"

#header,filename,footer
cut -d'|' -f1,3,4 ${STGEFILE} |sort -u > ${SRC_FILE_HERD}
cut -d'|' -f2,3 ${SRC_FILE_HERD} |sort -u > ${FILENAME_LIST}

rm -f ${SUM_FILE}

while read filename
do
    FNAME=$(echo ${filename}|cut -d'|' -f1 | sed 's/ (//g' |sed 's/ //g'|sed 's/(//g' |sed 's/ /_/g' | sed 's/)//g'|sed 's/.,//g')
    echo ${FNAME} >> ${F_filename} |tee /dev/null 2>&1
    FOOTER=$(echo ${filename}|cut -d'|' -f2)
    grep "${filename}" ${STGEFILE} >${SRC_FILE_HERD}.tmp
    hlist=$(grep "${filename}" ${SRC_FILE_HERD}|cut -d'|' -f1)
    SUM_AMNT_FILE=0

    rm -f ${PathName}/${FNAME}
    for header in ${hlist}
    do
        echo "${header}" >>${PathName}/${FNAME}
        grep "${header}|" ${SRC_FILE_HERD}.tmp|awk -F'|' '{printf("%-3s%36s\n","D  ",$2)}'  >>${PathName}/${FNAME}
        printf "\n" >>${PathName}/${FNAME}
    done
    echo "${FOOTER}" >>${PathName}/${FNAME}

    echo "######################################### ${PathName}/${FNAME} "
    echo "${PathName}/${FNAME}"
    cat  ${PathName}/${FNAME}
    echo "#########################################"
    ##awk '{if(length($2)==36) a=a+substr($2,15,9); else a=a+substr($2,1,9)}END{printf("%s%.2f\n","'${FNAME}'|",a/100)}' ${PathName}/${FNAME}>>${SUM_FILE}
	awk '{if(length($2)==36) a=a+substr($2,15,9); else if(length($2)==38) a=a+substr($2,15,10); else a=a+substr($2,1,9)}END{printf("%s%.2f\n","'${FNAME}'|",a/100)}' ${PathName}/${FNAME}>>${SUM_FILE}
    iecho "SUM_FILE=`cat $SUM_FILE`"
    rm -f ${SRC_FILE_HERD}.tmp
done <${FILENAME_LIST}

rm -f  ${FILENAME_LIST} ${SRC_FILE_HERD} ${STGEFILE}

##########################Cross_Check_data_with_fact_table######################

STGEFILE=${PathName}/LogChk_LogShre.`date +%Y%m%d%H%M%S`.$$.$RANDOM
sourceCheck="${PathName}/sourceByTelpShre.txt"
SCRIPT=`echo "SELECT TRIM(FILE_NAME)||'|'||SUM(TOTL_ACTL)AS ''
FROM ${DB_AGG}.OB_TMP_LOG_SHRE_DTL_FACT
GROUP BY FILE_NAME;"`

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${STGEFILE}" -lf "${LogTemp}"
rm -f ${sourceCheck}


sed 's/ (//g' ${STGEFILE}|sed 's/ //g'|sed 's/(//g'|sed 's/ /_/g'| sed 's/)//g'|sed 's/.,//g'>${sourceCheck}
echo "========================cat sourceCheck=$sourceCheck==========================" #by Chok for debugging
cat $sourceCheck
echo "=================================================="
#####################################################################
tot_tempDtl=${PathName}/LogShreDetl_tot.log
rm -f ${tot_tempDtl}

tmpLogfile=${PathName}/Chk_LogShare_${Month}${Year}.log
while read Record
do
print $Record
File_name=$(echo ${Record} |awk -F'|' '{print $1}')
File_amnt=$(echo ${Record} |awk -F'|' '{print $2}')

#echo "=======File_name $File_name ; File_amnt $File_amnt =========" #by Chok for debugging

Fact_amnt=$(grep "${File_name}" ${sourceCheck}|awk -F'|' '{print $2}') 		## amnth of fact table

#echo "=======File_name $File_name ; Fact_amnt $Fact_amnt =========" #by Chok for debugging

Amnt_diff="$(printf "%s\n" "scale = 2; ${Fact_amnt:-0}-(${File_amnt:-0})" | bc)"
TOTL_DFF=$(echo ${TOTL_DFF:-0}+${Amnt_diff}|bc)

Status=$(echo ${Amnt_diff}|awk '{if($1==0) print "YES"; else print "NO"}')
Status_tot=$(echo ${TOTL_DFF}|awk '{if($1>-1 && $1<1) print "YES"; else print "NO"}')

printf "%14s %10.2f %30.2f %30.2f %20s\n" "${File_name}" ${File_amnt:-0} ${Fact_amnt:-0} ${Amnt_diff} ${Status} >> ${tot_tempDtl}|tee /dev/null 2>&1

echo "TOTL_PP_DFF : ${TOTL_PP_DFF}"
echo "TOTL_PO_DFF : ${TOTL_PO_DFF}"
printf "%14s %10.2f %30.2f %30.2f %20s\n" "${File_name}" ${File_amnt:-0} ${Fact_amnt:-0} ${Amnt_diff} ${Status} 

done <${SUM_FILE}

TOTL_file=$(awk -F"|" 'BEGIN {print $2} {f=f+$2} END {printf("%18.2f\n",f)}' ${SUM_FILE})
TOTL_fact=$(awk -F"|" 'BEGIN {print $2} {f=f+$2} END {printf("%18.2f\n",f)}' ${sourceCheck})



echo "====================================================================================================================================" >> ${tmpLogfile}
echo "                                                      RECONCILE TEXT BETWEEN FACT TABLE                                                                                                            " >> ${tmpLogfile}
echo "                                                               ---- LOG SHARE ----                                                           " >> ${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}
echo "    Filename				File_totl_amnt		Fact_totl_amnt			Diff_amnt		    Status" >> ${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}
cat ${tot_tempDtl}  >>${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}
printf "%14s %10.2f %30.2f %30.2f %20s\n" "Total ::		" ${TOTL_file:-0} ${TOTL_fact:-0} ${TOTL_DFF} ${Status_tot}>> ${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}

rm -f ${sourceCheck}

#-- Append Detail --
STGEFILE=${PathName}/LogChk_LogShre.`date +%Y%m%d%H%M%S`.$$.$RANDOM
sourceCheck="${PathName}/sourceByTelpShre.txt"
SCRIPT=`echo "SELECT      TRIM(TELP_TYPE)||'|'||TRIM(FILE_NAME)||'|'||SUM(TOTL_ACTL)AS ''
FROM ${DB_AGG}.OB_TMP_LOG_SHRE_DTL_FACT
GROUP BY TELP_TYPE,FILE_NAME;"`

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${STGEFILE}" -lf "${LogTemp}"

rm -f ${sourceCheck}
while read file
do
	filename="$(echo ${file}|cut -d'|' -f2|sed 's/ (//g' |sed 's/ //g'|sed 's/(//g' |sed 's/ /_/g' | sed 's/)//g'|sed 's/.,//g')"
	echo ${file} |awk -F'|' '{print  $1"|'${filename}'|"$3}' >>${sourceCheck}|tee /dev/null 2>&1
done <${STGEFILE}

tempDtl=${PathName}/LogShreDetl.log

rm -f ${tempDtl}

echo "sourceCheck : ${sourceCheck}"

while read Record
do

_filename=$(echo ${Record} |awk '{print $1}')
_filename_pfix=$(echo ${_filename}|cut -d'.' -f1)
_filename_sfix=$(echo ${_filename}|cut -d'.' -f2)

src_pp_amnt=$(grep "${_filename}" ${sourceCheck}| awk -F'|' '$1=="P"{print $3}')	## "P" = Prepaid
src_po_amnt=$(grep "${_filename}" ${sourceCheck}| awk -F'|' '$1=="T"{print $3}')	## "T" = Postpaid
src_pp_totl_amnt=$(echo ${src_pp_totl_amnt:-0}+${src_pp_amnt:-0}|bc)
src_po_totl_amnt=$(echo ${src_po_totl_amnt:-0}+${src_po_amnt:-0}|bc)

##File_amnt=$(awk '{if(length($2)==36) a=a+ substr($2,15,9); else b=b+substr($2,1,9)}END{printf("%.2f " "%.2f\n", a/100,b/100)}' ${PathName}/${_filename})
File_amnt=$(awk '{if(length($2)==36) a=a+ substr($2,15,9);else if(length($2)==38) a=a+substr($2,15,10);  else b=b+substr($2,1,9)}END{printf("%.2f " "%.2f\n", a/100,b/100)}' ${PathName}/${_filename})

File_amnt_po=$(echo ${File_amnt}|awk '{print $1}')
File_amnt_pp=$(echo ${File_amnt}|awk '{print $2}')
File_totl_amnt_pp=$(echo ${File_totl_amnt_pp:-0}+${File_amnt_pp}|bc)
File_totl_amnt_po=$(echo ${File_totl_amnt_po:-0}+${File_amnt_po}|bc)

### Source file - file
PP_diff="$(printf "%s\n" "scale = 2; ${src_pp_amnt:-0}-(${File_amnt_pp:-0})" | bc)"
PO_diff="$(printf "%s\n" "scale = 2; ${src_po_amnt:-0}-(${File_amnt_po:-0})" | bc)"

TOTL_PP_DFF=$(echo ${TOTL_PP_DFF:-0}+${PP_diff}|bc)
TOTL_PO_DFF=$(echo ${TOTL_PO_DFF:-0}+${PO_diff}|bc)

echo "TOTL_PP_DFF : ${TOTL_PP_DFF}"
echo "TOTL_PO_DFF : ${TOTL_PO_DFF}"

PO_st=$(echo ${PO_diff}|awk '{if($1==0) print "YES"; else print "NO"}')
PP_st=$(echo ${PP_diff}|awk '{if($1==0) print "YES"; else print "NO"}')
PP_totl_st=$(echo ${TOTL_PP_DFF}|awk '{if($1>-1 && $1<1) print "YES"; else print "NO"}')
PO_totl_st=$(echo ${TOTL_PO_DFF}|awk '{if($1>-1 && $1<1) print "YES"; else print "NO"}')

printf "%14s %10.2f %30.2f %30.2f %20s\n" "${_filename_pfix}_pp.${_filename_sfix}" ${File_amnt_pp:-0} ${src_pp_amnt:-0} ${PP_diff} ${PP_st} >> ${tempDtl}
printf "%14s %10.2f %30.2f %30.2f %20s\n" "${_filename_pfix}_po.${_filename_sfix}" ${File_amnt_po:-0} ${src_po_amnt:-0} ${PO_diff} ${PO_st} >> ${tempDtl}

done <${tot_tempDtl}

echo "" >> ${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}
echo "                                                      RECONCILE TEXT BETWEEN FACT TABLE  BY DETAIL                                                                                        " >> ${tmpLogfile}
echo "                                                                   ---- LOG SHARE ----                                                           " >> ${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}
echo "    Filename				File_totl_amnt		Fact_totl_amnt			Diff_amnt		    Status" >> ${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}
cat ${tempDtl}  >>${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}
printf "%14s %20.2f %30.2f %30.2f %20s\n" 'Total  Prepaid' ${File_totl_amnt_pp} ${src_pp_totl_amnt} ${TOTL_PP_DFF} ${PP_totl_st:-"YES"} >> ${tmpLogfile}
printf "%14s %20.2f %30.2f %30.2f %20s\n" 'Total Postpaid' ${File_totl_amnt_po} ${src_po_totl_amnt} ${TOTL_PO_DFF} ${PO_totl_st:-"YES"} >> ${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}

rm -f ${SUM_FILE}
rm -f ${PathName}/LogChk_LogShare.*
rm -f ${tmpLogfile3}
rm -f ${PathName}/log_check.log
rm -f ${PathName}/LogChk_LogShre.*
rm -f ${tmpLogfile2}
rm -f ${tmplog}
rm -f ${tempDtl}
rm -f ${sourceCheck}
rm -f ${tot_tempDtl}

echo "Chk_LogShare_${Month}${Year}.log" >> ${F_filename}|tee /dev/null 2>&1

FullFileName=""
regist_file="$(cat ${F_filename})"

for Line in $(echo ${regist_file})
do
	tot_regfile=$(echo ${Line} | awk '{print $1}')
	FullFileName="${FullFileName} ${PathName}/${tot_regfile}"

done

rm -f ${F_filename}

RETURN_CODE=$?
   if [ ${RETURN_CODE} -ne 0 ]
   then
            iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
            iecho "ERR: See Log File (${LOGFILEOutbound})" | tee -a ${LOGFILE}
            return 9
   else
	if [[ ${PP_totl_st} == NO || ${PO_totl_st} == NO ]]
	then
               iecho "ERR: Reconcile Text between FACT table Status fail " |tee -a ${LOGFILE}
               iecho "ERR: See Log (${PathName}/Chk_LogShare_${Month}${Year}.log)" |tee -a ${LOGFILE}
               iecho "ERR: Output paths (${PathName}) " |tee -a ${LOGFILE}
               return 9
        fi
   fi

return 0
