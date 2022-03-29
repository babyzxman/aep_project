#!/bin/ksh
##################################################################################################
#
# DESCRIPTION      : Generate Output File For Process OB_PDE_POP
# AUTHOR                 : Yoswiwat S.
# CREATED DATE : 2010-09-13
# USAGE                     : Export_OB_PDE_POP.sh [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2013-07-02	 Khachornpop W.	: Add COMP_CODE
# 2020-09-08     Nattapon B. :On Header remove system table migration to Vertica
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

PROCESS_NAME="${PROCESS_NAME}"
DB="${DB}"
TABLE_NAME="${TABLE_NAME}"
EXPORT_FILE="${EXPORT_FILE}"
LOG_FILE_EXPORT="${LOG_FILE_EXPORT}"
BUSINESSDATE="${BUSINESSDATE}"


##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

DB=`echo ${DB} | tr '[:upper:]' '[:lower:]'`
CurrDate=`date +%Y%m%d -d "+1 days"`
TOTAL_ROWS=0


FileTempA="${OutboundLogPath}/Outbound_BD_${TABLE_NAME}_${CurrDate}.tmp"
LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}_.temp"

xiSQL="SELECT
NVL(CAST(TO_CHAR((BUSINESSDATE + 1) , 'YYYYMMDD') as varchar)|| ' ' || 
CAST(TO_CHAR(BUSINESSDATE , 'YYYYMMDD') as varchar)|| '','')
FROM ${CTLVWDB}.CTLFW_BUSINESSDATE
WHERE BUSINESSDATEKEY = (SELECT BUSINESSDATEKEY
                         FROM ${CTLVWDB}.CTLFW_PROCESS_ID
                         WHERE PROCESS_NAME = '${PROCESS_NAME}');"

iSQL="SELECT NVL(CAST(TO_CHAR((GREG_DT_DT + 1) , 'YYYYMMDD') AS VARCHAR)|| ' ' || 
CAST(TO_CHAR(GREG_DT_DT , 'YYYYMMDD') AS VARCHAR)|| '','')
FROM ${DB_AGG}.GEOG_CLDR 
WHERE GREG_DT_DT = DATE'${BUSINESS_DATE}' ;"



. ${MasterBteq} -db "${DB}" -md "command" -cm "${iSQL}" -ef "${FileTempA}" -lf "${LogTemp}"

BusinessAddDate=`cat ${FileTempA} |awk '{print $1}'`
BusinessDate=`cat ${FileTempA} |awk '{print $2}'`


rm -f ${LogTemp} ${FileTempA}

#############################################################
 
FileTempA="${OutboundLogPath}/Outbound_Split_File_${PROCESS_NAME}.tmp"
LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}_.temp"

SCRIPTS=`echo "
SELECT 
NVL(TRIM(COALESCE(A.DATA_FILENAME,''))||' '||TRIM(COALESCE(A.DATAFILESUFFIX,''))||'' ,'')
FROM ${CTLVWDB}.CTLFW_System_File A
JOIN ${CTLVWDB}.CTLFW_System B
ON A.CTL_ID = B.CTL_ID
WHERE A.CTL_ID = ${CTL_ID}
AND A.FILE_ID = ${FILE_ID};"`

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPTS}" -ef "${FileTempA}" -lf "${LogTemp}"	 
 
Export_datil=`cat ${FileTempA}`
OutFileName=`echo ${Export_datil} | awk '{print $1}'`
OutSuffix=`echo ${Export_datil} | awk '{print $2}'`
PathName=$(dirname "${EXPORT_FILE}")
EXPORT_FILE="${PathName}/${OutFileName}_${BusinessAddDate}${OutSuffix}"


rm -f ${LogTemp} ${FileTempA}


   SCRIPT=`echo "--Header
SELECT
    'CUSTOMER_NUMBER'           ,
    'SUBSCRIBER_NUMBER'         ,
    'SERIAL_NUMBER'             ,
    'SWITCHON_DATE'             ,
    'SUBSCRIBER_NAME'           ,
    'SUBSCRIBER_TYPE'           ,
    'SUBSCRIBER_STATUS'         ,
    'SWITCHON_REASON_CODE'      ,
    'SWITCHON_REASON_DESC'      ,
    'PREPAID_AOU'               ,
    'SWITCHON_ANALYSIS_CODE'    ,
    'SWITCHON_ANALYSIS_DESC'    ,
    'SWITCHON_TYPECODE'         ,
    'SWITCHON_TYPEDESC'         ,
    'SWITCHON_TYPE'             ,
    'SWITCHON_BY'               ,
    'LOCN_CODE'                 ,
    'LOCN_TYPE_DESC'            ,
    'CUSTOMER_TYPE'             ,
    'CUSTOMER_STATUS'           ,
    'CARD_NUMB'                 ,
    'ID_TYPE'                   ,
    'ID_NUMB'                   ,
    'CUST_TITL'                 ,
    'CUST_FRST_NAME'            ,
    'CUST_LAST_NAME'            ,
    'SUBR_TITL'                 ,
    'SUBR_FRST_NAME'            ,
    'SUBR_LAST_NAME'            ,
    'DATE_OF_BRTH'              ,
    'HOME_TELP_NUMB'            ,
    'OFFC_TELP_NUMB'            ,
    'LEGL_ADDR'                 ,
    'LEGL_PVNC'                 ,
    'LEGL_POST_CODE'            ,
    'LEGL_POSTCODE_SEQ'         ,
    'LEGAL_AMPHUR_DESC'         ,
    'MAIL_ADDRESS'              ,
    'MAIL_PVNC'                 ,
    'MAIL_POST_CODE'            ,
    'EMAL_ADDR'                 ,
    'LANG'                      ,
    'MAIL_POSTCODE_SEQ'         ,
    'MAIL_AMPHUR_DESC'          ,
    'CORPORATE_GROUPCODE'       ,
    'GRUP_NAME'                 ,
    'DEALER_CODE'               ,
    'DEALER_NAME'               ,
    'DEALER_TYPE'               ,
    'DEALER_PROVINCE_CODE'      ,
    'DEALER_PROVINCE_DESC'      ,
    'PRODUCT_CODE'              ,
    'PRODUCT_NAME'              ,
    'PRODUCT_GRUP'              ,
    'PRODUCT_TYPE'              ,
    'PROD_NAME'                 ,
    'FRST_PACK_CODE'            ,
    'FRST_PACK_DESC'            ,
    'LAST_PACK_CODE'            ,
    'LAST_PACK_DESC'            ,
    'PREVIOUSPACKAGE_CODE'      ,
    'PREVIOUSPACKAGE_DESC'      ,
    'PREVIOUSPACKAGE_STARTDATE' ,
    'CURRENTPACKAGE_CODE'       ,
    'CURRENTPACKAGE_DESC'       ,
    'CURRENTPACKAGE_STARTDATE'  ,
    'PACKAGE_GROUP'             ,
    'PACKAGE_GROUPTYPE'         ,
    'PACKAGE_GROUPCODE'         ,
    'COMPLETE_DATE'             ,
    'COMPLETE_USER'             ,
    'COMPLETED_LOCN'            ,
    'COMPLETE_DEAL_NUMB'        ,
    'COMPLETE_DEALERNAME'       ,
    'RESV_DEAL_NUMB'            ,
    'RESERVE_DEALERNAME'        ,
    'ACTV_DATE'                 ,
    'OLD_CARD'                  ,
    'OLD_CARD_STYLE'            ,
    'OLD_CARD_STYLE_DESC'       ,
    'MNP_FLAG'                  ,
    'LASTEST_OPERATOR_CODE'     ,
    'LATEST_OPERATOR'           ,
    'COMP_CODE'
; "`

 . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${EXPORT_FILE}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=$( expr ${TOTAL_ROWS} + ${ACTIVITY_COUNT} )

  if [ ${RETURN_CODE} -ne 0 ]
    then
       iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
  fi

       EXPORT_FILE1="${PathName}/${OutFileName}_${BusinessAddDate}.tmp"


   SCRIPT1=`echo "--Data
 SELECT 
 COALESCE(TO_CHAR(CUSTOMER_NUMBER),'')
,COALESCE(TRIM(CAST(SUBSCRIBER_NUMBER AS VARCHAR(255))),'')
,COALESCE(TRIM(CAST(SERIAL_NUMBER AS VARCHAR(255))),'')
,COALESCE(TRIM(CAST(TO_CHAR(SWITCHON_DATE  , 'YYYY-MM-DD HH:MI:SS') as VARCHAR(19))),'')
,COALESCE(TO_CHAR(SUBSCRIBER_NAME),'')
,COALESCE(TO_CHAR(SUBSCRIBER_TYPE),'')
,COALESCE(TO_CHAR(SUBSCRIBER_STATUS),'')
,COALESCE(TO_CHAR(SWITCHON_REASON_CODE),'')
,COALESCE(TO_CHAR(SWITCHON_REASON_DESC),'')
,COALESCE(TO_CHAR(PREPAID_AOU),'')
,COALESCE(TO_CHAR(SWITCHON_ANALYSIS_CODE),'')
,COALESCE(TO_CHAR(SWITCHON_ANALYSIS_DESC),'')
,COALESCE(TO_CHAR(SWITCHON_TYPECODE),'')
,COALESCE(TO_CHAR(SWITCHON_TYPEDESC),'')
,COALESCE(TO_CHAR(SWITCHON_TYPE),'')
,COALESCE(TO_CHAR(SWITCHON_BY),'')
,COALESCE(TO_CHAR(LOCN_CODE),'')
,COALESCE(TO_CHAR(LOCN_TYPE_DESC),'')
,COALESCE(TO_CHAR(CUSTOMER_TYPE),'')
,COALESCE(TO_CHAR(CUSTOMER_STATUS),'')
,COALESCE(TO_CHAR(CARD_NUMB),'')
,COALESCE(TO_CHAR(ID_TYPE),'')
,COALESCE(TO_CHAR(DTPVTB.SECUREACCESS('AlphaNumeric',ID_NUMB)),'')
,COALESCE(TO_CHAR(CUST_TITL),'')
,COALESCE(TRIM(CAST(CUST_FRST_NAME AS VARCHAR(255))),'')
,COALESCE(TRIM(CAST(CUST_LAST_NAME AS VARCHAR(255))),'')
,COALESCE(TO_CHAR(SUBR_TITL),'')
,COALESCE(TRIM(CAST(SUBR_FRST_NAME AS VARCHAR(255))),'')
,COALESCE(TRIM(CAST(SUBR_LAST_NAME AS VARCHAR(255))),'')
,COALESCE(TRIM(TO_CHAR(CAST(DATE_OF_BRTH AS DATE ), 'DD/MM/YYYY')),'')
,COALESCE(TO_CHAR(HOME_TELP_NUMB),'')
,COALESCE(TO_CHAR(OFFC_TELP_NUMB),'')
,COALESCE(TRIM(CAST(LEGL_ADDR AS VARCHAR(255))),'')
,COALESCE(TO_CHAR(LEGL_PVNC),'')
,COALESCE(TO_CHAR(LEGL_POST_CODE),'')
,COALESCE(TO_CHAR(LEGL_POSTCODE_SEQ),'')
,COALESCE(TO_CHAR(LEGAL_AMPHUR_DESC),'')
,COALESCE(TRIM(CAST(MAIL_ADDRESS AS VARCHAR(255))),'')
,COALESCE(TO_CHAR(MAIL_PVNC),'')
,COALESCE(TO_CHAR(MAIL_POST_CODE),'')
,COALESCE(TO_CHAR(EMAL_ADDR),'')
,COALESCE(TO_CHAR(LANG),'')
,COALESCE(TO_CHAR(MAIL_POSTCODE_SEQ),'')
,COALESCE(TO_CHAR(MAIL_AMPHUR_DESC),'')
,COALESCE(TO_CHAR(CORPORATE_GROUPCODE),'')
,COALESCE(TO_CHAR(GRUP_NAME),'')
,COALESCE(TO_CHAR(DEALER_CODE),'')
,COALESCE(TO_CHAR(DEALER_NAME),'')
,COALESCE(TO_CHAR(DEALER_TYPE),'')
,COALESCE(TO_CHAR(DEALER_PROVINCE_CODE),'')
,COALESCE(TO_CHAR(DEALER_PROVINCE_DESC),'')
,COALESCE(TO_CHAR(PRODUCT_CODE),'')
,COALESCE(TO_CHAR(PRODUCT_NAME),'')
,COALESCE(TO_CHAR(PRODUCT_GRUP),'')
,COALESCE(TO_CHAR(PRODUCT_TYPE),'')
,COALESCE(TO_CHAR(PROD_NAME),'')
,COALESCE(TO_CHAR(FRST_PACK_CODE),'')
,COALESCE(TO_CHAR(FRST_PACK_DESC),'')
,COALESCE(TO_CHAR(LAST_PACK_CODE),'')
,COALESCE(TO_CHAR(LAST_PACK_DESC),'')
,COALESCE(TO_CHAR(PREVIOUSPACKAGE_CODE),'')
,COALESCE(TO_CHAR(PREVIOUSPACKAGE_DESC),'')
,COALESCE(TRIM(TO_CHAR(CAST(PREVIOUSPACKAGE_STARTDATE AS DATE ), 'DD/MM/YYYY')),'')
,COALESCE(TO_CHAR(CURRENTPACKAGE_CODE),'')
,COALESCE(TO_CHAR(CURRENTPACKAGE_DESC),'')
,COALESCE(TRIM(TO_CHAR(CAST(CURRENTPACKAGE_STARTDATE AS DATE ), 'DD/MM/YYYY')),'')
,COALESCE(TO_CHAR(PACKAGE_GROUP),'')
,COALESCE(TO_CHAR(PACKAGE_GROUPTYPE),'')
,COALESCE(TO_CHAR(PACKAGE_GROUPCODE),'')
,COALESCE(TRIM(TO_CHAR(CAST(COMPLETE_DATE AS DATE ), 'DD/MM/YYYY')),'')
,COALESCE(TO_CHAR(COMPLETE_USER),'')
,COALESCE(TO_CHAR(COMPLETED_LOCN),'')
,COALESCE(TO_CHAR(COMPLETE_DEAL_NUMB),'')
,COALESCE(TO_CHAR(COMPLETE_DEALERNAME),'')
,COALESCE(TO_CHAR(RESV_DEAL_NUMB),'')
,COALESCE(TO_CHAR(RESERVE_DEALERNAME),'')
,COALESCE(TRIM(TO_CHAR(CAST(ACTV_DATE AS DATE ), 'DD/MM/YYYY')),'')
,COALESCE(TO_CHAR(OLD_CARD),'')
,COALESCE(TO_CHAR(OLD_CARD_STYLE),'')
,COALESCE(TO_CHAR(OLD_CARD_STYLE_DESC),'')
,COALESCE(TO_CHAR(MNP_FLAG),'')
,COALESCE(TO_CHAR(LATEST_OPRT_CODE),'')
,COALESCE(TO_CHAR(LATEST_OPERATOR),'')
,COALESCE(TO_CHAR(CO_TYPE_SRC_CD),'') --Add 2013-07-02

FROM  ${TGTVDB}.OB_PDE_POP
WHERE CAST (SWITCHON_DATE  AS  DATE) = DATE'${BUSINESSDATE}'
; "`

 . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${SCRIPT1}" -ef "${EXPORT_FILE1}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=$( expr ${TOTAL_ROWS} + ${ACTIVITY_COUNT} )


  if [ ${RETURN_CODE} -ne 0 ]
    then
       iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
  fi

`cat ${EXPORT_FILE1} >> ${EXPORT_FILE}`

rm ${EXPORT_FILE1};

typeset host=`hostname |cut -d. -f1`

FullFileName=${EXPORT_FILE}
ACTIVITY_COUNT=${TOTAL_ROWS}


#HedrFile=/DEV/EDW/TEMP/zexxy/test_mail.txt
#spoolfile=/DEV/EDW/TEMP/zexxy/detail.txt
#ADLOG=/DEV/EDW/TEMP/zexxy/test_mail.log
#echo "From:" "${Host}"   > ${HedrFile}
#echo "To:" "osnattpe@dtac.co.th" >> ${HedrFile}
#echo "Cc:" ""   >> ${HedrFile}
#echo "Subject:" "TEST MAIL" >> ${HedrFile}

#mutt -H ${HedrFile} -a ${EXPORT_FILE} < ${ADLOG}

iecho ": Export Outbound Complete "  | tee -a ${LOGFILE}
return ${RETURN_CODE}
