#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_ODS_RECN_RECV_KB.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: GenReceive_${bkne}_${BD_YEAR}${BD_MNTH}${BD_DAY}.txt
#-------------------------------------------------------------------------------------------------
##################################################################################################


############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ##########

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

TOTAL_ROWS=0

#PROGNAME=`basename $0`

Usage()
{
        echo "usage: ${PROGNAME} [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date] [Split Rows]"
}

if [ $# -ge 6 ];
then
        PROCESS_NAME=$1
        DB=$2
        TABLE_NAME=$3
        EXPORT_FILE=$4
        LOG_FILE_EXPORT=$5
        BUSINESSDATE=$6
        SplitRows=$7
else
        Usage
        return 9
fi

PathName=$(dirname "${EXPORT_FILE}")

LogTemp="${OutboundLogPath}/LOG_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/File_${PROCESS_NAME}.temp"



#LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
#LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"


Output_path="/gfs_landing1/OUTPUT/RECTOOL"

rm -f ${LogTemp} ${FileTempA}



BD_MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
BD_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_DAY=`echo ${BUSINESS_DATE} | cut -c9-10`


#### EXPORT file register_yyyymmdd.txt #### 

#Receipt_bkcd_txt=GenReceive_${bkne}_${BD_YEAR}${BD_MNTH}${BD_DAY}.txt
##FileName="PO_1ST_BILL_PMT_PARTNER_${BD_YEAR}${BD_MNTH}${BD_DAY}.txt"
#FileName = ${Receipt_bkcd_txt}  ${Output_path}/${FileName}
FullFileName=""
#FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}RECEIPT_`date '+%Y%m%d%H%M%S'`.$$.$RANDOM.log"



if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

for iDay in  0 1 2 3 4
	 do 
 
           Scripts="SELECT COALESCE(CAST(TO_CHAR(AS_OF_DT :: DATE , 'YYYY-MM-DD') AS VARCHAR(10)) ,'9999-12-31') 
	               FROM  ${DB_AGG}.ODS_RECN_DAIL_ECHNL
	 	       WHERE  AS_OF_DT=  DATE '${BUSINESSDATE}' - ${iDay} 
		       GROUP BY 1; " 
         . ${MasterFxp} -db "${DB}" -tb "ODS_RECN_DAIL_ECHNL" -md "command" -cm "${Scripts}"  -ef "${Output_path}/tmpKBANK_ReceiptDate.txt"
  
 
              if  [ -f ${Output_path}/tmpKBANK_ReceiptDate.txt ]; then
                  PARAM_2=`cat ${Output_path}/tmpKBANK_ReceiptDate.txt`
                  if [ -z ${PARAM_2} ];then
		      PARAM_2="9999-12-31"
		  fi
		
	          if [ ${PARAM_2} != "9999-12-31" ]
	           then


SCRIPT="
DROP TABLE IF EXISTS ${STGDB}.Tmp_Receipt_KBANK ;

CREATE  TABLE ${STGDB}.Tmp_Receipt_KBANK as
SELECT subr_numb
,TO_CHAR(as_of_dt::date ,'DD/MM/YYYY')  as as_of_dt
,trns_type_code
, bank_cd
,bank_name
,cast(bill_amnt as DECIMAL(12,2)) as bill_amnt
,'เติมเงิน Manual ' as  remark
,'1311' as  trns_type
	 FROM  ${DB_AGG}.ODS_RECN_DAIL_ECHNL
	 WHERE bank_cd IN ('04','004') and Trns_type in ( 'U','M') and Chck_py_flag = 'F'
	 AND   to_char(as_of_dt::date  , 'yyyy-mm-dd') = to_char('${BUSINESSDATE}':: date , 'yyyy-mm-dd') ;
"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "

--Data
--- EXPORT ---
SELECT CAST(BANK_CD AS VARCHAR(255)) AS BANK_CODE
,CAST(BANK_NAME AS VARCHAR(255)) AS BANK_NAME
FROM ${STGDB}.Tmp_Receipt_KBANK  
GROUP BY 1,2;
;


"`

rm -f /gfs_landing1/OUTPUT/RECTOOL/bank_name.txt

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
#-- Export File --#
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "/gfs_landing1/OUTPUT/RECTOOL/bank_name.txt" -lf "/gfs_landing1/OUTPUT/RECTOOL/LOG/bank_name.log"


# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #

while read line
 do

		
	   bkcd=`echo ${line} |awk -F'|' '{print $1}'`
       bkne=`echo ${line} |awk -F'|' '{print $2}'`
	   bkne=`echo ${bkne} | sed 's/ /_/g'`

	
	Receipt_bkcd_txt=${Output_path}/GenReceive_${bkne}_${BD_YEAR}${BD_MNTH}${BD_DAY}.txt
    FullFileName="${FullFileName} ${Receipt_bkcd_txt}"
        SCRIPT="SELECT  TRIM(CAST(AS_OF_DT AS VARCHAR(255))) AS AS_OF_DT
			 ,TRIM(CAST(SUBR_NUMB AS VARCHAR(255))) AS SUBR_NUMB
			 ,TRIM(CAST(TRNS_TYPE_CODE AS VARCHAR(255))) AS TRNS_TYPE_CODE
			 ,TRIM(CAST(BANK_CD AS VARCHAR(255))) AS BANK_CD
			 ,TRIM(CAST(BILL_AMNT AS VARCHAR(255))) AS BILL_AMNT
			 ,TRIM(CAST(REMARK AS VARCHAR(255))) AS REMARK
			 ,TRIM(CAST(TRNS_TYPE AS VARCHAR(255))) AS TRNS_TYPE
		FROM ${UTLDB}.Tmp_Receipt_KBANK
		WHERE TRIM(BANK_CD) = '${bkcd}';"
		
. ${MasterFxp} -db "edw" -tb "Tmp_Receipt" -md "command" -cm "${SCRIPT}"  -ef "${Receipt_bkcd_txt}.tmp"

 if [ $? -ne 0 ]
 then
   iecho "ERR: Export to ${Receipt_bkcd_txt}.tmp ... Failed"
   exit 1
 else
   iecho "INF: Export to ${Receipt_bkcd_txt}.tmp ... OK"
fi

   cat ${Receipt_bkcd_txt}.tmp  | tr '|' '\t' > ${Receipt_bkcd_txt}
   #unix2dos -ascii ${RecToolPath}/${Receipt_bkcd_txt}.out ${RecToolPath}/${Receipt_bkcd_txt}.txt
   #rm -f ${Receipt_bkcd_txt}.out
   echo "${Receipt_bkcd_txt}.txt...Okay"

  done < ${Output_path}/bank_name.txt
 
    rm -f ${Output_path}/bank_name.txt
    rm -f ${Output_path}/GenReceive_*_${BD_YEAR}${BD_MNTH}${BD_DAY}.txt.tmp
	


RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}
#TOTAL_ROWS_INSERT=${ACTIVITY_COUNT}
#iecho "RETURN CODE = ${RETURN_CODE}"
#iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"

if [ ${RETURN_CODE} -ne 0 ]
then
	 iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
	 iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
	 return 9;
 fi


if [ ${TOTAL_ROWS} -eq 0 ]
then
    iecho "Remark: There are no data in selection. :: (${PARAM_2})" | tee -a ${LOGFILE}
#	return 4;
fi

 fi 
               fi
	       rm -f ${Output_path}/tmpKBANK_ReceiptDate.txt
	  done


