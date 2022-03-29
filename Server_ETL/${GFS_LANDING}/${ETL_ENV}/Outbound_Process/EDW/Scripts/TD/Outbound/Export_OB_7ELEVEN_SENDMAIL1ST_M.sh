#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_7ELEVEN_SENDMAIL1ST_M
# AUTHOR       : Naruebet H.
# CREATED DATE : 2010-09-08
# USAGE        : Export_OB_7ELEVEN_SENDMAIL1ST_M.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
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

rm -f ${LogTemp} ${FileTempA}

SCRIPT=`echo "SELECT TO_DATE(('${BUSINESSDATE}'::DATE +1)::VARCHAR(30),'YYYY-MM-DD') AS '';"`
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTempA}" -lf "${LogTemp}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
    return 9
fi

if [ -s ${FileTempA} ];
then
  BUSINESSDATE=$(cat ${FileTempA} | nawk '{print $1}')
fi 

PathName=$(dirname "${FullFileName}")
##PathName=$(dirname "${PathName}")"/"$(echo ${BUSINESSDATE} | sed 's/-//g')

###### Check Path Already Exists #######
if ! test -d ${PathName} ; then
	iecho "INF: Making directory: ${PathName}" | tee -a ${LOGFILEOutbound}
	mkdir -p ${PathName}
fi

SCRIPT_PATH=${PathName}
YEAR=$(echo ${BUSINESSDATE} | nawk -F'-' '{print $1}')
MONTH=$(echo ${BUSINESSDATE} | nawk -F'-' '{print $2}')
DAY=$(echo ${BUSINESSDATE} | nawk -F'-' '{print $3}')

FullFileName=${SCRIPT_PATH}/${SCRIPT_NAME}
###############################################################################
#                       Start � Load Header PrpRfll7Eleven                    #
###############################################################################

SCRIPT_NAME=HedrRfll7_1ST_${YEAR}${MONTH}${DAY}
H_STGEFILE=${SCRIPT_PATH}/${SCRIPT_NAME}.out
TOTAL_ROWS=0

if [ "${DAY}" = "01" ]
then  
  Scripts=`echo "select
  CAST(COALESCE(trim(total),'!') AS VARCHAR(255)),
  CAST(COALESCE(trim(ncnt::VARCHAR(30)),'!') AS VARCHAR(255)),
  CAST(COALESCE(trim(''),'!') AS VARCHAR(255))"
  echo " from (select 'A' as total , count(*) as ncnt "
  echo "      from ${TGTVDB}.DAIL_PRP_RFLL_7_ELEVEN "
  echo "      where  rfll_dt=CAST('${YEAR}-${MONTH}-${DAY}' as date) "
  echo "      and   CAST(REC_START_DT AS DATE)=DATE'${BUSINESSDATE}'-1"
  #	   echo "      and  rfll_tm >= '00:00:00.000000' "
  #	   echo "      and  rfll_tm <= '07:00:00.000000' "
  echo "      and tran_type <>'D' "
  echo "      union all "
  echo "      select tran_type as total , count(*) as ncnt "
  echo "      from ${TGTVDB}.DAIL_PRP_RFLL_7_ELEVEN "
  echo "      where  RFLL_DT=CAST('${YEAR}-${MONTH}-${DAY}' as date) "
  echo "      and   CAST(REC_START_DT AS DATE)=DATE'${BUSINESSDATE}'-1"
  echo "      and tran_type <>'D' "
  #	   echo "      and  rfll_tm >= '00:00:00.000000' "
  #	   echo "      and  rfll_tm <= '07:00:00.000000' "
  echo "      and ( tran_type <> 'O' or (  tran_type ='O' and remk1 is null  ))"
  echo "      group by 1) x ;"`
else
  Scripts=`echo "select
  CAST(COALESCE(trim(total),'!') AS VARCHAR(255)),
  CAST(COALESCE(trim(ncnt::VARCHAR(30)),'!') AS VARCHAR(255)),
  CAST(COALESCE(trim(''),'!') AS VARCHAR(255))"
  echo " from (select 'A' as total , count(*) as ncnt "
  echo "      from ${TGTVDB}.DAIL_PRP_RFLL_7_ELEVEN "
  echo "      where  RFLL_DT=CAST('${YEAR}-${MONTH}-${DAY}' as date) "
  echo "      and   CAST(REC_START_DT AS DATE)=DATE'${BUSINESSDATE}'"
  echo "      and tran_type <>'D' "
  echo "      union all "
  echo "      select tran_type as total , count(*) as ncnt "
  echo "      from ${TGTVDB}.DAIL_PRP_RFLL_7_ELEVEN "
  echo "      where  RFLL_DT=CAST('${YEAR}-${MONTH}-${DAY}' as date) "
  echo "      and   CAST(REC_START_DT AS DATE)=DATE'${BUSINESSDATE}'"
  echo "      AND tran_type <>'D' "
  echo "      and ( tran_type <> 'O' or (  tran_type ='O' and remk1 is null  ))"
  echo "      group by 1) x ;"`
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
	SCRIPT_NAME=DetlPrpRfll7_1ST_${Type}_${YEAR}${MONTH}${DAY}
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
         CAST(COALESCE(trim(TO_CHAR(BILL_VAT_AMT,'FM99999999999.9990')),'!') AS VARCHAR(255)),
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
         CAST(COALESCE(trim(''),'!') AS VARCHAR(255))"
         echo "FROM ${TGTVDB}.DAIL_PRP_RFLL_7_ELEVEN  "
         echo "WHERE RFLL_DT=CAST('${YEAR}-${MONTH}-${DAY}' as date) "
         echo "and   CAST(REC_START_DT AS DATE)=DATE'${BUSINESSDATE}'-1"

         if [ ${Type} = "O" ] 
         then 
           echo " AND remk1 is null "
         fi

         #if [ ${DAY} = "01" ]
         #then  
         #	echo " and  rfll_tm >= '00:00:00.000000' "
         #	echo " and  rfll_tm <= '07:00:00.000000' "  
         #fi 

         echo " AND tran_type = '${Type}';"`

	#    . ${unloadhp} "${DB}" "${Scripts}" "${D_STGEFILE}" "" "DetlPrpRfll7_${Type}_Eleven" > /dev/null	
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

rm -f ${T_STGEFILE}/result_sendmail_1ST.txt

O_CountTotl=`grep O ${T_STGEFILE}/HedrRfll7_1ST_${YEAR}${MONTH}${DAY}.out | cut -d'|' -f'2'`
U_CountTotl=`grep U ${T_STGEFILE}/HedrRfll7_1ST_${YEAR}${MONTH}${DAY}.out | cut -d'|' -f'2'`
O_Flag=`grep O ${T_STGEFILE}/HedrRfll7_1ST_${YEAR}${MONTH}${DAY}.out | cut -d'|' -f'1' | wc -l`
U_Flag=`grep U ${T_STGEFILE}/HedrRfll7_1ST_${YEAR}${MONTH}${DAY}.out | cut -d'|' -f'1' | wc -l`
A_CountTotl=`grep A ${T_STGEFILE}/HedrRfll7_1ST_${YEAR}${MONTH}${DAY}.out | cut -d'|' -f'2'`
CAT_O=`cat ${T_STGEFILE}/DetlPrpRfll7_1ST_O_${YEAR}${MONTH}${DAY}.out`
CAT_U=`cat ${T_STGEFILE}/DetlPrpRfll7_1ST_U_${YEAR}${MONTH}${DAY}.out`

if [ ${O_Flag} -eq 1 ] && [ ${U_Flag} -eq 1 ]
then
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Total Transaction Reconcile:  ${A_CountTotl}" >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Total Diff Transaction :  ${O_CountTotl}" >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Diff Type : Over (Dtac > 7-11) " >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Diff Details : \n${CAT_O} "  >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "------------------------------------------------------------------------\n" >> ${T_STGEFILE}/result_sendmail_1ST.txt


echo "Total Transaction Reconcile:  ${A_CountTotl}" >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Total Diff Transaction :  ${U_CountTotl}" >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Diff Type : Under (Dtac <  7-11) " >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Diff Details : \n${CAT_U} "  >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "------------------------------------------------------------------------\n" >> ${T_STGEFILE}/result_sendmail_1ST.txt

elif [ ${O_Flag} -eq 1 ]
then 
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Total Transaction Reconcile:  ${A_CountTotl} "  >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Total Diff Transaction :  ${O_CountTotl}" >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Diff Type : Over (Dtac > 7-11) " >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Diff Details : \n${CAT_O} "  >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "------------------------------------------------------------------------\n" >> ${T_STGEFILE}/result_sendmail_1ST.txt

elif [ ${U_Flag} -eq 1 ]
then 
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Total Transaction Reconcile:  ${A_CountTotl}" >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Total Diff Transaction :  ${U_CountTotl}" >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Diff Type : Under (Dtac < 7-11) " >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Diff Details : \n${CAT_U} "  >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "------------------------------------------------------------------------\n" >> ${T_STGEFILE}/result_sendmail_1ST.txt

else 

echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Subject: 7-11 Reconcile for ${DAY}/${MONTH}/${YEAR} (�ͺ  7 ���)  " > ${T_STGEFILE}/result_sendmail_1ST.txt
echo "------------------------------------------------------------------------\n" >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Total Transaction Reconcile:  ${A_CountTotl}" >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "Diff Transaction : 0 "  >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo "------------------------------------------------------------------------\n" >> ${T_STGEFILE}/result_sendmail_1ST.txt
echo $'\n' >> ${T_STGEFILE}/result_sendmail_1ST.txt

fi

ACTIVITY_COUNT=${A_CountTotl}
CAT_Result=`cat ${T_STGEFILE}/result_sendmail_1ST.txt`
MailBody=${T_STGEFILE}/result_sendmail_1ST.txt

#echo "${MailBody}"
#EmailList= ospiyanat@dtac.co.th << EOF
#mailx -s "Seven-11RefillOver$Under" "${EmailList}" < "${MailBody}"

#mailx -s "7-11 Reconcile for ${DAY}/${MONTH}/${YEAR} "  -c "ospiyanat@dtac.co.th" "ossurat@dtac.co.th" "oswanchk@dtac.co.th" < "${MailBody}"

#MAILTO_PRP="osnaruebet@dtac.co.th,osladdat@dtac.co.th"
MAILTO_PRP="ER-DRY@dtac.co.th,Jantawadee@dtac.co.th,Kandap@dtac.co.th"

mailx -s "7-11 Reconcile for  ${DAY}/${MONTH}/${YEAR} (�ͺ  7 ���) " "${MAILTO_PRP}" < "${MailBody}"
if [ $? -ne 0 ]
then
	iecho "ERR: Send Mail 7-11 Reconcile, failed" | tee -a ${LOGFILE} 
	return 1
fi

#rm -f ${T_STGEFILE}/result_sendmail_1ST.txt
iecho "INF: Send Mail 7-11 Reconcile Success." | tee -a ${LOGFILE} 

