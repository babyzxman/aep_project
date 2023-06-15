#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_OB_DAIL_CTRN_KPI_TARGET.sh
# AUTHOR	        : Kanokwan R.
# CREATED DATE		: 2023-02-20
# FILE_NAME		    : D_CORPKPI_TARGET_01_<YYYYMMDD>.txt.gpg
#-------------------------------------------------------------------------------------------------
# Change Date  Changed By             Change Description
# -----------  ---------------------  -----------------------------------------------------------
# 01-06-2023   Kanokwan R.             Change condition
#                                        1	level Region change Area Code to use column T_ZONE_CD 
#                                        2	level province from 77 province to be sale cluster 
#                                          -	AREA_CD  = T_HOP_CD 
#                                          -	AREA DESC = T_HOP_NM  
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

##PathName=$(dirname "${EXPORT_FILE}")

PathName="/gfs_landing1/OUTPUT/OUTBOUND/Finance"


LogTemp="${OutboundLogPath}/LOG_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/File_${PROCESS_NAME}.temp"



#LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
#LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"


##Output_path="/gfs_landing1/OUTPUT/test"

rm -f ${LogTemp} ${FileTempA}



BD_MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
BD_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_DAY=`echo ${BUSINESS_DATE} | cut -c9-10`
YYYYMMDD=`echo ${BD_YEAR}${BD_MNTH}${BD_DAY}`
HH=`date "+%T"| cut -c1-2`
MM=`date "+%T"| cut -c4-5`
SS=`date "+%T"| cut -c7-8`
HHMMSS=`echo ${HH}${MM}${SS}`

DATE_DATE=`echo ${BUSINESSDATE}`



#### EXPORT file register_mmyyyy.txt #### 
FileName="D_CORPKPI_TARGET_01_${YYYYMMDD}.txt"
#FullFileName="${PathName}/${FileName}"
FullFileName=`echo "${PathName}/${FileName}"`
OutLogPath="${PathName}/LOG/"
iFullLogName="${OutLogPath}D_CORPKPI_TARGET_01_${YYYYMMDD}.crtl"
#iFullLogName="${PathName}/D_CORPKPI_TARGET_01_${YYYYMMDD}.crtl"


if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT=$(echo "");

#. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

vsql -qtc "${SCRIPT}" >>  ${LOG_FILE_EXPORT}  2>&1


if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "

select  'TM_KEY_DAY'
,'METRIC_CD'
,'METRIC_NAME'
,'METRIC_VALUE'
,'COMP_CD'
,'VERSION'
,'AREA_CD'
,'AREA_DESC'
,'AREA_TYPE'
,'LOAD_DATE'
,'REMARK';

--Data
SELECT CAST(to_char(DAY_ID,'YYYYMMDD') AS INT) AS TM_KEY_DAY
      ,CASE WHEN TARGET_TYPE = 'Prepaid revenue' THEN 'DB1R000100'
            WHEN TARGET_TYPE = 'Prepaid SIM sales unit' THEN 'DB1S000101'
            WHEN TARGET_TYPE = 'Prepaid churn' THEN 'DB1S000200'
            WHEN TARGET_TYPE = 'Postpaid revenue' THEN 'DB2R000100'
            WHEN TARGET_TYPE = 'Postpaid revenue - Indi' THEN 'DB2R010100'
            WHEN TARGET_TYPE IN ('Postpaid revenue - Corp','Postpaid revenue - SME') THEN 'DB2R020100'
            WHEN TARGET_TYPE = 'Postpaid churn' THEN 'DB2S000200'
            WHEN TARGET_TYPE = 'Postpaid churn - Indi' THEN 'DB2S010200'
            WHEN TARGET_TYPE IN ('Postpaid churn - SME' , 'Postpaid churn - Corp') THEN 'DB2S020200' 
       END AS METRIC_CD
      ,CASE WHEN TARGET_TYPE = 'Prepaid revenue' THEN 'Prepay Revenue'
            WHEN TARGET_TYPE = 'Prepaid SIM sales unit' THEN 'Prepay Activation sub'
            WHEN TARGET_TYPE = 'Prepaid churn' THEN 'Prepay Churn Sub'
            WHEN TARGET_TYPE = 'Postpaid revenue' THEN 'Postpaid Revenue'
            WHEN TARGET_TYPE = 'Postpaid revenue - Indi' THEN 'Postpaid Revenue B2C'
            WHEN TARGET_TYPE IN ('Postpaid revenue - Corp','Postpaid revenue - SME') THEN 'Postpaid Revenue B2B'
            WHEN TARGET_TYPE = 'Postpaid churn' THEN 'Postpaid Churn Sub'
            WHEN TARGET_TYPE = 'Postpaid churn - Indi' THEN 'Postpaid Churn Sub B2C'
            WHEN TARGET_TYPE IN ('Postpaid churn - SME' , 'Postpaid churn - Corp') THEN 'Postpaid Churn Sub B2B'
       END AS METRIC_NAME
      ,SUM(TARGET_VALUE) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'T' AS VERSION
      ,'P' AS AREA_CD
      ,'Nationwide' AS AREA_DESC
      ,'P' AS AREA_TYPE
	  ,'${DATE_DATE}'::timestamp AS LOAD_DATE
	  ,NULL AS REMARK
	  
FROM DTPVTA.ODS_DEF_CLSTR_TRGT AS TRGT

WHERE TRGT.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-1)) + 1 AND LAST_DAY(DATE'${DATE_DATE}')
AND TRGT.CLSTR_CD = 'NATIONWIDE' 
AND TARGET_TYPE IN ('Prepaid revenue','Prepaid SIM sales unit','Prepaid churn','Postpaid revenue',
'Postpaid revenue - Indi','Postpaid revenue - Corp','Postpaid revenue - SME',
'Postpaid churn','Postpaid churn - Indi','Postpaid churn - SME','Postpaid churn - Corp')
GROUP BY 1,2,3,5,6,7,8,9,10,11

------------------- Province (Target)----------------------

UNION 
SELECT CAST(to_char(DAY_ID,'YYYYMMDD') AS INT) AS TM_KEY_DAY
      ,CASE WHEN TARGET_TYPE = 'Prepaid revenue' THEN 'DB1R000100'
            WHEN TARGET_TYPE = 'Prepaid SIM sales unit' THEN 'DB1S000101'
            WHEN TARGET_TYPE = 'Prepaid churn' THEN 'DB1S000200'
            WHEN TARGET_TYPE = 'Postpaid revenue' THEN 'DB2R000100'
            WHEN TARGET_TYPE = 'Postpaid revenue - Indi' THEN 'DB2R010100'
            WHEN TARGET_TYPE IN ('Postpaid revenue - Corp','Postpaid revenue - SME') THEN 'DB2R020100'
            WHEN TARGET_TYPE = 'Postpaid churn' THEN 'DB2S000200'
            WHEN TARGET_TYPE = 'Postpaid churn - Indi' THEN 'DB2S010200'
            WHEN TARGET_TYPE IN ('Postpaid churn - SME' , 'Postpaid churn - Corp') THEN 'DB2S020200' 
       END AS METRIC_CD
      ,CASE WHEN TARGET_TYPE = 'Prepaid revenue' THEN 'Prepay Revenue'
            WHEN TARGET_TYPE = 'Prepaid SIM sales unit' THEN 'Prepay Activation sub'
            WHEN TARGET_TYPE = 'Prepaid churn' THEN 'Prepay Churn Sub'
            WHEN TARGET_TYPE = 'Postpaid revenue' THEN 'Postpaid Revenue'
            WHEN TARGET_TYPE = 'Postpaid revenue - Indi' THEN 'Postpaid Revenue B2C'
            WHEN TARGET_TYPE IN ('Postpaid revenue - Corp','Postpaid revenue - SME') THEN 'Postpaid Revenue B2B'
            WHEN TARGET_TYPE = 'Postpaid churn' THEN 'Postpaid Churn Sub'
            WHEN TARGET_TYPE = 'Postpaid churn - Indi' THEN 'Postpaid Churn Sub B2C'
            WHEN TARGET_TYPE IN ('Postpaid churn - SME' , 'Postpaid churn - Corp') THEN 'Postpaid Churn Sub B2B'
       END AS METRIC_NAME
      ,SUM(TARGET_VALUE) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'T' AS VERSION
	  ,CASE WHEN PROVINCE_CD < '0' THEN '-1' ELSE T_HOP_CD END  AS AREA_CD
      ,CASE WHEN PROVINCE_CD < '0' THEN 'unknown' ELSE T_HOP_NM END AS AREA_DESC
      ,'H' AS AREA_TYPE
	  ,'${DATE_DATE}'::timestamp AS LOAD_DATE
	  ,NULL AS REMARK
	  
FROM DTPVTA.ODS_DEF_CLSTR_TRGT AS TRGT
LEFT JOIN (SELECT DISTINCT ACCT_TYPE_CD,CLSTR_CD,PROVINCE_CD,T_HOP_CD,T_HOP_NM
           FROM DTPVTA.ODS_DEF_CLSTR_MAST_POPP
           WHERE REC_END_DT::DATE = '9999-12-31') AS MAST
ON TRGT.CLSTR_CD = MAST.CLSTR_CD

WHERE TRGT.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-1)) + 1 AND LAST_DAY(DATE'${DATE_DATE}')
AND TRGT.CLSTR_CD <> 'NATIONWIDE' 
AND TARGET_TYPE IN ('Prepaid revenue','Prepaid SIM sales unit','Prepaid churn','Postpaid revenue',
'Postpaid revenue - Indi','Postpaid revenue - Corp','Postpaid revenue - SME',
'Postpaid churn','Postpaid churn - Indi','Postpaid churn - SME','Postpaid churn - Corp')
GROUP BY 1,2,3,5,6,7,8,9,10,11

------------------- Region (Target)----------------------

UNION 
SELECT CAST(to_char(DAY_ID,'YYYYMMDD') AS INT) AS TM_KEY_DAY
      ,CASE WHEN TARGET_TYPE = 'Prepaid revenue' THEN 'DB1R000100'
            WHEN TARGET_TYPE = 'Prepaid SIM sales unit' THEN 'DB1S000101'
            WHEN TARGET_TYPE = 'Prepaid churn' THEN 'DB1S000200'
            WHEN TARGET_TYPE = 'Postpaid revenue' THEN 'DB2R000100'
            WHEN TARGET_TYPE = 'Postpaid revenue - Indi' THEN 'DB2R010100'
            WHEN TARGET_TYPE IN ('Postpaid revenue - Corp','Postpaid revenue - SME') THEN 'DB2R020100'
            WHEN TARGET_TYPE = 'Postpaid churn' THEN 'DB2S000200'
            WHEN TARGET_TYPE = 'Postpaid churn - Indi' THEN 'DB2S010200'
            WHEN TARGET_TYPE IN ('Postpaid churn - SME' , 'Postpaid churn - Corp') THEN 'DB2S020200' 
       END AS METRIC_CD
      ,CASE WHEN TARGET_TYPE = 'Prepaid revenue' THEN 'Prepay Revenue'
            WHEN TARGET_TYPE = 'Prepaid SIM sales unit' THEN 'Prepay Activation sub'
            WHEN TARGET_TYPE = 'Prepaid churn' THEN 'Prepay Churn Sub'
            WHEN TARGET_TYPE = 'Postpaid revenue' THEN 'Postpaid Revenue'
            WHEN TARGET_TYPE = 'Postpaid revenue - Indi' THEN 'Postpaid Revenue B2C'
            WHEN TARGET_TYPE IN ('Postpaid revenue - Corp','Postpaid revenue - SME') THEN 'Postpaid Revenue B2B'
            WHEN TARGET_TYPE = 'Postpaid churn' THEN 'Postpaid Churn Sub'
            WHEN TARGET_TYPE = 'Postpaid churn - Indi' THEN 'Postpaid Churn Sub B2C'
            WHEN TARGET_TYPE IN ('Postpaid churn - SME' , 'Postpaid churn - Corp') THEN 'Postpaid Churn Sub B2B'
       END AS METRIC_NAME
      ,SUM(TARGET_VALUE) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'T' AS VERSION
      ,T_ZONE_CD AS AREA_CD
      ,CASE WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'BMA-EAST' THEN 'BMA-East'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'BMA-WEST' THEN 'BMA-West'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'CW'       THEN 'CW'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'E'        THEN 'E'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'N'        THEN 'N'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'NE-1'     THEN 'NE-1'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'NE-2'     THEN 'NE-2'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'S'        THEN 'S'
        	 ELSE 'unknown' 
        END AS AREA_DESC
      ,'G' AS AREA_TYPE
	  ,'${DATE_DATE}'::timestamp AS LOAD_DATE
	  ,NULL AS REMARK
	  
FROM DTPVTA.ODS_DEF_CLSTR_TRGT AS TRGT
LEFT JOIN (SELECT DISTINCT ACCT_TYPE_CD,CLSTR_CD,ZONE_CD,ZONE_EN,T_ZONE_CD
           FROM DTPVTA.ODS_DEF_CLSTR_MAST_POPP
           WHERE REC_END_DT::DATE = '9999-12-31') AS MAST
ON TRGT.CLSTR_CD = MAST.CLSTR_CD
WHERE TRGT.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-1)) + 1 AND LAST_DAY(DATE'${DATE_DATE}')
AND TRGT.CLSTR_CD <> 'NATIONWIDE' 
AND TARGET_TYPE IN ('Prepaid revenue','Prepaid SIM sales unit','Prepaid churn','Postpaid revenue',
'Postpaid revenue - Indi','Postpaid revenue - Corp','Postpaid revenue - SME',
'Postpaid churn','Postpaid churn - Indi','Postpaid churn - SME','Postpaid churn - Corp')
GROUP BY 1,2,3,5,6,7,8,9,10,11;
"`

rm -f ${FullFileName}

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
#-- Export File --#
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"



RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}
#TOTAL_ROWS_INSERT=${ACTIVITY_COUNT}
#iecho "RETURN CODE = ${RETURN_CODE}"
iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"

# ======================================================== #
# Convert UTF                                              #
# ======================================================== #
new_file=${FullFileName}.new
iconv -f iso-8859-11 -t UTF-8 ${FullFileName} > ${new_file}  
mv ${new_file} ${FullFileName}

    #===========================================================#
    #                   Copy File                               #
    #   Export Path Name: /${TDENV}/EDW/OUTPUT/test/             #
    #===========================================================#
    # CP_PATH_NAME=${TDENV}/EDW/OUTPUT/test
     CP_PATH_NAME=${PathName}
     CP_FILE_NAME=D_CORPKPI_TARGET_01_${YYYYMMDD}.txt
     #cp  ${FullFileName}.tmp ${CP_PATH_NAME}${CP_FILE_NAME}
     #rm -f ${FullFileName}*.tmp
	 EN_FILE_NAME=${FullFileName}.gpg
	 
##	gpg --always-trust --batch --yes --output ${EN_FILE_NAME} -r itdp-di@truecorp.co.th --encrypt ${FullFileName}
	gpg --always-trust --batch --yes --output ${EN_FILE_NAME} -r itdp-di@truecorp.co.th --encrypt ${FullFileName}

    if [ $? -ne 0 ]
    then
       iecho "ERR: Copy file ${FullFileName}.tmp to ${CP_PATH_NAME}${CP_FILE_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
    fi

    FileTempA=${CP_PATH_NAME}List_File_Name.temp
    echo ${FullFileName}.gpg >> $FileTempA
    chmod 775 ${FullFileName}.gpg
	
 
    #===========================================================#
    #              Generate Log File                            #
    #   Export Path Name:          #
    #===========================================================#
     CP_LOG_PATH=${PathName}
     CP_LOG_NAME=${FullFileName}.gpg.ctrl


     #echo "$(date +'%Y%m%d%H%M%S') ${PROCESS_NAME} ==> ${FILE_SIZE:-0} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${CP_LOG_NAME}
	 #echo "${CP_FILE_NAME}|${ACTIVITY_COUNT:-0} " > ${CP_LOG_NAME}
	 #echo file_name|row|sha256sum 
	#sha256sum ${EN_FILE_NAME} | head -c 64 > ${CP_LOG_NAME}
	 #SHASUM=`cat ${CP_LOG_NAME} | awk '{print $1}'|sort -u`
	Row_rec=$(echo "${ACTIVITY_COUNT}-1"|bc)
	#echo "" > ${CP_LOG_NAME}
	echo "${CP_FILE_NAME}|${Row_rec}" > ${CP_LOG_NAME}
	 
	

     if [ $? -ne 0 ]
     then
       iecho "ERR: Generate log file ${CP_LOG_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export log file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
     fi

    chmod 775 ${CP_LOG_NAME}
    FileTempB=$CP_LOG_PATH/List_Log_File_Name.temp
    echo ${CP_LOG_NAME} >> $FileTempB


#SCRIPT="DROP TABLE IF EXISTS ${DB_STAGE}.VOL_CMP_POST_CMPGN_PRO CASCADE;"
#. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

  # ======================================================== #
  # Send mail                                                #
  # ======================================================== #

      message_body=${OutboundLogPath}/Mail_content_${PROCESS_NAME}.html
    rm -f ${message_body}

# Create HTML for send e-mail
(
echo "<html>"
echo "<body>"
echo "Dear all,"
echo "<br/>"
echo "<p>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Please kindly see the attached file.</p>"
echo ""
echo "<br/>"
echo "<p>Best Regards,<br/>"
echo "BI Data Management Team.<br/></p>"
echo ""
echo "</body>"
echo "</html>"
) > ${message_body}

echo ${message_body}
    
  mail_to="manthana.thongkam@dtac.co.th"
  mail_cc="VDPPBK03@dtac.co.th"
  
  mail_subj="Citrine Outbound KPI : Target as of ${YYYYMMDD}"
 
  mutt -e "set content_type=text/html" -s "${mail_subj}" -c "${mail_cc}" -a "${CP_PATH_NAME}/${CP_FILE_NAME}" -- "${mail_to}" < ${message_body} 

#cat  ${FileTempB} >>  ${FileTempA}
iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"
ACTIVITY_COUNT=${TOTAL_ROWS}
iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"
FullFileName=`cat ${FileTempA} ${FileTempB} | awk '{print $1}'|sort -u`
iFullLogName=`cat ${FileTempB} | awk '{print $1}'|sort -u`
echo "${FullFileName}"

rm -f ${FileTempA} ${FileTempB}


