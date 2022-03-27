#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File Weekly  Dtac Sent Dtac Subscriberprofile ( Weekly )
# AUTHOR       : Anon Y.
# CREATED DATE : 2021-01-25
# USAGE        : EXPORT_DTAC_SUBSCRIBERPROFILE.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
# Anon Y.  2021-03-15 : Add Header
# P_OB_DTAC_SUBSCRIBERPROFILE_D
# /gfs_landing1/dtac/Outbound_Process/EDW/Scripts/TD/Outbound/Export_DTAC_SUBSCRIBERPROFILE.sh
# ksh /gfs_landing1/dtac/Outbound_Process/EDW/Scripts/TD/Master_Export_Outbound.sh -pn P_OB_DTAC_SUBSCRIBERPROFILE_D -bd 20210331
#-- Get Variable Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

case ${TDENV} in
  '/PROD') CDRDB=PDIVRCDR ; CCBDB=PDIVRCCB ; TGTDB=PDUVREDW ; OLPDB=PDUVROLP; CLTDB=PDUVRCLT; TGTVDB=PDTVREDW;  CTLDB=PDLVMCTLFW;;
  '/SIT' ) CDRDB=STIVRCDR ; CCBDB=STIVRCCB ; TGTDB=STUVREDW ; OLPDB=STUVROLP; CLTDB=STUVRCLT; TGTVDB=STTVREDW;  CTLDB=STLVMCTLFW;;
  '/DEV' ) CDRDB=DEIVRCDR ; CCBDB=DEIVRCCB ; TGTDB=DEUVREDW ; OLPDB=DEUVROLP; CLTDB=DEUVRCLT; TGTVDB=DETVREDW;  CTLDB=DELVMCTLFW;;
esac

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
# ======================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/MD/CDR3PROVINCE                       #
# Export File Name: dtac_sent_dtac_subscriberprofile_YYYYMMDD_01.txt       #
# ======================================================================== #
SCRIPT=`echo "DROP TABLE IF EXISTS DTPVTT.VOL_SUBR1;
CREATE TABLE DTPVTT.VOL_SUBR1 AS(
    SELECT  SB.CUST_NUMB
            ,SB.SUBR_NUMB
    FROM DTPVTO.DWO_MD_UNIQSUB_3PROVINCES AS T1
    INNER JOIN DTPVTB.DWR_CCB_CS_SUBR_PCN SB
        ON T1.MSISDN = SB.SUBR_NUMB
    INNER JOIN DTPVTB.DWR_CCB_RD_CARD RD
        ON SB.CARD_NUMB = RD.CARD_NUMB
        AND T1.IMSI_NUM = RD.IMSI_NUMB
    WHERE T1.FILE_DATE = TRUNC(date'${BUSINESS_DATE}', 'MONTH') - INTERVAL '1' DAY
    GROUP BY 1,2 
)SEGMENTED BY HASH(CUST_NUMB,SUBR_NUMB) ALL NODES;

DROP TABLE IF EXISTS DTPVTT.VOL_SUBR2;
CREATE TABLE DTPVTT.VOL_SUBR2 AS (
SELECT B.ID_NUMB
         ,A.SUBR_NUMB
         ,TRIM(DTPVTB.SECUREACCESS('Unicode',B.FRST_NAME)) AS  FRST_NAME
         ,TRIM(DTPVTB.SECUREACCESS('Unicode',B.LAST_NAME)) AS LAST_NAME
         ,TRIM(B.TITL)   AS TITL
         ,DECODE(B.GNDR,'F','FEMALE','M','MALE','UNDEFINED') AS GNDR
         ,TRIM(C.OCCP_DESC)  AS OCCUPATION
         ,TRIM(DTPVTB.SECUREACCESS('Unicode',D.ADR1))||TRIM(DTPVTB.SECUREACCESS('Unicode',D.ADR2))||' '||TRIM(D.ADDR_POST_CODE) AS ID_ADDR
         ,TRIM(DTPVTB.SECUREACCESS('Unicode',E.ADR1))||TRIM(DTPVTB.SECUREACCESS('Unicode',E.ADR2))||' '||TRIM(E.ADDR_POST_CODE) AS BILL_ADDR
         --,TRIM(D.ADR1)||TRIM(D.ADR2)||' '||TRIM(D.AMPR_DESC)||' '||TRIM(D.PVNC_DESC)||' '||TRIM(D.POST_CODE)  AS ID_ADDR
         --,TRIM(E.ADR1)||TRIM(E.ADR2)||' '||TRIM(E.AMPR_DESC)||' '||TRIM(E.PVNC_DESC)||' '||TRIM(E.POST_CODE)  AS BILL_ADDR
         ,A.SWON_DTTM AS OPEN_DATE
         ,CASE A.TELP_TYPE WHEN 'P' THEN 'PREPAID'
                           WHEN 'T' THEN 'POSTPAID'
                           END AS TELP_TYPE
         --,DECODE(A.TELP_TYPE,'P','PREPAID','T','POSTPAID') AS  TELP_TYPE
         , PK.PACK_DESC   AS PKG_NM
         , PRT.PRTNR_NM    AS SIM_SHOP
         , PRT.PRTNR_COMP_NM  AS SIM_SHOP_OWNER
         , TRIM(AD.ADDR_LINE1)||' '||TRIM(AD.ADDR_LINE2)||' '||TRIM(AD.AMPHUR_NM)||' '||TRIM(AD.PROVINCE_NM)||' '||AD.POSTCODE  AS SIM_SHOP_ADDR
         ,A.CARD_NUMB 
FROM DTPVTT.VOL_SUBR1 AS T2
INNER JOIN DTPVTB.DWR_CCB_CS_SUBR_PCN A
    ON  T2.SUBR_NUMB = A.SUBR_NUMB
    AND T2.CUST_NUMB = A.CUST_NUMB
INNER JOIN DTPVTB.DWR_CCB_CS_CUST B 
    ON  A.CUST_NUMB = B.CUST_NUMB
INNER JOIN  DTPVTA.ODS_CCB_CS_OCCP C
    ON  B.OCCP_CODE = C.OCCP_CODE 
INNER JOIN DTPVTB.DWR_CCB_CS_CSAD D
    ON  T2.CUST_NUMB = D.CUST_NUMB
    AND D.ADDR_TYPE = '01'
INNER JOIN DTPVTB.DWR_CCB_CS_CSAD E
    ON  T2.CUST_NUMB = E.CUST_NUMB
    AND E.ADDR_TYPE = '02'
INNER JOIN DTPVTA.SBSCRPN_LOGIC  SL
    ON A.SUBR_NUMB = SL.MSISDN
    AND A.CUST_NUMB = SL.ACCT_ID
INNER JOIN DTPVTB.DWR_CCB_CS_SPKD_PCN SPKD
ON    A.CUST_NUMB = SPKD.CUST_NUMB
    AND   A.SUBR_NUMB =SPKD.SUBR_NUMB
    AND   SPKD.PACK_TYPE = '10'
    AND   COALESCE(SWON_DTTM,CURRENT_TIMESTAMP) BETWEEN SPKD.PACK_STRT_DTTM AND COALESCE(SPKD.PACK_END_DTTM, TIMESTAMP'9999-12-31 23:59:59') 
    AND    SPKD.EXPR_FLAG = '0'
INNER JOIN  DTPVTB.DWR_CCB_CS_PKPL_PCN  PK
    ON    SPKD.PACK_CODE = PK.PACK_CODE
LEFT OUTER JOIN DTPVTA.DAIL_SIM_SELL_OUT_SUBR   DMS
    ON    SL.CURR_SBSCRPN_ID = DMS.SBSCRPN_ID
LEFT OUTER JOIN DTPVTA.MAST_DMS_PRTNR_INFO PRT
    ON DMS.PRTNR_ID = PRT.PRTNR_ID  
LEFT OUTER JOIN DTPVTA.MAST_DMS_PRTNR_ADDR  AD
    ON DMS.PRTNR_ID = AD.PRTNR_ID  
    AND AD.ADDR_TYPE = 'SHOP ADDRESS'
)SEGMENTED BY HASH(SUBR_NUMB) ALL NODES;

"`

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
    return 9
fi

# ======================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/MD/CDR3PROVINCE                       #
# Export File Name: dtac_sent_dtac_subscriberprofile_YYYYMMDD_01.txt       #
# ======================================================================== #

ExpQry=`echo "
SELECT 'ID_NUMB'
       ||'|'||'SUBR_NUMB'
       ||'|'||'FRST_NAME'
       ||'|'||'LAST_NAME'
       ||'|'||'TITLE'
       ||'|'||'GNDR'
       ||'|'||'OCCUPATION'
       ||'|'||'ID_ADDR'
       ||'|'||'BILL_ADDR'
       ||'|'||'OPEN_DATE'
       ||'|'||'TELP_TYPE'
       ||'|'||'PKG_NM'
       ||'|'||'SIM_SHOP'
       ||'|'||'SIM_SHOP_OWNER'
       ||'|'||'SIM_SHOP_ADDR'
       ||'|'||'CARD_NUMB'
UNION ALL

SELECT
          (COALESCE(CAST(TRIM(DTPVTB.SECUREACCESS('AlphaNumeric',ID_NUMB)) AS VARCHAR (50)),'')
        ||'|'||COALESCE(CAST(TRIM(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB)) AS VARCHAR (50)),'')
        ||'|'||COALESCE(CAST(TRIM(FRST_NAME) AS VARCHAR (100)),'')
        ||'|'||COALESCE(CAST(TRIM(LAST_NAME) AS VARCHAR (100)),'')
        ||'|'||COALESCE(CAST(TRIM(TITL) AS VARCHAR (50)),'')
        ||'|'||COALESCE(CAST(TRIM(GNDR) AS VARCHAR (10)),'')
        ||'|'||COALESCE(CAST(TRIM(OCCUPATION) AS VARCHAR (50)),'')
        ||'|'||COALESCE(CAST(TRIM(ID_ADDR) AS VARCHAR (261)),'')
        ||'|'||COALESCE(CAST(TRIM(BILL_ADDR) AS VARCHAR (261)),'')
        ||'|'||COALESCE(CAST(OPEN_DATE AS VARCHAR (50)),'')
        ||'|'||COALESCE(CAST(TRIM(TELP_TYPE) AS VARCHAR (10)),'')
        ||'|'||COALESCE(CAST(TRIM(PKG_NM) AS VARCHAR (50)),'')
        ||'|'||COALESCE(CAST(TRIM(SIM_SHOP) AS VARCHAR (255)),'')
        ||'|'||COALESCE(CAST(TRIM(SIM_SHOP_OWNER) AS VARCHAR (255)),'')
        ||'|'||COALESCE(CAST(TRIM(SIM_SHOP_ADDR) AS VARCHAR (2115)),'')
        ||'|'||COALESCE(CAST(TRIM(CARD_NUMB) AS VARCHAR (20)),'')) AS TT
FROM DTPVTT.VOL_SUBR2 ;
"`

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

    #===========================================================#
    #              Generate Log File                            #
    #   Export Path Name: /${TDENV}/EDW/OUTPUT/MD/CDR3PROVINCE  #
    #===========================================================#
    #/PROD/EDW/OUTPUT/MD/CDR3PROVINCE/LOG/dtac_subprofile_02_20210518_01.log
    #/PROD/EDW/OUTPUT/MD/CDR3PROVINCE/dtac_sent_dtac_subprofile_02_20210518_01.log
    #CP_LOG_PATH=${TDENV}/EDW/OUTPUT/MD/CDR3PROVINCE
     CP_LOG_PATH=$(dirname ${EXPORT_FILE_NAME})/LOG/
     CP_LOG_NAME=dtac_sent_dtac_subprofile_02_`echo ${EXPORT_FILE_NAME} | cut -d '/' -f 7 | cut -d '_' -f 4`_01
     FILE_SIZE=`ls -l ${EXPORT_FILE_NAME}|awk '{print $5}'`
     echo "`echo ${EXPORT_FILE_NAME} | cut -d '/' -f 7`,${ACTIVITY_COUNT:-0},${FILE_SIZE:-0},$(date +'%Y%m%d')" > ${CP_LOG_PATH}/${CP_LOG_NAME}.log

     if [ $? -ne 0 ]
     then
       iecho "ERR: Generate log file ${CP_LOG_PATH}/${CP_LOG_NAME}.log failed" | tee -a ${LOGFILE}
       iecho "ERR: Export log file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
     fi

FullFileName="${EXPORT_FILE_NAME}"
ACTIVITY_COUNT=${TOTAL_ROWS}
set +x


