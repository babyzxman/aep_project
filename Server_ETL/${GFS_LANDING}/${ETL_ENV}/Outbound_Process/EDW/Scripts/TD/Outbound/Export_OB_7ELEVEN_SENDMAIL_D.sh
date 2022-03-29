#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_7ELEVEN_SENDMAIL_D
# AUTHOR       : Naruebet H.
# CREATED DATE : 2010-09-08
# USAGE        : Export_OB_7ELEVEN_SENDMAIL_D.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#
#=================================================================================================

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

Usage()
{
  echo "usage: ${PROGNAME} [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]"
}

if [ $# -eq 6 ]
then
  PROCESS_NAME=$1
  DB=$2
  TABLE_NAME=$3
  EXPORT_FILE_NAME=$4
  LOG_FILE_EXPORT=$5
  BUSINESSDATE=$6
else
  Usage
  return 9
fi

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

LogTemp="${OutboundLogPath}/Log_Outbound_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/Export_File_${PROCESS_NAME}.temp"

SCRIPT_PATH=$(dirname ${FullFileName})
YEAR=${sed_year4}
MONTH=${sed_mnth}
DAY=${sed_day}

FullFileName=${SCRIPT_PATH}/${SCRIPT_NAME}
###############################################################################
#                       Start � Load Header PrpRfll7Eleven                    #
###############################################################################
SCRIPT_NAME=HedrRfll7_${YEAR}${MONTH}${DAY}
H_STGEFILE=${SCRIPT_PATH}/${SCRIPT_NAME}.out
TOTAL_ROWS=0

if [ ${DAY} = "01" ]
then
   Scripts=`echo "select
   CAST(COALESCE(trim(total),'!') AS VARCHAR(255)),
   CAST(COALESCE(trim(ncnt::VARCHAR(30)),'!') AS VARCHAR(255)),
   CAST(COALESCE(trim(''),'!') AS VARCHAR(255))"
   echo "from (select 'A' as total , count(*) as ncnt "
   echo "      from ${TGTVDB}.DAIL_PRP_RFLL_7_ELEVEN "
   echo "      where RFLL_DT=CAST('${YEAR}-${MONTH}-${DAY}' as date) "
   echo "        and CAST(REC_START_DT AS DATE)=DATE'${BUSINESSDATE}'"
#   echo "        and  rfll_tm >= '07:00:01.000000' "
#   echo "        and  rfll_tm <= '23:59:59.000000' "
   echo "        and tran_type <>'D' "
   echo "      union all "
   echo "      select tran_type as total , count(*) as ncnt "
   echo "      from ${TGTVDB}.DAIL_PRP_RFLL_7_ELEVEN "
   echo "      where  RFLL_DT=CAST('${YEAR}-${MONTH}-${DAY}' as date) "
   echo "      and   CAST(REC_START_DT AS DATE)=DATE'${BUSINESSDATE}'"
#   echo "      and  rfll_tm >= '07:00:01.000000' "
#   echo "      and  rfll_tm <= '23:59:59.000000' "
   echo "      and tran_type <>'D' "
   echo "      and ( tran_type <> 'O' or (  tran_type ='O' and remk1 is null  ))"
   echo "      group by 1) x ;"`
else
   Scripts=`echo "select
   CAST(COALESCE(trim(total),'!') AS VARCHAR(255)),
   CAST(COALESCE(trim(ncnt::VARCHAR(30)),'!') AS VARCHAR(255)),
   CAST(COALESCE(trim(''),'!') AS VARCHAR(255))"
   echo " from (select 'A' as total , count(*) as ncnt "
   echo "       from ${TGTVDB}.DAIL_PRP_RFLL_7_ELEVEN "
   echo "       where RFLL_DT=CAST('${YEAR}-${MONTH}-${DAY}' as date) "
   echo "         and CAST(REC_START_DT AS DATE)=DATE'${BUSINESSDATE}'"
   echo "         and tran_type <>'D' "
   echo "       union all "
   echo "       select tran_type as total , count(*) as ncnt "
   echo "       from ${TGTVDB}.DAIL_PRP_RFLL_7_ELEVEN "
   echo "       where RFLL_DT=CAST('${YEAR}-${MONTH}-${DAY}' as date) "
   echo "         and CAST(REC_START_DT AS DATE)=DATE'${BUSINESSDATE}'"
   echo "         and tran_type <>'D' "
   echo "         and ( tran_type <> 'O' or (  tran_type ='O' and remk1 is null  ))"
   echo "       group by 1) x ;"`
fi
#   . ${unloadhp} "${DB}" "${Scripts}" "${H_STGEFILE}" "" "HedrRfll7_Eleven" > /dev/null
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${Scripts}" -ef "${H_STGEFILE}" -lf "${LOG_FILE_EXPORT}"
RETURN_CODE=$?
TOTAL_ROWS=$( expr ${TOTAL_ROWS} + ${ACTIVITY_COUNT} )

if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Load HedrRfll7_Eleven file ... failed" | tee -a ${LOGFILE}
    iecho "INF: See Log File (${LogTemp})" | tee -a ${LOGFILE}
    Func_ErrorExit 3013
#else
#    iecho "INF: Export HedrRfll7_Eleven file Success." | tee -a ${LOGFILE}
fi

FullFileName=${H_STGEFILE}

###############################################################################
#                       Start � Load Detail PrpRfll7Eleven                    #
###############################################################################

 for Type in O M U
 do
	SCRIPT_NAME=DetlPrpRfll7_${Type}_${YEAR}${MONTH}${DAY}
	D_STGEFILE=${SCRIPT_PATH}/${SCRIPT_NAME}.out
	T_STGEFILE=${SCRIPT_PATH}                            
	Scripts=`echo "SELECT
           CAST(COALESCE(trim(TRAN_ID),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(CAST(RFLL_DT AS VARCHAR(10))),'') AS VARCHAR(255)),
           CAST(COALESCE(trim(BANK_CD),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(CHNL_CD),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(TRAN_TYPE),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(CAST(BUSINESSDATE AS VARCHAR(10))),'') AS VARCHAR(255)),
           CAST(COALESCE(trim(CAST(RFLL_DT AS VARCHAR(10))),'') AS VARCHAR(255)),
           CAST(COALESCE(trim(CAST(RFLL_TM AS VARCHAR(10))),'') AS VARCHAR(255)),
           CAST(COALESCE(trim(BILL_AMT::VARCHAR(30)),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(BILL_RND_AMT::VARCHAR(30)),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(TO_CHAR(BILL_VAT_AMT,'FM999999999999.9990')),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(TTL_AMT::VARCHAR(30)),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(DTPVTB.SECUREACCESS('AlphaNumeric',MOBILE_NUM)),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(SUBR_NUM),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(PROV_RET_CD::VARCHAR(30)),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(TRAN_LATE_STATE_SEQ::VARCHAR(30)),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(TRAN_STATE_FLAG::VARCHAR(30)),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(FROM_SYSTEM),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(TO_SYSTEM),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(SRVC_ID::VARCHAR(30)),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(REF_NUM),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(PROV_REF_NUM),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(BAT_NUM),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(CAST(SYSTEM_DT AS VARCHAR(19))),'') AS VARCHAR(255)),
           CAST(COALESCE(trim(CAST(REC_START_DT AS VARCHAR(19))),'') AS VARCHAR(255)),
           CAST(COALESCE((CASE WHEN tran_type = 'O' THEN trim(REMK1) ELSE '' END),'!') AS VARCHAR(255)),
           CAST(COALESCE(trim(''),'!') AS VARCHAR(255))"
  echo "FROM ${TGTVDB}.DAIL_PRP_RFLL_7_ELEVEN  "
  echo "WHERE RFLL_DT=CAST('${YEAR}-${MONTH}-${DAY}' as date) "
  echo "  and CAST(REC_START_DT AS DATE)=DATE'${BUSINESSDATE}'"

  if [ ${Type} = "O" ]
    then
    echo " AND remk1 is null "
  fi

   #if [ ${DAY} = "01" ]
   #then
   # echo "  and  rfll_tm >= '07:00:01.000000' "
   # echo "  and  rfll_tm <= '23:59:59.000000' "
   #fi

  echo "  and tran_type = '${Type}';"`

	# . ${unloadhp} "${DB}" "${Scripts}" "${D_STGEFILE}" "" "DetlPrpRfll7_${Type}_Eleven" > /dev/null
	. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${Scripts}" -ef "${D_STGEFILE}" -lf "${LOG_FILE_EXPORT}"

  RETURN_CODE=$?
  TOTAL_ROWS=$( expr ${TOTAL_ROWS} + ${ACTIVITY_COUNT} )
	if [ ${RETURN_CODE} -ne 0 ]
	then
  iecho "ERR: Load DetlPrpRfll7_${Type}_Eleven file ... failed" | tee -a ${LOGFILE}
  iecho "INF: See Log File (${LogTemp})" | tee -a ${LOGFILE}
  Func_ErrorExit 3013
#	else
#	    iecho "INF: Export DetlPrpRfll7_${Type}_Eleven file Success." | tee -a ${LOGFILE}
	fi
	FullFileName="${FullFileName} ${D_STGEFILE}"

#ACTIVITY_COUNT=${TOTAL_ROWS}

done

###############################################################################
#                             Send Mail Process                               #
###############################################################################

#echo "${SCRIPT_PATH}"
#echo "${T_STGEFILE}/result_sendmail.txt"
O_CountTotl=`grep O ${T_STGEFILE}/HedrRfll7_${YEAR}${MONTH}${DAY}.out | cut -d'|' -f'2'`
U_CountTotl=`grep U ${T_STGEFILE}/HedrRfll7_${YEAR}${MONTH}${DAY}.out | cut -d'|' -f'2'`
O_Flag=`grep O ${T_STGEFILE}/HedrRfll7_${YEAR}${MONTH}${DAY}.out | cut -d'|' -f'1' | wc -l`
U_Flag=`grep U ${T_STGEFILE}/HedrRfll7_${YEAR}${MONTH}${DAY}.out | cut -d'|' -f'1' | wc -l`
A_CountTotl=`grep A ${T_STGEFILE}/HedrRfll7_${YEAR}${MONTH}${DAY}.out | cut -d'|' -f'2'`
CAT_O=`cat ${T_STGEFILE}/DetlPrpRfll7_O_${YEAR}${MONTH}${DAY}.out`
CAT_U=`cat ${T_STGEFILE}/DetlPrpRfll7_U_${YEAR}${MONTH}${DAY}.out`

rm -f ${T_STGEFILE}/result_sendmail.txt

if [ ${O_Flag} -eq 1 ] && [ ${U_Flag} -eq 1 ]
then
#echo "when  O_Flag  &  U_Flag ...! "

echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo "Total Transaction Reconcile:  ${A_CountTotl}" >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo "Total Diff Transaction :  ${O_CountTotl}" >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo "Diff Type : Over (Dtac > 7-11) " >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo $'Diff Details : \n'  >> ${T_STGEFILE}/result_sendmail.txt
echo "${CAT_O}"  >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo $'------------------------------------------------------------------------\n' >> ${T_STGEFILE}/result_sendmail.txt


echo "Total Transaction Reconcile:  ${A_CountTotl}" >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo "Total Diff Transaction :  ${U_CountTotl}" >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo "Diff Type : Under (Dtac < 7-11) " >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo $'Diff Details : \n'  >> ${T_STGEFILE}/result_sendmail.txt
echo "${CAT_U}"  >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo $'------------------------------------------------------------------------\n' >> ${T_STGEFILE}/result_sendmail.txt

elif [ ${O_Flag} -eq 1 ]
then
#echo "when O_Flag  Only...! "

echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo "Total Transaction Reconcile:  ${A_CountTotl} "  >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo "Total Diff Transaction :  ${O_CountTotl}" >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo "Diff Type : Over (Dtac > 7-11) " >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo $'Diff Details : \n' >> ${T_STGEFILE}/result_sendmail.txt
echo "${CAT_O}"  >> ${T_STGEFILE}/result_sendmail.txt
#echo "${CAT_O}"  >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo $'------------------------------------------------------------------------\n' >> ${T_STGEFILE}/result_sendmail.txt




elif [ ${U_Flag} -eq 1 ]
then
#echo "when U_Flag Only...! "

echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt

echo "Total Transaction Reconcile:  ${A_CountTotl}" >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo "Total Diff Transaction :  ${U_CountTotl}" >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo "Diff Type : Under (Dtac < 7-11) " >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo $'Diff Details: \n'  >> ${T_STGEFILE}/result_sendmail.txt
echo "${CAT_U}"  >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo $'------------------------------------------------------------------------\n' >> ${T_STGEFILE}/result_sendmail.txt

else
#echo "when not in O_Flag & U_Flag...!"

echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo "Total Transaction Reconcile:  ${A_CountTotl}" >> ${T_STGEFILE}/result_sendmail.txt
echo "Diff Transaction : 0 "  >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt
echo $'------------------------------------------------------------------------\n' >> ${T_STGEFILE}/result_sendmail.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail.txt

fi

CAT_Result=`cat ${T_STGEFILE}/result_sendmail.txt`
MailBody=${T_STGEFILE}/result_sendmail.txt

#echo "${MailBody}"
#EmailList= ospiyanat@dtac.co.th << EOF
#mailx -s "Seven-11RefillOver$Under" "${EmailList}" < "${MailBody}"

#mailx -s "7-11 Reconcile for ${DAY}/${MONTH}/${YEAR} "  -c "ospiyanat@dtac.co.th" "ossurat@dtac.co.th" "oswanchk@dtac.co.th" < "${MailBody}"

ACTIVITY_COUNT=${A_CountTotl}

#MAILTO_PRP="osnaruebet@dtac.co.th,osphasuc@dtac.co.th"
#MAILTO_PRP="ER-DRY@dtac.co.th,Jantawadee@dtac.co.th,Kandap@dtac.co.th"
MAILTO_PRP="ER-MD@dtac.co.th,Jantawadee@dtac.co.th"
#MAILTO_PRP="manthana.thongkam@dtac.co.th, sompol.sangatid@dtac.co.th"

mailx -s "7-11 Reconcile for ${DAY}/${MONTH}/${YEAR} " "${MAILTO_PRP}" < "${MailBody}"
if [ $? -ne 0 ]
then
	iecho "ERR: Send Mail 7-11 Reconcile, failed" | tee -a ${LOGFILE}
	return 1
fi

#rm -f ${T_STGEFILE}/result_sendmail.txt
iecho "INF: Send Mail 7-11 Reconcile Success." | tee -a ${LOGFILE}

