#!/bin/ksh
##################################################################################################
#
# DESCRIPTION     : Generate Output File For Process OB_RFLL_TOPUP
# AUTHOR            : Piyanat K.
# CREATED DATE  : 2010-10-20
# USAGE              : Export_OB_RFLL_TOPUP.sh [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#-------------------------------------------------------------------------------------------------
# Modify	: RFC 1092 (add requirement)
# Date		: 2010-11-29
# Modify By	: Naruebet Hanrak
# Add Check CELL_SITE_ID Field
# If CELL_SITE_ID is null more than 2% of all table then abort
##############################################################################
# Modify	: RFC#Q32095 (Harmony)
# Date		: 2013-03-18
# Modify By	: Arunee D.
# Add PROD_CLASS_TYPE_CD IN (65, 70) for Cash Card & e-Cash Card
##############################################################################
#NullPercen==`cat ${FileTempA} |awk '{print $2}'`
#
############ Check CELL_SITE_ID is null more than 2% then abort #############
#if [ ${NullPercen} -ge 2 ]
#then
#       iecho "ERR: A CELL_SITE_ID Field is null more than 2% (Table: ${TGTVDB}.OB_RFLL_TOPUP)." | tee -a ${LOGFILE}
#       iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
#fi
##############################################################################
# Modification
##############################################################################
# FROM    :
###############
# # SCRIPT=`echo "
# #          SELECT COUNT(*) AS ''
# #	  FROM  ${TGTVDB}.OB_RFLL_TOPUP
# #          WHERE  CAST(REC_START_DT AS DATE) = TO_DATE(CAST('${BUSINESSDATE}'AS VARCHaR(30) ), 'YYYY-MM-DD')-1;  "`
#
# TO      :
###############3
#SCRIPT=`echo "
#SELECT
#	ALL_CELL_SITE_ID AS '',
#	COALESCE((CNT_NLL_CELL_SITE_ID*100)/ALL_CELL_SITE_ID,0) AS ''
#FROM (
#SELECT
#	COUNT(*) AS ALL_CELL_SITE_ID,
#	SUM(CASE WHEN CELL_SITE_ID IS NULL THEN 1 ELSE 0 END) AS CNT_NLL_CELL_SITE_ID
#FROM ${TGTVDB}.OB_RFLL_TOPUP
#WHERE CAST(PRP_RFLL_DT AS DATE) = DATE '${BUSINESSDATE}' ;"`
#) A;"`
##################################################################################################
#Modify :Laddawan T.
#Date   :2010-12-07
#Change format file name and Modify Log Check
##################################################################################################
############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ##########
##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

Usage()
{
	echo "usage: ${PROGNAME} [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date]"
}

#********************************************************************************
# Function Name        : GetPrevBusinessDate
# Function Description : Get Previous business date from input business date.
# Parameter            : Business Date : 20101101 (YYYYMMDD)
#                      : Previous flag : 2 (previous 2 days)
# Return               : Previous Business Date 20101030
# Example1             : GetPrevBusinessDate 20101110 2 -> 20101108
# Example2             : GetPrevBusinessDate 20101101 2 -> 20101030
# Example3             : GetPrevBusinessDate 20100301 1 -> 20100228
#********************************************************************************
GetPrevBusinessDate()
{
	typeset -Z2 DAY
	typeset -Z2 MONTH
	typeset -Z2 IN_MNTH
	### Flag for get previouse day: Exam 2 is get previous 2 day
	PREVDAYFLG=${2}
	IN_BD=${1}
	IN_DAY=$(echo "${IN_BD}" | cut -c7-8)
	IN_MNTH=$(echo "${IN_BD}" | cut -c5-6)
	IN_YEAR=$(echo "${IN_BD}" | cut -c1-4)

  # G-Able Comment
  # 2021-01-20
  # Change new logic calculate
	# if [ ${IN_DAY} -le ${PREVDAYFLG} ]
	# then
	# 	IN_MNTH=$(echo "${IN_MNTH} - 1" | bc)
	# 	if [ ${IN_MNTH} -eq 0 ]
	# 	then
	# 		IN_MNTH=12
	# 		IN_YEAR=$(echo "${IN_YEAR} - 1" | bc)
	# 	fi
	# 	LASTDAY=$(cal ${IN_MNTH} ${IN_YEAR} | grep . | fmt -1 | tail -1)
	# 	IN_DAY=$(echo "${LASTDAY} + ${IN_DAY}" | bc)
	# fi

	# PREVDAY=$(echo "(${IN_DAY} - ${PREVDAYFLG}) " | bc)
	# typeset -Z2 FDAY
	# FDAY=$(cal ${IN_MNTH} ${IN_YEAR} | tail +3 | fmt -1 | awk '{print $1}' | tail +${PREVDAY} | head -1)
	# PREVBUSINESSDATE=${IN_YEAR}${IN_MNTH}${FDAY}

  PREVBUSINESSDATE=$(date --date="${IN_BD} - ${PREVDAYFLG} day" +"%Y%m%d")

	echo "${PREVBUSINESSDATE}"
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


##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

DB=`echo ${DB} | tr '[:upper:]' '[:lower:]'`
CurrDate=`date +%Y%m%d`

Day="$(echo "${BUSINESSDATE}" | cut -c9-10)"
Month="$(echo "${BUSINESSDATE}" | cut -c6-7)"
Year="$(echo "${BUSINESSDATE}" | cut -c1-4)"

PathName=$(dirname "${EXPORT_FILE}")
FileName=$(basename "${EXPORT_FILE}")

#let full_date=${Year}${Month}${Day}-1
full_date=$(GetPrevBusinessDate ${Year}${Month}${Day} 1)

# PathName="${TDENV}/EDW/OUTPUT/OUTBOUND/TOPUP/${full_date}"
PathName2="/gfs_landing1/OUTPUT/OUTBOUND/TOPUP/${full_date}"


LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"

if ! [ -d ${PathName} ]
  then
     mkdir ${PathName}
fi

##mk target
TgtPath="${TDENV}/canopus4/MP/APP/DWDATA_NEW/${full_date}"

#mkdir ${TgtPath} |tee -a /dev/null 2>&1
#echo "PREV_BUSINESSDATE: $(GetPrevBusinessDate ${Year}${Month}${Day} 1)"

if ! [ -d ${TgtPath} ]
  then
    mkdir ${TgtPath} |tee -a /dev/null 2>&1
fi

## Check Num Record of Source
FileTempA="${OutboundLogPath}/_${PROCESS_NAME}.temp"
LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}.temp"

rm -f ${LogTemp} ${FileTempA}

###### echo variables
echo "
	>>>>> DB : ${DB}
	>>>>> CurrDate : ${CurrDate}
	>>>>> PathName : ${PathName}
	>>>>> FileName : ${FileName}
	>>>>> full_date : ${full_date}
	>>>>> PathName2 : ${PathName2}
	>>>>> LOGFILE : ${LOGFILE}
	>>>>> LOGFILEOutbound : ${LOGFILEOutbound}
	>>>>> TgtPath : ${TgtPath}
	>>>>> FileTempA : ${FileTempA}
	>>>>> LogTemp : ${LogTemp}
"


SCRIPT=`echo "
       SELECT NVL(SUM(CNT),0) --  AS ''
       FROM(
           -- No data on TD as of 2020-01-15
           -- PRP obsoleted
           -- SELECT COUNT(*) AS CNT
           -- FROM   ${TXVDB}.PRP_RFLL A
           -- INNER JOIN   ${TXVDB}.PROD C
           -- ON A.PROD_ID=C.PROD_ID
           --     --WHERE  A.PRP_RFLL_DT =  DATE '${BUSINESSDATE}'
           -- WHERE  A.PRP_RFLL_DT = to_date(to_char(DATE '${BUSINESSDATE}'),'YYYY-MM-DD')-1 -- CAST(to_char('${BUSINESSDATE}','YYYY-MM-DD')AS DATE)-1
            --AND C.PROD_CLASS_TYPE_CD=14
           -- AND C.PROD_CLASS_TYPE_CD IN (14, 30, 47, 46, 65, 70)
           -- AND	CHARACTER_LENGTH(TRIM(A.PRP_RFLL_INSTC_ID))<>15
       -- UNION ALL

         --   SELECT    COUNT(*) AS CNT        
         --   FROM ${TXVDB}.ACCT_TXN AS ACT
         --   JOIN ${TXVDB}.PROD AS PD
         --   ON   ACT.USG_SRVC_PROD_ID = PD.PROD_ID
         --   JOIN ${TXVDB}.ACCT_RECHRG AS RECHRG
         --   ON   ACT.ACCT_TXN_ID = RECHRG.ACCT_RECHRG_ID

         --   WHERE ACT.ACCT_TXN_DTTM = DATE '${BUSINESSDATE}' - 1 
         --   AND PD.PROD_TYPE_CD = 0 /*Service*/
         --   AND PD.PROD_CLASS_TYPE_CD = 103 /*Usage Service Type*/
         --   AND PD.PROD_SRC_CD  IN ('1705',  '1706' ) /*Voucher CashCard/ E-CashCard*/
         --   AND ACT.ACCT_TXN_TYPE_CD = 1 /*Account Recharge*/
         --   AND ACT.PRE_PST_NOW_PMT_CD = 1 /*Prepaid*/
         --   AND RECHRG.RECHRG_VCHR_TYPE_CD IN
         --   (
         --   1	/*Voucher Card*/
         --   ,4	/*VAS Voice Voucher*/
         --   ,7	/*PaySBuy Cash Card*/
         --   ,12	/*E-Cash Card*/
         --   )
         --   AND CHARACTER_LENGTH(TRIM(RECHRG.PRP_VCHR_NUM_VAL))<>15

        SELECT
          NVL(SUM(NO_OF_TXN),0) AS CNT
        FROM
          ${DB_COMMON}.REFILL_T_RECHARGE_DAILY AS RTRD
        LEFT JOIN ${DB_AGG}.RECHRG_VCHR_TYPE RVT ON
          RTRD.RECHRG_VCHR_TYPE_DESC = RVT.RECHRG_VCHR_TYPE_DESC
        WHERE
          CAST(RTRD.RECHRG_DTTM AS DATE) = '${BUSINESSDATE}'::DATE
          AND RTRD.USG_SRVC_TYPE IN (1705, 1706 )/*Voucher CashCard/ E-CashCard*/
          AND RTRD.SBSCRPN_TYPE = 'Prepaid'
          AND LENGTH(RTRD.RECHRG_VCHR_NUM) <> 15
          AND RVT.RECHRG_VCHR_TYPE_CD IN (1, /*Voucher Card*/									
                          4, /*VAS Voice Voucher*/									
                          7, /*PaySBuy Cash Card*/									
                          12 /*E-Cash Card*/
                          )        
        ) XX
       
       ;"`

 . ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTempA}" -lf "${LogTemp}"

  if [ ${RETURN_CODE} -ne 0 ]
    then
       iecho "ERR: Check Count Source Rows Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
       return 9
  fi

NSrcRows=`cat ${FileTempA} |awk '{print $1}'`

 ## Check Chrg Amnt Record of Source
FileTempA="${OutboundLogPath}/_${PROCESS_NAME}.temp"
LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}.temp"

rm -f ${LogTemp} ${FileTempA}

SCRIPT=`echo "
       SELECT NVL(SUM(AMNT),0) -- CAST(SUM(AMNT) AS INTEGER) AS ''
       FROM (
           -- No data on TD as of 2020-01-15
           -- PRP obsoleted         
--           SELECT SUM(TTL_AVAIL_AMT) AS AMNT
--           FROM   ${TXVDB}.PRP_RFLL A
--           INNER JOIN   ${TXVDB}.PROD C
--              ON A.PROD_ID=C.PROD_ID
--           WHERE  A.PRP_RFLL_DT = to_date(to_char(DATE '${BUSINESSDATE}'),'YYYY-MM-DD')-1  -- CAST(to_char('${BUSINESSDATE}','YYYY-MM-DD') AS DATE)-1
--              AND C.PROD_CLASS_TYPE_CD IN (14, 30, 47, 46, 65, 70)
--              AND CHARACTER_LENGTH(TRIM(A.PRP_RFLL_INSTC_ID))<>15

--       UNION ALL

           -- SELECT SUM(RECHRG.RECHRG_MNTRY_LOAD_AMT) AS AMNT        
--           SELECT SUM(RECHRG.RECHRG_IN_MAIN_AMT) AS AMNT           
--           FROM ${TXVDB}.ACCT_TXN AS ACT
--           JOIN ${TXVDB}.PROD AS PD
--              ON ACT.USG_SRVC_PROD_ID = PD.PROD_ID
--           JOIN ${TXVDB}.ACCT_RECHRG AS RECHRG
--              ON ACT.ACCT_TXN_ID = RECHRG.ACCT_RECHRG_ID
--
--           WHERE ACT.ACCT_TXN_DTTM = DATE '${BUSINESSDATE}' - 1 
--              AND PD.PROD_TYPE_CD = 0 /*Service*/
--              AND PD.PROD_CLASS_TYPE_CD = 103 /*Usage Service Type*/
--              AND PD.PROD_SRC_CD  IN ('1705',  '1706' ) /*Voucher CashCard/ E-CashCard*/
--              AND ACT.ACCT_TXN_TYPE_CD = 1 /*Account Recharge*/
--              AND ACT.PRE_PST_NOW_PMT_CD = 1 /*Prepaid*/
--              AND RECHRG.RECHRG_VCHR_TYPE_CD IN
--              (
--                1	/*Voucher Card*/
--               ,4	/*VAS Voice Voucher*/
--               ,7	/*PaySBuy Cash Card*/
--               ,12	/*E-Cash Card*/
--              )
--              AND CHARACTER_LENGTH(TRIM(RECHRG.PRP_VCHR_NUM_VAL))<>15

          SELECT
            NVL(SUM(LOAN_AMT),0) AS AMNT
          FROM
            ${DB_COMMON}.REFILL_T_RECHARGE_DAILY AS RTRD
          LEFT JOIN ${DB_AGG}.RECHRG_VCHR_TYPE RVT ON
            RTRD.RECHRG_VCHR_TYPE_DESC = RVT.RECHRG_VCHR_TYPE_DESC
          WHERE
            CAST(RTRD.RECHRG_DTTM AS DATE) = '${BUSINESSDATE}'::DATE
            AND RTRD.USG_SRVC_TYPE IN (1705, 1706 )/*Voucher CashCard/ E-CashCard*/
            AND RTRD.SBSCRPN_TYPE = 'Prepaid'
            AND LENGTH(RTRD.RECHRG_VCHR_NUM) <> 15
            AND RVT.RECHRG_VCHR_TYPE_CD IN (1, /*Voucher Card*/									
                            4, /*VAS Voice Voucher*/									
                            7, /*PaySBuy Cash Card*/									
                            12 /*E-Cash Card*/
                            )
        )XX
     ;  "`
 . ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTempA}" -lf "${LogTemp}"

  if [ ${RETURN_CODE} -ne 0 ]
    then
       iecho "ERR: Check Chrg Amnt Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
       return 9
  fi

NSrcAmnt=`cat ${FileTempA} |awk '{print $1}'`

## Check Num Record of Target
FileTempA="${OutboundLogPath}/_${PROCESS_NAME}.temp"
LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}.temp"

rm -f ${LogTemp} ${FileTempA}

#SCRIPT=`echo "
#          SELECT COUNT(*) AS ''
#	  FROM  ${TGTVDB}.OB_RFLL_TOPUP
#          WHERE  CAST(REC_START_DT AS DATE) = TO_DATE(CAST('${BUSINESSDATE}'AS VARCHaR(30) ), 'YYYY-MM-DD')-1;  "`

SCRIPT=`echo "
SELECT
	ALL_CELL_SITE_ID ,--AS '',
	COALESCE((CNT_NLL_CELL_SITE_ID*100)/ALL_CELL_SITE_ID,0) -- AS ''
FROM (
SELECT
	COUNT(*) AS ALL_CELL_SITE_ID,
	SUM(CASE WHEN CELL_SITE_ID IS NULL THEN 1 ELSE 0 END) AS CNT_NLL_CELL_SITE_ID
FROM ${TGTVDB}.OB_RFLL_TOPUP
WHERE CAST(PRP_RFLL_DT AS DATE) = to_date(to_char(DATE '${BUSINESSDATE}'),'YYYY-MM-DD')-1 -- CAST(to_char('${BUSINESSDATE}','YYYY-MM-DD') AS DATE)-1
) A;"`

 . ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTempA}" -lf "${LogTemp}"

  if [ ${RETURN_CODE} -ne 0 ]
    then
       iecho "ERR: Check Count Target Rows Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
       return 9
  fi

NTgtRows=`cat ${FileTempA} |awk '{print $1}'`
NullPercen=`cat ${FileTempA} | awk '{print $2}'`

UnlTopUpFile="${PathName}/UnlRefll_DW_TOPUP_${full_date}.txt"
LogTemp="${OutboundLogPath}/Outbound_LOG_${PROCESS_NAME}.temp"

rm -f ${LogTemp} ${FileTempA} ${UnlTopUpFile}

########### Check CELL_SITE_ID is null more than 2% then abort #############
if [ ${NullPercen} -ge 2 ]
then
       iecho "ERR: A CELL_SITE_ID Field is null more than 2% (Table: ${TGTVDB}.OB_RFLL_TOPUP)." | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
#else
#       iecho "INF: A CELL_SITE_ID Value OK." | tee -a ${LOGFILE}
fi

 SCRIPT=`echo "
      SELECT  COALESCE(TO_CHAR(EVNT_DTTM,'DD/MM/YYYY'),''),
                   COALESCE(CAST(VCHR_NUMB AS VARCHAR(255)),''),
                   COALESCE(CAST(AMPHUR_CD AS VARCHAR(255)),''),
                   COALESCE(CAST(PROVNC_CD AS VARCHAR(255)),''),
                   COALESCE(TO_CHAR(CHRG_AMNT::DECIMAL(16,1)),''),
                   COALESCE(CAST(CHANNEL  AS VARCHAR(255)),''),
                   COALESCE(CAST(CELL_SITE_ID AS VARCHAR(255)),'')
	FROM    ${TGTVDB}.OB_RFLL_TOPUP
        WHERE  CAST(PRP_RFLL_DT AS DATE) = TO_DATE(CAST('${BUSINESSDATE}'AS VARCHaR(30) ), 'YYYY-MM-DD')-1;  "`

 . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${UnlTopUpFile}" -lf "${LogTemp}"

  if [ ${RETURN_CODE} -ne 0 ]
    then
       iecho "ERR: Export File Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
       return 9
  fi

echo "UnlTopUpFile = ${UnlTopUpFile}"
#SPLITROWS="100000" #-- for test
SPLITROWS="100000"
SplitlFile=${PathName}/DW_TOPUP_${full_date}_
LogTemp="${OutboundLogPath}/Outbound_LOG_${PROCESS_NAME}.temp"

rm -f ${LogTemp}
FullFileName=""
if [ $(wc -l ${UnlTopUpFile} | awk  '{print $1}') -eq 0 ]
then
	touch "${PathName}/DW_TOPUP_${full_date}.txt"
	touch "${PathName}/DW_TOPUP_${full_date}.log"
	FullFileName="${PathName}/DW_TOPUP_${full_date}.txt ${PathName}/DW_TOPUP_${full_date}.log"
else
   split -l ${SPLITROWS} -a 3 ${UnlTopUpFile} ${SplitlFile}.
   if [ $? -ne 0 ]
    then
        iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
        return 9
    fi

  #echo "ls -1  ${SplitlFile}.* | sort"
   Counter=1
   for filename in $(ls -1  ${SplitlFile}.* | sort )
   do
      printNum=$(printf "%03d" ${Counter})
      let Counter=${Counter}+1
      mv ${filename}  ${SplitlFile}${printNum}.txt      
      FullFileName="${FullFileName} ${SplitlFile}${printNum}.txt"
   done

### Wrilte To Log ::  DW_TOPUP_${Year}${Month}${Day}.log
TopUpLogCheck="${PathName}/DW_TOPUP_${full_date}.log"
DWFileName="DW_TOPUP_${full_date}_*.txt"

rm -f  ${TopUpLogCheck}  ${LogTemp}

  date +[%Y-%m-%d][%H:%M:%S]  > ${TopUpLogCheck}
  echo "====================================================================================" >> ${TopUpLogCheck}
  echo "TIMESTAMP                  TABLE                        RECORD         STATUS  " >>  ${TopUpLogCheck}
  echo "====================================================================================" >> ${TopUpLogCheck}

  cd ${PathName}
  for filename in $(ls -1  ${DWFileName} | sort )
  do   
   printTime=`date +[%Y-%m-%d][%H:%M:%S]`
   printRows=`wc -l ${filename} | awk  '{print $1}'`
   printf "%16s %28s %10s\n" "${printTime}"  "${filename}"  "${printRows}" >> ${TopUpLogCheck}
  done

  echo "====================================================================================" >> ${TopUpLogCheck}
  FooterTime=`date +[%Y-%m-%d][%H:%M:%S]`
  FooterRows=`cat ${PathName}/${DWFileName} | wc -l | awk  '{print $1}'`
  printf "%16s %8s %8s\n" "${FooterTime}"  "Total"  "${FooterRows}"  >> ${TopUpLogCheck}
  echo "====================================================================================" >> ${TopUpLogCheck}

  FullFileName="${FullFileName} ${TopUpLogCheck}"
 fi

### Wrilte To Log ::  ChkTOPUP_${Year}${Month}${Day}.log
LogCheck="${PathName}/ChkTOPUP_${full_date}.log"
DWFileName="DW_TOPUP_${full_date}_*.txt"

rm -f  ${LogCheck}

HeaderTime=`date +[%Y-%m-%d][%H:%M:%S]`
NBfSplitRows=`wc -l ${UnlTopUpFile} | awk  '{print $1}'`
NAfSplitRows=`cat ${PathName}/${DWFileName} | wc -l | awk  '{print $1}'`
NTgtAmnt=`nawk -F'|' 'BEGIN {f=0} {f=f+$5} END {printf("%18.0f",f)}' ${UnlTopUpFile} | awk '{print $1}'`
Nfile=`ls -1 ${DWFileName} | wc -l | awk  '{print $1}'`

  echo "=================================================================================" > ${LogCheck}
  echo "               GENERATED LOG BY PROCESS NAME ::  P_OB_RFLL_TOPUP_D            " >> ${LogCheck}
  echo "=================================================================================" >> ${LogCheck}
  echo "                          DATA CONSISTENCY LOG CHECK                                                   " >> ${LogCheck}
  echo "                        GENERATED ON  ${HeaderTime}                                                       " >> ${LogCheck}
  echo "=================================================================================" >> ${LogCheck}
  echo " VALUES                       SOURCE               TARGET               STATUS                        " >> ${LogCheck}
  echo "=================================================================================" >> ${LogCheck}
   printf "%12s %15s %20s %22s\n" "nrows (BEFORE split)"  "${NSrcRows}"  "${NTgtRows}" "$(if [ ${NSrcRows} -eq ${NTgtRows} ]; then echo COMPLETE; else echo INCOMPLETE; fi)" >> ${LogCheck}
   printf "%12s %16s %20s %22s\n" "nrows (AFTER split)"  "${NBfSplitRows}"  "${NAfSplitRows}" "$(if [ ${NBfSplitRows} -eq ${NAfSplitRows} ]; then echo COMPLETE; else echo INCOMPLETE; fi)" >> ${LogCheck}
   printf "%5s %30s %20s %21s\n" "amount" "${NSrcAmnt}"   "${NTgtAmnt}" "$(if [ ${NSrcAmnt} == ${NTgtAmnt} ]; then echo COMPLETE; else echo INCOMPLETE; fi)" >> ${LogCheck}
   printf "%12s %15s\n" "nfile (AFTER split)" "${Nfile}"  >> ${LogCheck}
  echo "=================================================================================" >> ${LogCheck}
   ChkLog=`grep "INCOMPLETE" ${LogCheck} | wc -l `
   printf "%12s %25s\n" "Total"  "$(if [ ${ChkLog} -eq 0 ]; then echo COMPLETE; else echo INCOMPLETE; fi)" >> ${LogCheck}
  echo "=================================================================================" >> ${LogCheck}

 FullFileName="${FullFileName} ${LogCheck}"

#echo "${FullFileName}"
rm -f  ${UnlTopUpFile}
iecho "INF: Export Outbound  Complete "  | tee -a ${LOGFILE}
return ${RETURN_CODE}
