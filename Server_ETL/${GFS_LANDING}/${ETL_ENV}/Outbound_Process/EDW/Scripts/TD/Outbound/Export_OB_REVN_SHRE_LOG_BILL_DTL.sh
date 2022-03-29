#!/bin/ksh
##################################################################################################
#
# DESCRIPTION   : Export_OB_REVN_SHRE_LOG_BILL_DTL.sh
# AUTHOR        : Laddawan Taemdee
# CREATED DATE  : 2009-11-10
# USAGE         : Export_OB_REVN_SHRE_LOG_DTL_M.sh [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date]"
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2013-12-04    : Khachornpop W. : Modify support CBS
# 2014-02-02    : Khachornpop W. : Fix sum_Fileamnt show 0.00 in Total
# 2014-07-10    : Khachornpop W. : Using ORG_NM instead ORG_PARTY_ID because 1 partner have 2 id (CCB,CBS)
# 2017-03-17 | Thanapol P.  | change path output of user data.
#DROP TABLE IF EXISTS  DEWRKEDW.OB_TMP_LOG_BILL_DTL;
#CREATE TABLE DEWRKEDW.OB_TMP_LOG_BILL_DTL AS SELECT *  FROM STWRKEDW.OB_TMP_LOG_BILL_DTL;
#DROP TABLE IF EXISTS  DEWRKEDW.OB_TMP_LOG_BILL_DTL_FACT;
#CREATE TABLE DEWRKEDW.OB_TMP_LOG_BILL_DTL_FACT AS SELECT *  FROM STWRKEDW.OB_TMP_LOG_BILL_DTL_FACT;
#DROP TABLE IF EXISTS  DEWRKEDW.OB_TMP_FILE;
#CREATE TABLE DEWRKEDW.OB_TMP_FILE AS SELECT *  FROM STWRKEDW.OB_TMP_FILE;
#DROP TABLE IF EXISTS  DEWRKEDW.OB_BILL_FOOTER;
#CREATE TABLE DEWRKEDW.OB_BILL_FOOTER AS SELECT *  FROM STWRKEDW.OB_BILL_FOOTER;
##################################################################################################



############# Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ###########
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc


TOTAL_ROWS=0

Usage()
{
        echo "usage: ${PROGNAME} [Process Name] [Database Name] [Table Name] [Export File] [Log File] [Business Date]"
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

###PathName=$(dirname "${EXPORT_FILE}")
PathName=$(dirname "${EXPORT_FILE}")"/"
FileName=$(basename "${EXPORT_FILE}")

LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/Outbound_${PROCESS_NAME}_test.temp"
FileTempA3="${OutboundLogPath}/Outbound_${PROCESS_NAME}footer.temp"

LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"
LogFileName="${OutboundLogPath}/File_name.txt"

TrgtPath="${PathName}"
F_filename=${PathName}fullfilename.txt

OutFileName="subappcd_orgnm_blpdcd1_${Month}${Year}.log"

##******************************************************************
##2010-12-03  Add create directory
##--create path output
if ! [ -d ${PathName} ]
  then
     mkdir ${PathName}
fi

##--create path target
if ! [ -d ${TrgtPath} ]
  then
     mkdir ${TrgtPath}
fi

rm -f ${PathName}*1_${Month}${Year}.txt*
rm -f ${PathName}Chk_LogBill_${Month}${Year}.log
rm -f ${F_filename}
##******************************************************************


###################################################################
SCRIPT=`echo "SELECT  distinct  (ORG_NM||'|'||BLPD_CODE||'|'||SUB_APPL_CODE||'|'||FILE_NAME||'|'||COALESCE(CO_TYPE_NM,''))AS ''
                        FROM ${DB_AGG}.OB_TMP_FILE WHERE ORG_PARTY_ID IS NOT NULL;"`
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTempA}" -lf "${LogTemp}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
    return 9
fi

SubName="$(cat ${FileTempA}|sed 's/ (//g' |sed 's/ //g'|sed 's/(//g' |sed 's/ /_/g' | sed 's/)//g'|sed 's/.,//g')"

rm -f ${FileTempA}

###############################HEAD&BODY############################

iecho "INF: Starting Split File..." | tee -a ${LOGFILE}

tmplog=${PathName}log_check.log
ExportFile="${EXPORT_FILE}"
TgtFile="${EXPORT_FILE}"

for Line in $(echo "${SubName}")
do
         ORG_NM=$(echo ${Line} | awk -F"|" '{print $1}')                #ORG_NM
         BLPD_CODE=$(echo ${Line} | awk -F"|" '{print $2}')             #BLPD_CODE
         SUB_APPL_CODE=$(echo ${Line} | awk -F"|" '{print $3}')         #SUB_APPL_CODE
         F_NAME=$(echo ${Line} | awk -F"|" '{print $4}')                #[F_NAME].txt
         CO_TYPE_NM=$(echo ${Line} | awk -F"|" '{print $5}')            # DTAC,DTN
         echo ${F_NAME} >> ${F_filename} |tee /dev/null 2>&1

SCRIPT=`echo "SELECT ('H'||(SUBSTR(INVC_MNTH::VARCHAR(100),3,4))||(TO_CHAR(CAST(CUT_DATE as date ),'YYMMDD'))||OPTR_CODE) AS HEAD,
              ('D'||'  '||STRT_CALL_DATE||' '||SUBR_NUMB||DAIL_DIGT||'   '||STRT_CALL_TIME||TO_CHAR(CAST(SUM(CHRG_DURN)*100 AS INTEGER ), 'FM000000')||' '||TO_CHAR((SUM(CAST(NTWK_ACTY_ACTL_AMT  AS DEC(18,2)))*100)::INTEGER,'FM000000000')||' '||INVC_NUMB) AS BODY
              FROM ${DB_AGG}.OB_TMP_LOG_BILL_DTL
              WHERE  ORG_NM='${ORG_NM}'
              AND  BLPD_CODE ='${BLPD_CODE}'
              AND SUB_APPL_CODE ='${SUB_APPL_CODE}'
              AND COALESCE(CO_TYPE_NM,'') = '${CO_TYPE_NM}'
              GROUP BY
                SUBSTR(INVC_MNTH::VARCHAR(100),3,4)
                ,TO_CHAR(CAST(CUT_DATE AS DATE ),'YYMMDD')
                ,OPTR_CODE
                ,STRT_CALL_DATE
                ,SUBR_NUMB
                ,DAIL_DIGT
                ,STRT_CALL_TIME
                ,INVC_NUMB

              ORDER BY HEAD,STRT_CALL_DATE,SUBR_NUMB,DAIL_DIGT,STRT_CALL_TIME,SUM(CHRG_DURN)*100;"`
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${ExportFile}" -lf "${LOG_FILE_EXPORT}"

cat ${ExportFile} >${PathName}${F_NAME}.tmp


# SCRIPT3=`echo "SELECT   'F'||TO_CHAR(SUM(A.TOTL_REC)::INTEGER,'999999')||TO_CHAR((SUM(CAST(A.NTWK_ACTY_ACTL_AMT  AS DEC(18,2)))*100)::INTEGER,'9999999999')||'' AS ''
#                          FROM ${STGDB}.OB_BILL_FOOTER A
#                          LEFT JOIN ${TGTVDB}.MAPP_VAS_PRVD B
#                          ON A.ORG_PARTY_ID = B.PARTY_ID
#                          WHERE REPLACE(REPLACE(REPLACE(REPLACE(B.ORG_NM,' ',''),'(',''),')',''),'.,','') ='${ORG_NM}'
#                              AND A.BLPD_CODE ='${BLPD_CODE}'
#                              AND A.SUB_APPL_CODE ='${SUB_APPL_CODE}'
#                              AND COALESCE(A.CO_TYPE_NM,'') = '${CO_TYPE_NM}';"`

#EDIT BY G-ABLE TEAM CHANGE SCHEMA  
SCRIPT3=`echo "SELECT   'F'||TO_CHAR(SUM(A.TOTL_REC)::INTEGER,'FM000000')||TO_CHAR((SUM(CAST(A.NTWK_ACTY_ACTL_AMT  AS DEC(18,2)))*100)::INTEGER,'FM0000000000')||'' AS ''
                         FROM ${DB_AGG}.OB_BILL_FOOTER A
                         LEFT JOIN ${DB_AGG}.MAPP_VAS_PRVD B
                         ON A.ORG_PARTY_ID = B.PARTY_ID
                         WHERE REPLACE(REPLACE(REPLACE(REPLACE(B.ORG_NM,' ',''),'(',''),')',''),'.,','') ='${ORG_NM}'
                             AND A.BLPD_CODE ='${BLPD_CODE}'
                             AND A.SUB_APPL_CODE ='${SUB_APPL_CODE}'
                             AND COALESCE(A.CO_TYPE_NM,'') = '${CO_TYPE_NM}';"`

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT3}" -ef "${FileTempA}" -lf "${LogTemp}"


Footer=`cat ${FileTempA}`
echo ${ORG_NM}'|'${BLPD_CODE}'|'${SUB_APPL_CODE}'|'${F_NAME}'|'${Footer}'|'${CO_TYPE_NM} >> ${tmplog}


                textfile01=${PathName}${F_NAME}.tmp
                textfile02=${PathName}${F_NAME}.tmpf
                textfile03=${PathName}${F_NAME}.head
                textfile04=${PathName}${F_NAME}.headU
                textfile044=${PathName}${F_NAME}.headUU
                textfile05=${PathName}${F_NAME}
                textfile06=${PathName}${F_NAME}.tmpf

                > ${textfile05}
                awk -F"|" '{print $1}' ${textfile01} >> ${textfile03}

                sort -u ${textfile03} >> ${textfile04}

textfile044="$(cat ${textfile04})"

                for Line in $(echo "${textfile044}")
                do
                        tmphead=$(echo ${Line} | awk -F"|" '{print $1}')
                        echo ${tmphead} >>  ${textfile05}
                        grep ${tmphead} ${textfile01}|awk -F"|" '{print $2}' >> ${textfile05}
                        echo ' ' >> ${textfile05}
                done

cat ${FileTempA} >> ${textfile05}


rm -f ${LogTemp}
rm -f ${FileTempA}
rm -f ${ExportFile}
rm -f ${TgtFile}
rm -f ${textfile01}
rm -f ${textfile02}
rm -f ${textfile03}
rm -f ${textfile04}
rm -f ${textfile044}
rm -f ${textfile06}
rm -f ${tmpLogfile}

done

##########################################################################################################
####source from fact table ####
Log_file="$(cat ${tmplog})"
        for Line2 in  $(echo "${Log_file}")
                do
                org_nm=$(echo ${Line2}|awk -F"|" '{print $1}')
                prod_id=$(echo ${Line2}|awk -F"|" '{print $2}')
                sub_app_code=$(echo ${Line2}|awk -F"|" '{print $3}')
                file_name=$(echo ${Line2}|awk -F"|" '{print $4}')
                tmp_amnt_file=$(echo ${Line2}|awk -F"|" '{print $5}')
                co_type_nm=$(echo ${Line2}|awk -F"|" '{print $6}')
                tmp_amnt_file2="$(print ${tmp_amnt_file} |cut -c8-17|awk '{print $1}')"

SCRIPT=`echo "SELECT    FILE_NAME||'|'||SUM(A.TOTL_ACTL)AS ''
                        FROM ${DB_AGG}.OB_TMP_LOG_BILL_DTL_FACT A
                        LEFT JOIN ${DB_AGG}.MAPP_VAS_PRVD B
                        ON A.ORG_PARTY_ID = B.PARTY_ID
                        WHERE REPLACE(REPLACE(REPLACE(REPLACE(B.ORG_NM,' ',''),'(',''),')',''),'.,','') ='${org_nm}'
                        AND A.PROD_ID =(CASE WHEN '${prod_id}' ='a'THEN '28'
                                           WHEN  '${prod_id}' ='p' THEN '29'
                                           WHEN  '${prod_id}' ='s' THEN '30'
                                           WHEN  '${prod_id}' ='i'  THEN '31' END )
                        AND A.SUB_APP_CODE='${sub_app_code}'
                        AND COALESCE(A.CO_TYPE_NM,'')='${co_type_nm}'
                        GROUP BY A.SUB_APP_CODE,A.FILE_NAME;"`

STGEFILE=${PathName}LogChk_LogBill.`date +%Y%m%d%H%M%S`.$$.$RANDOM

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${STGEFILE}" -lf "${LogTemp}"

tmp=`cat ${STGEFILE}`
rm -f ${STGEFILE}
source_f=`echo ${tmp} | awk -F"|" '{print $2}'`

amnt_file="$(printf "%s\n" "scale = 2; ${tmp_amnt_file2}/100" | bc)"

if [ ${source_f} = ${amnt_file} ];
then
     equal1="YES"
else
     equal1="NO"
     equal_All="FAIL"
fi

Diff_f="$(echo ${source_f}-${amnt_file}|bc)"

tmpLogfile=${PathName}Chk_LogBill_${Month}${Year}.log
tmpLogfile2=${PathName}Chk_LogBill2_${Month}${Year}.log
tmpLogfile3=${PathName}Chk_LogBill3_${Month}${Year}.log

rm -f ${tmpLogfile}

printf "%14s %12.2f %30.2f %30.2f %20s\n" ${file_name} ${amnt_file} ${source_f} ${Diff_f} ${equal1} >> ${tmpLogfile2}|tee /dev/null 2>&1

done

sort -t '_' -k2 ${tmpLogfile2} >> ${tmpLogfile3} |tee /dev/null 2>&1
sum_Fileamnt=`awk 'BEGIN {print $2} {f=f+$2} END {printf("%18.2f",f)}' ${tmpLogfile3} | awk '{print $1}'|tee /dev/null 2>&1`
sum_Fileamnt=`awk 'BEGIN {print $2} {f=f+$2} END {printf("%18.2f",f)}' ${tmpLogfile3} | awk '{print $1}'|tee /dev/null 2>&1`
sum_Factamnt=`awk 'BEGIN {print $3} {f=f+$3} END {printf("%18.2f",f)}' ${tmpLogfile3} | awk '{print $1}'|tee /dev/null 2>&1`
sum_Diff=`awk 'BEGIN {print $4} {f=f+$4} END {printf("%18.2f",f)}' ${tmpLogfile3} | awk '{print $1}'|tee /dev/null 2>&1`

DiffAcept=$(echo ${sum_Diff}|awk '{if($1<1 && $1>-1) print "YES"; else print "NO"}')

if [ ${DiffAcept} == 'YES' ];
then
     equal2="YES"
else
     equal2="NO"
     equal_All="FAIL"
fi

echo "====================================================================================================================================" >> ${tmpLogfile}
echo "                                       RECONCILE TEXT BETWEEN FACT TABLE                                                                                                            " >> ${tmpLogfile}
echo "                                       LOG BILL FOR BUSINESS MONTH "${Year}${Month}"                                                                                                 " >> ${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}
echo "    Filename                              File_totl_amnt          Fact_totl_amnt                  Diff_amnt                   Status" >> ${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}
cat ${tmpLogfile3}  >>${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}
printf "%14s %20.2f %30.2f %30.2f %20s\n" 'Total' ${sum_Fileamnt} ${sum_Factamnt} ${sum_Diff} ${equal2} >> ${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}

#-- Append Detail --
STGEFILE=${PathName}LogChk_LogBill.`date +%Y%m%d%H%M%S`.$$.$RANDOM
sourceCheck="${PathName}sourceByTelpBill.txt"

SCRIPT=`echo "SELECT      TRIM(telp_type)||'|'||TRIM(FILE_NAME)||'|'||SUM(TOTL_ACTL)AS ''
          FROM ${DB_AGG}.OB_TMP_LOG_BILL_DTL_FACT
         GROUP BY telp_type,FILE_NAME;"`


. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${STGEFILE}" -lf "${LogTemp}"
rm -f ${sourceCheck}
while read file
do
        filename="$(echo ${file}|cut -d'|' -f2|sed 's/ (//g' |sed 's/ //g'|sed 's/(//g' |sed 's/ /_/g' | sed 's/)//g'|sed 's/.,//g')"
        echo ${file} |awk -F'|' '{print  $1"|'${filename}'|"$3}' >>${sourceCheck}

done < ${STGEFILE}

tempDtl=${PathName}LogBillDetl.log

awk 'NR>6' ${tmpLogfile} | head -2 | sort -r >${tmpLogfile3}

rm -f ${tempDtl}
while read Record
do
_filename=$(echo ${Record} |awk '{print $1}')
_filename_pfix=$(echo ${_filename}|cut -d'.' -f1)
_filename_sfix=$(echo ${_filename}|cut -d'.' -f2)

src_pp_amnt=$(grep "${_filename}" ${sourceCheck}| awk -F'|' '$1=="P"{print $3}')        ## "P" = Prepaid
src_po_amnt=$(grep "${_filename}" ${sourceCheck}| awk -F'|' '$1=="T"{print $3}')        ## "T" = Postpaid
src_pp_totl_amnt=$(echo ${src_pp_totl_amnt:-0}+${src_pp_amnt:-0}|bc)
src_po_totl_amnt=$(echo ${src_po_totl_amnt:-0}+${src_po_amnt:-0}|bc)

File_amnt=$(awk '{if($6) a=a+ $5; else b=b+$5}END{printf("%.2f " "%.2f\n", a/100,b/100)}' ${PathName}${_filename})
File_amnt_po=$(echo ${File_amnt}|awk '{print $1}')
File_amnt_pp=$(echo ${File_amnt}|awk '{print $2}')
File_totl_amnt_pp=$(echo ${File_totl_amnt_pp:-0}+${File_amnt_pp}|bc)
File_totl_amnt_po=$(echo ${File_totl_amnt_po:-0}+${File_amnt_po}|bc)

### Source file - file
PP_diff="$(printf "%s\n" "scale = 2; ${src_pp_amnt:-0}-(${File_amnt_pp:-0})" | bc)"
PO_diff="$(printf "%s\n" "scale = 2; ${src_po_amnt:-0}-(${File_amnt_po:-0})" | bc)"

PO_st=$(echo ${PO_diff}|awk '{if($1==0) print "YES"; else print "NO"}')
PP_st=$(echo ${PP_diff}|awk '{if($1==0) print "YES"; else print "NO"}')

TOTL_PP_DFF=$(echo ${TOTL_PP_DFF:-0}+${PP_diff}|bc)
TOTL_PO_DFF=$(echo ${TOTL_PO_DFF:-0}+${PO_diff}|bc)

PP_totl_st=$(echo ${TOTL_PP_DFF}|awk '{if($1>-1 && $1<1) print "YES"; else print "NO"}')
PO_totl_st=$(echo ${TOTL_PO_DFF}|awk '{if($1>-1 && $1<1) print "YES"; else print "NO"}')

printf "%14s %10.2f %30.2f %30.2f %20s\n" "${_filename_pfix}_pp.${_filename_sfix}" ${File_amnt_pp:-0} ${src_pp_amnt:-0} ${PP_diff} ${PP_st} >> ${tempDtl}
printf "%14s %10.2f %30.2f %30.2f %20s\n" "${_filename_pfix}_po.${_filename_sfix}" ${File_amnt_po:-0} ${src_po_amnt:-0} ${PO_diff} ${PO_st} >> ${tempDtl}

done < ${tmpLogfile3}

echo "\n\n\n\n\n" >> ${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}
echo "                                       RECONCILE TEXT BETWEEN FACT TABLE  BY PRODUCT                                                                                                     " >> ${tmpLogfile}
echo "                                        LOG BILL FOR BUSINESS MONTH "${Year}${Month}"                                                                                                 " >> ${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}
echo "    Filename                              File_totl_amnt          Fact_totl_amnt                  Diff_amnt                   Status" >> ${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}
cat ${tempDtl}  >>${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}
printf "%14s %10.2f %30.2f %30.2f %20s\n" 'Total  Prepaid ' ${File_totl_amnt_pp} ${src_pp_totl_amnt} ${TOTL_PP_DFF} ${PP_totl_st:-"YES"} >> ${tmpLogfile}
printf "%14s %10.2f %30.2f %30.2f %20s\n" 'Total Postpaid' ${File_totl_amnt_po} ${src_po_totl_amnt} ${TOTL_PO_DFF} ${PO_totl_st:-"YES"} >> ${tmpLogfile}
echo "====================================================================================================================================" >> ${tmpLogfile}

rm -f ${tempDtl} ${sourceCheck} ${tmpLogfile3} ${PathName}log_check.log ${tmpLogfile2}
rm -f ${PathName}LogChk_LogBill.*

echo "Chk_LogBill_${Month}${Year}.log" >> ${F_filename}|tee /dev/null 2>&1

FullFileName=""
regist_file="$(cat ${F_filename})"

for Line in $(echo ${regist_file})
do
        tot_regfile=$(echo ${Line} | awk '{print $1}')
        FullFileName="${FullFileName} ${PathName}${tot_regfile}"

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
               iecho "ERR: See Log (${PathName}Chk_LogBill_${Month}${Year}.log)" |tee -a ${LOGFILE}
               iecho "ERR: Output paths (${PathName}) " |tee -a ${LOGFILE}
        fi
   fi

return 0
