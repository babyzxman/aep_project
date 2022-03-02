#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_ODS_RECN_RECTIFY.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: Rectify_${bkne}_${clne}_YYYYMMDD.txt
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

#Rectify_bkne_txt=Rectify_${bkne}_${clne}_${BD_YEAR}${BD_MNTH}${BD_DAY}.txt
##FileName="PO_1ST_BILL_PMT_PARTNER_${BD_YEAR}${BD_MNTH}${BD_DAY}.txt"
#FileName = ${Rectify_bkne_txt}  ${Output_path}/${FileName}
FullFileName=""
#FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}RECTIFY_`date '+%Y%m%d%H%M%S'`.$$.$RANDOM.log"
EMAIL="NuntakaR@dtac.co.th; BusarapS@dtac.co.th; MonthaK@dtac.co.th"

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
DROP TABLE IF EXISTS ${STGDB}.TMP_RECTIFY_KBANK;

CREATE TABLE ${STGDB}.TMP_RECTIFY_KBANK AS
	 ( SELECT  a.bank_cd
	              ,a.bank_name
		      ,a.payment_channel
		      ,a.chnl_name
		      ,a.remark
		      ,a.email
		      ,a.subr_numb
		      ,cast(a.total_amount as decimal(18,2)) as total_amount
		      ,cast(a.paid_amount as decimal(18,2)) as paid_amount
		      ,a.duration_amount
		      ,a.pocket_flag
		      ,a.transaction_id 
	  FROM
	      (
		--Case Under  
		SELECT bank_cd,bank_name,chnl_cd  payment_channel, chnl_name , null remark , null Email --Header
			,subr_numb, (main_amnt+ bill_amnt ) total_amount,bill_amnt Paid_amount ,durn_amnt Duration_amount
			, '0'  pocket_flag, trns_id transaction_id
		FROM  ${DB_AGG}.ODS_RECN_DAIL_ECHNL
		WHERE   (main_amnt+ bill_amnt )   > 0
		AND  Trns_type = 'U' and Chck_rc_flag = 'N'
		AND  to_char(as_of_dt::date, 'yyyy-mm-dd') = to_char('${BUSINESSDATE}'::date ,'yyyy-mm-dd')
        AND  bank_cd IN ('04','004')

	  UNION  ALL

		SELECT bank_cd,bank_name,chnl_cd  payment_channel ,chnl_name , null remark , null Email --Header
		       ,subr_numb, bons_amnt  total_amount,0 as  Paid_amount ,0 as  Duration_amount
		       , '1'  pocket_flag, trns_id transaction_id
		FROM  ${DB_AGG}.ODS_RECN_DAIL_ECHNL
		WHERE   bons_amnt > 0
		AND  Trns_type = 'U' and Chck_rc_flag = 'N'
		AND  to_char(as_of_dt::date, 'yyyy-mm-dd') = to_char('${BUSINESSDATE}'::date ,'yyyy-mm-dd')
        AND  bank_cd IN ('04','004')

	  UNION ALL

		--Case  Over  Gen 2 Record  (-)
		SELECT bank_cd,bank_name,chnl_cd  payment_channel ,chnl_name , null remark , null Email --Header
		       ,subr_numb, ((main_amnt+ bill_amnt ) * (-1) )   total_amount, 0  Paid_amount ,(durn_amnt * (-1))  Duration_amount
		       , '0'  pocket_flag, trns_id transaction_id
		FROM  ${DB_AGG}.ODS_RECN_DAIL_ECHNL
		WHERE   (main_amnt+ bill_amnt )  > 0
		AND  Trns_type = 'O' and Chck_rc_flag = 'Y'
		AND  to_char(as_of_dt::date, 'yyyy-mm-dd') = to_char('${BUSINESSDATE}'::date ,'yyyy-mm-dd')
        AND  bank_cd IN ('04','004')

	  UNION  ALL

		SELECT bank_cd,bank_name,chnl_cd  payment_channel ,chnl_name , null remark , null Email --Header
		       ,subr_numb,  (bons_amnt  * (-1))  total_amount,  0 as   Paid_amount ,0 as  Duration_amount
		       , '1'  pocket_flag, trns_id transaction_id
		FROM  ${DB_AGG}.ODS_RECN_DAIL_ECHNL
		WHERE   bons_amnt > 0
		AND  Trns_type = 'O' and Chck_rc_flag = 'Y'
		AND  to_char(as_of_dt::date, 'yyyy-mm-dd') = to_char('${BUSINESSDATE}'::date ,'yyyy-mm-dd')
        AND  bank_cd IN ('04','004')

	  UNION ALL
		
		SELECT bank_cd,bank_name,chnl_cd  payment_channel ,chnl_name, null remark , null Email --Header
		      ,subr_numb, ((main_amnt+ bill_amnt ) * (-1) )   total_amount, 0  Paid_amount ,(durn_amnt * (-1))  Duration_amount
		      , '0'  pocket_flag, trns_id transaction_id
		FROM  ${DB_AGG}.ODS_RECN_DAIL_ECHNL
		WHERE   (main_amnt+ bill_amnt ) > 0
		AND  Trns_type = 'O' and Chck_rc_flag = 'Y'
		AND  to_char(as_of_dt::date, 'yyyy-mm-dd') = to_char('${BUSINESSDATE}'::date ,'yyyy-mm-dd')
        AND  bank_cd IN ('04','004')

	 UNION  ALL

		SELECT bank_cd,bank_name,chnl_cd  payment_channel ,chnl_name , null remark , null Email --Header
		      ,subr_numb,  (bons_amnt  * (-1))  total_amount,  0 as   Paid_amount ,0 as  Duration_amount
		      , '1'  pocket_flag, trns_id transaction_id
		FROM  ${DB_AGG}.ODS_RECN_DAIL_ECHNL
		WHERE   bons_amnt > 0
		AND  Trns_type = 'O' and Chck_rc_flag = 'Y'
		AND  to_char(as_of_dt::date, 'yyyy-mm-dd') = to_char('${BUSINESSDATE}'::date ,'yyyy-mm-dd')
        AND  bank_cd IN ('04','004')

	 UNION ALL

		--Case Over Gen 1 record   (-)
		SELECT bank_cd,bank_name,chnl_cd  payment_channel ,chnl_name , null remark , null Email --Header
		       ,subr_numb, ((main_amnt+ bill_amnt ) * (-1) )   total_amount, 0 Paid_amount ,(durn_amnt * (-1))  Duration_amount
		       , '0'  pocket_flag, trns_id transaction_id
		FROM  ${DB_AGG}.ODS_RECN_DAIL_ECHNL
		WHERE   (main_amnt+ bill_amnt )  > 0
		AND  Trns_type = 'O' and Chck_rc_flag = 'N'
		AND  to_char(as_of_dt::date, 'yyyy-mm-dd') = to_char('${BUSINESSDATE}'::date ,'yyyy-mm-dd')
        AND  bank_cd IN ('04','004')

	 UNION  ALL

		SELECT bank_cd,bank_name,chnl_cd  payment_channel ,chnl_name , null remark , null Email --Header
		       ,subr_numb,  (bons_amnt  * (-1))  total_amount, 0 as Paid_amount ,0 as  Duration_amount
		       , '1'  pocket_flag, trns_id transaction_id
		FROM  ${DB_AGG}.ODS_RECN_DAIL_ECHNL
		WHERE   bons_amnt > 0
		AND  Trns_type = 'O' and Chck_rc_flag = 'N'
		AND  to_char(as_of_dt::date, 'yyyy-mm-dd') = to_char('${BUSINESSDATE}'::date ,'yyyy-mm-dd')
        AND  bank_cd IN ('04','004')

	 UNION ALL

		--Case  Match Gen 1 record   (-)
		SELECT bank_cd,bank_name,chnl_cd  payment_channel ,chnl_name , null remark , null Email --Header
		       ,subr_numb, ((main_amnt+ bill_amnt ) * (-1) )   total_amount, 0  Paid_amount ,(durn_amnt * (-1))  Duration_amount
		       , '0'  pocket_flag, trns_id transaction_id
		FROM  ${DB_AGG}.ODS_RECN_DAIL_ECHNL
		WHERE   (main_amnt+ bill_amnt )  > 0
		AND  Trns_type = 'M' and Chck_rc_flag = 'Y'
		AND  to_char(as_of_dt::date, 'yyyy-mm-dd') = to_char('${BUSINESSDATE}'::date ,'yyyy-mm-dd')
        AND  bank_cd IN ('04','004')

	UNION  ALL

		SELECT bank_cd,bank_name,chnl_cd  payment_channel ,chnl_name , null remark , null Email --Header
		          ,subr_numb,  (bons_amnt  * (-1))  total_amount,0 as  Paid_amount ,0 as  Duration_amount
		          , '1'  pocket_flag, trns_id transaction_id
		FROM  ${DB_AGG}.ODS_RECN_DAIL_ECHNL
		WHERE   bons_amnt > 0
		AND  Trns_type = 'M' and Chck_rc_flag = 'Y'
		AND  to_char(as_of_dt::date, 'yyyy-mm-dd') = to_char('${BUSINESSDATE}'::date ,'yyyy-mm-dd')
        AND  bank_cd IN ('04','004')
	) a)SEGMENTED BY HASH(bank_name,payment_channel,subr_numb)ALL NODES;
"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "


/*--Header
SELECT 'BANK_CODE'
,'BANK_NAME'
,'PAYMENT_CHANNEL'
,'CHNL_NAME'
;*/

--Data
--- EXPORT ---
SELECT CAST(BANK_CD AS VARCHAR(255)) AS BANK_CODE 
,CAST(BANK_NAME AS VARCHAR(255)) AS BANK_NAME
,CAST(PAYMENT_CHANNEL AS VARCHAR(255)) AS PAYMENT_CHANNEL
,CASE WHEN CHNL_NAME = 'ATM SIM' THEN 'ATMSIM'
 ELSE CAST(TRIM(SUBSTR(CHNL_NAME,1,4)) AS VARCHAR(255)) END AS CHNL_NAME
 FROM ${STGDB}.TMP_RECTIFY_KBANK  
 GROUP BY 1,2,3,4;
;


"`

rm -f /gfs_landing1/OUTPUT/RECTOOL/bank_pmnt.txt

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
#-- Export File --#
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "/gfs_landing1/OUTPUT/RECTOOL/bank_pmnt.txt" -lf "/gfs_landing1/OUTPUT/RECTOOL/LOG/bank_pmnt.log"


# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #

while read line
 do
       bkcd=`echo ${line} |awk -F'|' '{print $1}'`
       bkne=`echo ${line} |awk -F'|' '{print $2}'`
	   bkne=`echo ${bkne} | sed 's/ /_/g'`
        clcd=`echo ${line} |awk -F'|' '{print $3}'`
        clne=`echo ${line} |awk -F'|' '{print $4}'`

	Rectify_bkne_txt=${Output_path}/Rectify_${bkne}_${clne}_${BD_YEAR}${BD_MNTH}${BD_DAY}.txt
    FullFileName="${FullFileName} ${Rectify_bkne_txt}"
        SCRIPT_HEAD="SELECT  DISTINCT
	                                  TRIM(CAST(PAYMENT_CHANNEL AS VARCHAR(255))) AS PAYMENT_CHANNEL
					 ,TRIM(CAST('เติมซ่อม ${bkne}  ${clne}' AS VARCHAR(255)))  AS BANK_CHNL_DETL
					 ,TRIM(CAST('${EMAIL}|' AS VARCHAR(255))) AS EMAIL
			       FROM ${STGDB}.TMP_RECTIFY_KBANK 			    
			       WHERE  BANK_CD = '${bkcd}' 
				AND PAYMENT_CHANNEL = '${clcd}' ;"


      . ${MasterFxp} -db "edw" -tb "TMP_RECTIFY" -md "command" -cm "${SCRIPT_HEAD}"  -ef "${Output_path}/tmpHead_${bkcd}_${clcd}.txt"

         if [ $? -ne 0 ]
	 then
	   iecho "ERR: Export To Head ${Output_path}/tmpHead_${bkcd}_${clcd}.txt... Failed"
	   exit 1
	 else
	   iecho "INF: Export To Head ${Output_path}/tmpHead_${bkcd}_${clcd}.txt ... OK"
	fi
 
        SCRIPT_DETL="SELECT   TRIM(CAST(SUBR_NUMB AS VARCHAR(255))) AS SUBR_NUMB
					  ,TRIM(CAST(TOTAL_AMOUNT AS VARCHAR(255))) AS TOTAL_AMOUNT
					  ,TRIM(CAST((CASE WHEN PAID_AMOUNT = 0 THEN '0.00' ELSE PAID_AMOUNT END)  AS VARCHAR(255))) AS PAID_AMOUNT 
					  ,TRIM(CAST(DURATION_AMOUNT AS VARCHAR(255))) AS DURATION_AMOUNT
					  ,TRIM(CAST(POCKET_FLAG AS VARCHAR(255))) AS POCKET_FLAG
					  ,TRIM(CAST(TRANSACTION_ID AS VARCHAR(255))) AS TRANSACTION_ID
			      FROM ${STGDB}.TMP_RECTIFY_KBANK 
			      WHERE  BANK_CD = '${bkcd}' 
				AND PAYMENT_CHANNEL = '${clcd}' ;"
 
      . ${MasterFxp} -db "edw" -tb "TMP_RECTIFY" -md "command" -cm "${SCRIPT_DETL}"  -ef "${Output_path}/tmpDetl_${bkcd}_${clcd}.txt"

         if [ $? -ne 0 ]
	 then
	   iecho "ERR: Export To Detail ${Output_path}/tmpDetl_${bkcd}_${clcd}.txt... Failed"
	   exit 1
	 else
	   iecho "INF: Export To Detail ${Output_path}/tmpDetl_${bkcd}_${clcd}.txt ... OK"
	fi

   cat ${Output_path}/tmpHead_${bkcd}_${clcd}.txt > ${Rectify_bkne_txt}
   cat ${Output_path}/tmpDetl_${bkcd}_${clcd}.txt >> ${Rectify_bkne_txt} 
   
   #unix2dos -ascii ${Rectify_bkne_txt} ${Rectify_bkne_txt} 
   rm -f ${Output_path}/tmpOutput.txt
   rm -f ${Output_path}/tmpHead_${bkcd}_${clcd}.txt
   rm -f ${Output_path}/tmpDetl_${bkcd}_${clcd}.txt
   
   #echo "${Rectify_bkne_txt}"
   #echo "${FullFileName}"
   #echo "${bkne}"


  done < ${Output_path}/bank_pmnt.txt
  
   rm -f ${Output_path}/bank_pmnt.txt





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
    iecho "Remark: There are no data in selection. ::${PARAM_2} " | tee -a ${LOGFILE}
#	return 4;
fi

fi 
               fi
	       rm -f ${Output_path}/tmpKBANK_ReceiptDate.txt
	  done


