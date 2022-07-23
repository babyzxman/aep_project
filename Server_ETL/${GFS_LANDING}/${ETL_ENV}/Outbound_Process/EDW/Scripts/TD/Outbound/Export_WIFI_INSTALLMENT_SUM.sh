#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Export_WIFI_INSTALLMENT_SUM.sh
# DESCRIPTION      : Run Outbound to summary revenue of subscriber who subscribe package that content WIFI service 
# AUTHOR           : Sunisa N.
# CREATED DATE     : 2018-11-05
# CHANGE LOG       : 
# 2020-09-08       : Nattapon B. On Header remove system table migration to Vertica
# 2022-04-01       : Watcharin KO. Change condition SBSCRPN_CLASS_NM = 'STAFF ' to 'STAFF'
# 2022-07-05       : Kanokwan R.   Header remove -- FROM ${CTLVWDB}.CTLFW_PROCESS WHERE PROCESS_NAME = 'P_OB_WIFI_INSTALLMENT_SUM_D'
#################################################################################################


#-- Get Variable Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc


TOTAL_ROWS=0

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

VIEWDB=`Func_Get_Database_Name "ccb" "VIEWDB"`

# ================================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/USERDATA/WIFI_INSTALLMENT
# Export File Name: WIFI_INSTALLMENT_YYYYMM_SUM_C*.csv
# ================================================================================== #
FileTemp="${OutboundLogPath}/Outbound_GetMnth_${PROCESS_NAME}.tmp"
LogFileTemp="${OutboundLogPath}/Outbound_GetMnth_${PROCESS_NAME}.log"
StrtOfMnth=`echo ${BUSINESSDATE}|awk -F'-' '{print $1"-"$2"-01"}'`

. ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT (GREG_MTH_ID) AS '' FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_DT_DT = DATE '${StrtOfMnth}'- 1 ;" -ef "${FileTemp}" -lf "${LogFileTemp}"

G_MNTH=`cat ${FileTemp} | awk '{print $1}'`
rm -f ${FileTemp} ${LogFileTemp}

typeset -i DD=`echo ${BUSINESSDATE}|awk -F'-' '{print $3}'`
case ${DD} in 
  28) YYYYMM=`echo ${BUSINESSDATE}|awk -F'-' '{print $1$2}'` ;
      BEGCYC=1 ; ENDCYC=6 ; FILE_SUBFIX=1_6 ;;
   4) YYYYMM=${G_MNTH} ;
      BEGCYC=7 ; ENDCYC=7 ; FILE_SUBFIX=7   ;;
esac

rm -f ${FileTemp} ${LogFileTemp}

  ##------------------------
  ##:-- Validate data   
  ##------------------------
  #G-able comment
# if [ ${DD} = 28 ]
# then
# ValidQry="
# SELECT 'Y'
# FROM ${CTLVWDB}.CTLFW_PROCESS_ID_HIST
# WHERE PROCESS_NAME ='P_SE_MNTH_BILL_CHRG_DETL_CBS_C'
# AND PROCESS_STATE='99'
# AND BUSINESSDATE BETWEEN  TO_DATE('${YYYYMM}04', 'YYYYMMDD') AND TO_DATE('${YYYYMM}24', 'YYYYMMDD')
# HAVING COUNT(DISTINCT BUSINESSDATE)  = 6;

# -- .IF ACTIVITYCOUNT = 0 THEN .QUIT 8
# ;
# "
# elif [ ${DD} = 4 ] 
# then
# ValidQry="
# SELECT 'Y'
# FROM ${CTLVWDB}.CTLFW_PROCESS_ID_HIST
# WHERE PROCESS_NAME ='P_SE_MNTH_BILL_CHRG_DETL_CBS_C'
# AND PROCESS_STATE='99'
# AND BUSINESSDATE =  TO_DATE('${YYYYMM}28', 'YYYYMMDD')
# HAVING COUNT(DISTINCT BUSINESSDATE)  = 1;

# -- .IF ACTIVITYCOUNT = 0 THEN .QUIT 8
# ;
# "
# fi

# . ${MasterBteq} -db "${DB}" -md "command" -cm "${ValidQry}" -ef "${FileTemp}" -lf "${LogFileTemp}"

if [ $? -ne 0 ]
then
   iecho "ERR: Validate fail : MNTH_BILL_CHRG_DETL_CBS is not available."                | tee -a ${LOGFILE}
   iecho "ERR: See Log File (${LogFileTemp})" | tee -a ${LOGFILE}
   return 9
fi
rm -f ${FileTemp} ${LogFileTemp}

##EXPORT_PATH_NAME=`dirname ${EXPORT_FILE_NAME}`
EXPORT_PATH_NAME=$(dirname "${EXPORT_FILE_NAME}")
EXPORT_FILE_NAME=$(dirname "${EXPORT_FILE_NAME}")/WIFI_INSTALLMENT_${YYYYMM}_SUM_C${FILE_SUBFIX}.csv
#EXPORT_FILE_NAME=${EXPORT_PATH_NAME}/WIFI_INSTALLMENT_${YYYYMM}_SUM_C${FILE_SUBFIX}.csv
#LOG_PATH_NAME=`dirname ${LOG_FILE_EXPORT}`
#LOG_FILE_EXPORT=${LOG_PATH_NAME}/WIFI_INSTALLMENT_${YYYYMM}_SUM_C${FILE_SUBFIX}.log

FullFileName=${EXPORT_FILE_NAME}
iFullLogName=${LOG_FILE_EXPORT}

  ##------------------------
  ##:- PREPARE STAGING TABLE
  ##------------------------

SCRIPT="
-- .SET ERRORLEVEL 3807 SEVERITY 0;

DROP TABLE IF EXISTS  ${STGDB}.SUM_WIFI_INSTALLMENT;

-- .SET ERRORLEVEL 3807 SEVERITY 8;

CREATE TABLE ${STGDB}.SUM_WIFI_INSTALLMENT AS
(
SELECT 
       COMP_CD
      ,SUM(CASE WHEN BILL_CYC_ID = 1 THEN WIFI_AMNT ELSE 0 END) AS WIFI_AMNT_CYC1
      ,SUM(CASE WHEN BILL_CYC_ID = 2 THEN WIFI_AMNT ELSE 0 END) AS WIFI_AMNT_CYC2
      ,SUM(CASE WHEN BILL_CYC_ID = 3 THEN WIFI_AMNT ELSE 0 END) AS WIFI_AMNT_CYC3
      ,SUM(CASE WHEN BILL_CYC_ID = 4 THEN WIFI_AMNT ELSE 0 END) AS WIFI_AMNT_CYC4
      ,SUM(CASE WHEN BILL_CYC_ID = 5 THEN WIFI_AMNT ELSE 0 END) AS WIFI_AMNT_CYC5
      ,SUM(CASE WHEN BILL_CYC_ID = 6 THEN WIFI_AMNT ELSE 0 END) AS WIFI_AMNT_CYC6
      ,SUM(CASE WHEN BILL_CYC_ID = 7 THEN WIFI_AMNT ELSE 0 END) AS WIFI_AMNT_CYC7
FROM (
SELECT
         CASE WHEN A.CO_TYPE_CD = 421856739 THEN '10' ELSE '20' END AS COMP_CD
        ,A.BILL_CYC_ID
        ,COUNT(DISTINCT A.BILL_STMT_ID||A.CHRG_SBSCRPN_ID||A.CHRG_OFFER_ID) AS NTRNS
       -- ,NTRNS*69 AS WIFI_AMNT
        ,COUNT(DISTINCT A.BILL_STMT_ID||A.CHRG_SBSCRPN_ID||A.CHRG_OFFER_ID)*69 AS WIFI_AMNT
FROM ${TGTVDB}.MNTH_BILL_CHRG_DETL AS A
INNER JOIN ${TGTVDB}.USAG_SEVE_TYPE AS UST
   ON A.USG_SRVC_PROD_ID = UST.PROD_ID
INNER JOIN ${TGTVDB}.MAPP_POCKET AS  MP
   ON A.DEFND_VAL_ID = MP.DEFND_VAL_ID
LEFT JOIN ${TGTVDB}.SBSCRPN_CLASS AS SC
   ON A.SBSCRPN_CLASS_CD = SC.SBSCRPN_CLASS_CD
INNER JOIN ${TGTVDB}.MAPP_PROD_RNG AS MPR
   ON A.PROD_RANGE_ID = MPR.PROD_ID
INNER JOIN ${TGTVDB}.DIM_CO_TYPE AS DCT
   ON A.CO_TYPE_CD = DCT.CO_TYPE_CD
INNER JOIN ${TGTVDB}.MAPP_PACK_WIFI AS WIFI
    ON A.CHRG_OFFER_ID = WIFI.OFFER_ID
WHERE 1=1
AND MP.DEFND_VAL_SRC_CD_VAL = '3000'
AND A.INV_MNTH = ${YYYYMM}
AND A.BILL_CYC_ID BETWEEN ${BEGCYC} AND ${ENDCYC}
AND A.OFFER_RANGE_NM IN ('Main Offer (Postpaid)')
AND MPR.PROD_RNG_NM IN ( 'Fixed pay' , 'Monthly Fee')
AND SC.SBSCRPN_CLASS_NM   IN  ( 'AIRPORT','DUMMY ROAMING','OTHER TYPE','TAXI','WORLD RADIO','N/A','UNKNOWN','Normal', 'STAFF' , 'VIP')
AND (
     (DCT.CO_TYPE_SRC_CD = '20' AND SC.SBSCRPN_CLASS_NM IN ('STAFF' , 'VIP')  AND MP.DEFND_VAL_CLASS_TYPE_GRP_NM IN ('M', 'P'))
     OR (
            MP.DEFND_VAL_CLASS_TYPE_GRP_NM = 'M' AND A.USG_FLAG = 'Y'
        )
    )   
GROUP BY 1,2
) SRC GROUP BY 1
)   
;
"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTemp}" -lf "${LogFileTemp}"

if [ $? -ne 0 ]
then
    cat ${LogFileTemp} >> ${LOG_FILE_EXPORT}
    rm -f ${FileTemp} ${LogFileTemp} 
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
else 
    cat ${LogFileTemp} >> ${LOG_FILE_EXPORT}
    rm -f ${FileTemp} ${LogFileTemp}
fi

  ##---------------------
  ##:- EXPORT
  #----------------------
if [ ${DD} = 28 ]
then

ExpQry="
--Header
SELECT
    'Company'||','||
    'Cycle 1'||','||
    'Cycle 2'||','||
    'Cycle 3'||','||
    'Cycle 4'||','||
    'Cycle 5'||','||
    'Cycle 6' as TXT
;

--Data
SELECT 
       COALESCE(CAST(SRC.COMP_CD AS VARCHAR(255)),'')||','||
       COALESCE(TO_CHAR(SRC.WIFI_AMNT_CYC1::DECIMAL(12,4)),'')||','||
       COALESCE(TO_CHAR(SRC.WIFI_AMNT_CYC2::DECIMAL(12,4)),'')||','||
       COALESCE(TO_CHAR(SRC.WIFI_AMNT_CYC3::DECIMAL(12,4)),'')||','||
       COALESCE(TO_CHAR(SRC.WIFI_AMNT_CYC4::DECIMAL(12,4)),'')||','||
       COALESCE(TO_CHAR(SRC.WIFI_AMNT_CYC5::DECIMAL(12,4)),'')||','||
       COALESCE(TO_CHAR(SRC.WIFI_AMNT_CYC6::DECIMAL(12,4)),'') AS TXT
FROM  ${STGDB}.SUM_WIFI_INSTALLMENT SRC
;


SELECT
       COALESCE(CAST('Grand Total' AS VARCHAR(255)),'')||','||
       COALESCE(TO_CHAR(SRC.WIFI_AMNT_CYC1::DECIMAL(12,4)),'')||','||
       COALESCE(TO_CHAR(SRC.WIFI_AMNT_CYC2::DECIMAL(12,4)),'')||','||
       COALESCE(TO_CHAR(SRC.WIFI_AMNT_CYC3::DECIMAL(12,4)),'')||','||
       COALESCE(TO_CHAR(SRC.WIFI_AMNT_CYC4::DECIMAL(12,4)),'')||','||
       COALESCE(TO_CHAR(SRC.WIFI_AMNT_CYC5::DECIMAL(12,4)),'')||','||
       COALESCE(TO_CHAR(SRC.WIFI_AMNT_CYC6::DECIMAL(12,4)),'') AS TXT
FROM 
(
SELECT
  SUM(WIFI_AMNT_CYC1) AS WIFI_AMNT_CYC1,
  SUM(WIFI_AMNT_CYC2) AS WIFI_AMNT_CYC2,
  SUM(WIFI_AMNT_CYC3) AS WIFI_AMNT_CYC3,
  SUM(WIFI_AMNT_CYC4) AS WIFI_AMNT_CYC4,
  SUM(WIFI_AMNT_CYC5) AS WIFI_AMNT_CYC5,
  SUM(WIFI_AMNT_CYC6) AS WIFI_AMNT_CYC6
FROM ${STGDB}.SUM_WIFI_INSTALLMENT
) SRC
;
"
elif [ ${DD} = 4 ] 
then

ExpQry="
SELECT
       CAST('Company' AS VARCHAR(255))||','||
       CAST('Cycle 7' AS VARCHAR(255)) AS TXT
-- FROM ${CTLVWDB}.CTLFW_PROCESS
-- WHERE PROCESS_NAME = 'P_OB_WIFI_INSTALLMENT_SUM_D'
;

SELECT
       COALESCE(CAST(SRC.COMP_CD AS VARCHAR(255)),'')||','||
       COALESCE(TO_CHAR(SRC.WIFI_AMNT_CYC7::DECIMAL(12,4)),'') AS TXT
FROM  ${STGDB}.SUM_WIFI_INSTALLMENT SRC
;


SELECT
       COALESCE(CAST('Grand Total' AS VARCHAR(255)),'')||','||
       COALESCE(TO_CHAR(SRC.WIFI_AMNT_CYC7::DECIMAL(12,4)),'') AS TXT
FROM
(
SELECT
  SUM(WIFI_AMNT_CYC7) AS WIFI_AMNT_CYC7
FROM ${STGDB}.SUM_WIFI_INSTALLMENT
) SRC
;
"

fi

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LogFileTemp}"

RETURN_CODE=$?
if [ ${RETURN_CODE} -ne 0 ]
then
  cat ${LogFileTemp} >> ${LOG_FILE_EXPORT}
  rm -f ${LogFileTemp}
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 8
else
  cat ${LogFileTemp} >> ${LOG_FILE_EXPORT}
  rm -f ${LogFileTemp}
fi
