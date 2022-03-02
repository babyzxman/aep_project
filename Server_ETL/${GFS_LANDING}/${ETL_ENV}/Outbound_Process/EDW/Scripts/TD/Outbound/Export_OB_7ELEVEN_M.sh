#!/bin/ksh
##################################################################################################
#
# DESCRIPTION  :
# AUTHOR       : Sumet S.
# CREATED DATE :
# USAGE        : Export_Outbound_7eleven.sh [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date] [Split Rows]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#
# UPDATED BY       : Naruebet H.
# UPDATED DATE     : 01/09/2010
# Modify           : Modify for support Export Outbound Scripts
#
##################################################################################################

############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ##########

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

TOTAL_ROWS=0

Usage()
{
        echo "usage: ${PROGNAME} [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date] [Split Rows]"
}

if [ $# -eq 6 ];
then
        PROCESS_NAME=$1
        DB=$2
        TABLE_NAME=$3
        EXPORT_FILE=$4
        LOG_FILE_EXPORT=$5
        BUSINESSDATE=$6
#        SplitRows=$7
else
        Usage
        return 9
fi

LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/_${PROCESS_NAME}.temp"

LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"

rm -f ${LogTemp} ${FileTempA}

SCRIPT=`echo "SELECT TO_DATE(('${BUSINESSDATE}'::DATE +1)::VARCHAR(30),'YYYY-MM-DD') AS '';"`
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTempA}" -lf "${LogTemp}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
    return 9
fi

BUSINESSDATE=$(cat ${FileTempA} | nawk '{print $1}')

PathName=$(dirname "${EXPORT_FILE}")
##### PathName=$(dirname "${PathName}")"/"$(echo ${BUSINESSDATE} | sed 's/-//g')
FileName=$(basename "${EXPORT_FILE}")

###### Check Path Already Exists #######
if ! test -d ${PathName} ; then
	iecho "INF: Making directory: ${PathName}" | tee -a ${LOGFILEOutbound}
	mkdir -p ${PathName}
fi

#iecho "INF: Business Date Scripts : (${BUSINESSDATE})" | tee -a ${LOGFILE}

Day="$(echo "${BUSINESSDATE}" | cut -c9-10)"
Month="$(echo "${BUSINESSDATE}" | cut -c6-7)"
Year="$(echo "${BUSINESSDATE}" | cut -c1-4)"

rm -f ${LogTemp} ${FileTempA}

SCRIPT=`echo "
SELECT  'REF_NUM='|| '''' ||COALESCE(TRIM(REF_NUM),'')||''''||'|'||'00'||'|'||COALESCE(TRIM(FROM_SYSTEM),'')||'|'||COALESCE(TRIM(TO_SYSTEM),'')||'|'||TRIM(CASE WHEN SRVC_ID IS NULL THEN '' ELSE SRVC_ID::VARCHAR(30) END)||'|'||TRIM(REF_NUM)||'|'||TRIM(PROV_REF_NUM)    AS ''
FROM    ${TGTVDB}.DAIL_PRP_RFLL_7_ELEVEN
WHERE   AS_OF_DT=CAST('${BUSINESSDATE}' AS DATE)
    AND CAST(REC_START_DT AS DATE)=DATE'${BUSINESSDATE}'-1
    AND (TRAN_TYPE <> 'O' OR (TRAN_TYPE ='O' AND REMK1 IS NULL))
    AND TRAN_TYPE <> 'D'
    AND REF_NUM IS NOT NULL
    --AND RFLL_TM >= '00:00:00.000000'
    --AND RFLL_TM <= '07:00:00.000000'
    --AND RFLL_TM >= '07:00:01.000000'
    --AND RFLL_TM <= '23:59:59.000000'
GROUP BY 1;
"`

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTempA}" -lf "${LogTemp}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
    return 9
fi

ResultHeader="$(grep -v ^$ ${FileTempA})"

if [ ! "${ResultHeader}" ]
then
    iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
    iecho "ERR: Can't found Data on Table : DAIL_PRP_RFLL_7_ELEVEN ." | tee -a ${LOGFILE}
    iecho "ERR: Period: ${BUSINESSDATE} 00:00:00 - 07:00:00 . " | tee -a ${LOGFILE}
    return 9
fi

rm -f ${LogTemp} ${FileTempA}

Counter=1
for Line in $(echo ${ResultHeader})
do
         Condition=$(echo ${Line} | awk -F"|" '{print $1}')
         UnlFile=${PathName}/unl_prp_rfll_7eleven_${Year}${Month}${Day}_G${Counter}.txt
         SplitFile=${PathName}/split_prp_rfll_7eleven_G${Counter}_

         SCRIPT=`echo "
SELECT  COUNT(DISTINCT TRAN_TYPE) AS ''
FROM    ${TGTVDB}.DAIL_PRP_RFLL_7_ELEVEN
WHERE   AS_OF_DT=CAST('${BUSINESSDATE}' AS DATE)
    AND CAST(REC_START_DT AS DATE)=DATE'${BUSINESSDATE}'-1
    AND TRAN_TYPE <> 'M'
    AND TRAN_TYPE <> 'D'
    AND (TRAN_TYPE <> 'O' OR (TRAN_TYPE ='O' AND REMK1 IS NULL))
    AND ${Condition};
"`

        . ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTempA}" -lf "${LogTemp}"

        if [ $? -ne 0 ]
        then
            iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
            return 9
        fi

        result=`cat ${FileTempA}`
        ChkTranType=`echo ${result}|awk '{print $1}'`

        rm -f ${FileTempA} ${LogTemp}

        if [ ${ChkTranType} -eq 0 ]
        then
                > ${SplitFile}
        else

                SCRIPT=`echo "
SELECT  '01',
        COALESCE(CAST(TRAN_TYPE AS VARCHAR(255)),''),
        COALESCE(CAST(TRAN_ID AS VARCHAR(255)),''),
        TO_CHAR(BUSINESSDATE, 'YYYYMMDD')||'',
        TO_CHAR(RFLL_DT, 'YYYYMMDD')||'',
        SUBSTR(CAST(RFLL_TM AS CHAR(8)),1,2)||SUBSTR(CAST(RFLL_TM AS CHAR(8)),4,2)||SUBSTR(CAST(RFLL_TM AS CHAR(8)),7,2),
        CAST(CAST(ZEROIFNULL(BILL_AMT)*10000 AS DECIMAL(18,0)) AS VARCHAR(255)),
        CAST(CAST(ZEROIFNULL(BILL_RND_AMT)*10000 AS DECIMAL(18,0)) AS VARCHAR(255)),
        CAST(CAST(ZEROIFNULL(BILL_VAT_AMT)*10000 AS DECIMAL(18,0)) AS VARCHAR(255)),
        COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',MOBILE_NUM) AS VARCHAR(255)),'')
FROM    ${TGTVDB}.DAIL_PRP_RFLL_7_ELEVEN
WHERE   AS_OF_DT=CAST('${BUSINESSDATE}' AS DATE)
    AND CAST(REC_START_DT AS DATE)=DATE'${BUSINESSDATE}'-1
    --AND RFLL_TM >= '00:00:00.000000'
    --AND RFLL_TM <= '07:00:00.000000'
    --AND RFLL_TM >= '07:00:01.000000'
    --AND RFLL_TM <= '23:59:59.000000'
    AND TRAN_TYPE <> 'M'
    AND TRAN_TYPE <> 'D'
    AND (TRAN_TYPE <> 'O' OR (TRAN_TYPE ='O' AND REMK1 IS NULL))
    AND ${Condition};
"`

                . ${MasterFxp} -tb ${TABLE_NAME} -db ${DB} -md command -cm "${SCRIPT}" -ef ${UnlFile} -lf "${LOG_FILE_EXPORT}"

                RETURN_CODE=$?
                TOTAL_ROWS=$( expr ${TOTAL_ROWS} + ${ACTIVITY_COUNT} )

                if [ ${RETURN_CODE} -ne 0 ]
                then
                    iecho "ERR: Unload file Fail" | tee -a ${LOGFILE}
                    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
                    return 9
                fi
#                    iecho "INF: Unload file: ${UnlFile}" | tee -a ${LOGFILE}

                rm  -f ${LogTemp}
                rm  -f ${SplitFile}

                ##split -l 4998 -a 3 ${UnlFile} ${DPROMPT_FDIR}/split_prp_rfll_7eleven_G${Counter}_

                if [ $(wc -l ${UnlFile} | awk  '{print $1}') -eq 0 ]
                then
                    touch ${SplitFile}
                else
                    split -l ${SPLITROWS} -a 3 ${UnlFile} ${SplitFile}
                    if [ $? -ne 0 ]
                    then
                        iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
                        return 9
                    fi
                 fi
        fi
        Counter=`expr  $Counter + 1`
done


Counter=1

Curr_date=`date +'%Y%m%d'`
# new for time header format fix to 23 am
Curr_time="235959"

rm -f ${PathName}/CTR_*_${Year}${Month}${Day}*

FullFileName=""

iecho "INF: Starting Split File..." | tee -a ${LOGFILE}

for Line in `echo ${ResultHeader}`
do
     Header=`echo ${Line} | awk -F"|" '{print $2"|"$3"|"$4"|"$5"|"$6"|"$7}'`
     SubFileName1=`echo ${Line} | awk -F"|" '{print $3}'`
     SubFileName2=`echo ${Line} | awk -F"|" '{print $7}'`
     nFile=1

     for File in `ls ${PathName}/split_prp_rfll_7eleven_G${Counter}_*`
     do
        RowOfRec=`wc -l ${File}|awk '{print $1}'`
        SumOfTotlAmnt=`awk -F"|" 'BEGIN {f=0}{f=f+$7}END{printf("%18.0f",f)}' ${File} | awk '{print $1}'`
        Batch_no=`echo "${nFile}"|awk '{if(length($1)==1){print "0000"$1}
                       else if(length($1)==2) {print "000"$1}
                       else if(length($1)==3) {print "00"$1}
                       else if(length($1)==4) {print "0"$1}
                       else {print $1}
                       }'
                       `
        if [ ${SumOfTotlAmnt} -eq 0 ]
        then
                SumOfTotlAmnt="0000"
                TOTAL_ROWS=$(echo "${TOTAL_ROWS} + 1" | bc)
        fi
        echo "${Header}|${Batch_no}|${Curr_date}|${Curr_time}"  > ${PathName}/CTR_${SubFileName1}_${Year}${Month}${Day}${SubFileName2}_${Batch_no}.txt
        cat  ${File}                                            >>${PathName}/CTR_${SubFileName1}_${Year}${Month}${Day}${SubFileName2}_${Batch_no}.txt
        echo "99|${RowOfRec}|${SumOfTotlAmnt}"                  >>${PathName}/CTR_${SubFileName1}_${Year}${Month}${Day}${SubFileName2}_${Batch_no}.txt

#        iecho "INF: Export file: ${PathName}/CTR_${SubFileName1}_${Year}${Month}${Day}${SubFileName2}_${Batch_no}.txt" | tee -a ${LOGFILE}
        FullFileName="${FullFileName} ${PathName}/CTR_${SubFileName1}_${Year}${Month}${Day}${SubFileName2}_${Batch_no}.txt"
        nFile=`expr ${nFile} + 1 `
     done
     Counter=`expr ${Counter} + 1 `
done

ACTIVITY_COUNT=${TOTAL_ROWS}
#iecho "INF: Export file complete all!!" | tee -a ${LOGFILE}

rm -f  ${PathName}/split_prp_rfll_7eleven_*
rm -f  ${PathName}/unl_prp_rfll_7eleven_*.txt

return 0
