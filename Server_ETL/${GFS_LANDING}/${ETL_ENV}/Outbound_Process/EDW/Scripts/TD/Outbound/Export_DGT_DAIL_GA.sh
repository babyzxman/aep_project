#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : export file to landing zone for commission
# AUTHOR           : Kosin Y
# CREATED DATE     : 2021-04-28
##################################################################################################
# CHANGED REVISION
# 2021-07-07 : Change .sql To .sh and Convert encoding
##################################################################################################


#-- Get Varible Parameter --#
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

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc


# ================================================================================== #
# Export Path Name: /gfs_landing1/OUTPUT/DGT/                                        #
# Export File Name: GA_YYYYMMDD.csv                                                  #
# ================================================================================== #

    ExpQry="
            --Header
            SELECT 
            'DTAC_ID'
            ,'DAY_ID'
            ,'SBSCRPN_ID'
            ,'ACCT_TYPE'
            ,'ACCT_CLASS_CD'
            ,'CHNL'
            ,'SUB_CHNL'
            ,'SWON_BY'
            ,'TType'
            ,'PACK_CODE'
            ,'PACK_NAME'
            ,'SIM_SPCL_TYPE'
            ,'N_SUBR'
            ,'REVN_AMNT'
            ;
            
            -- GA Postpaid --
            SELECT 
            	COALESCE(TO_CHAR(null),'') AS DTAC_ID
            	,COALESCE(TO_CHAR(NTAD.DAY_ID,'YYYY-MM-DD'),'')
            	,COALESCE(TO_CHAR(NTAD.SBSCRPN_ID),'')
            	,COALESCE(TO_CHAR(CASE 
            		WHEN NTAD.ACCT_TYPE_CD = '1' THEN 'Postpaid' 
            		WHEN NTAD.ACCT_TYPE_CD = '0' THEN  'Prepaid' 
            		ELSE 'N/A'  
            	END),'') AS ACCT_TYPE
            	,COALESCE(TO_CHAR(NTAD.ACCT_CLASS_CD),'')
            	,COALESCE(TO_CHAR(CASE 
            		WHEN NTAD.CHNL IN ('OnlineMedia' , 'OnlineStore' , 'Online') THEN 'DIGITAL' ELSE 'OTHER' 
            	END),'') AS CHNL
            	,COALESCE(TO_CHAR(CASE WHEN NTAD.CHNL = 'Call center' THEN 'l) Call center'
            		      WHEN NTAD.CHNL = 'OnlineMedia' THEN 'm) OnlineMedia'
            		      WHEN NTAD.CHNL = 'OnlineStore' THEN 'n) OnlineStore'
            		      WHEN NTAD.CHNL = 'Online' THEN 'z) Online'
            		      WHEN NTAD.CHNL = 'SelfService' THEN 'o) SelfService'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'a) FOFO'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac hall' AND PTNR.MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'b) dtac Hall'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac center COCO' THEN 'c) COCO'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac express' THEN 'd) dtac Express'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Retail'  AND PTNR.MAP_RTR_SUB_TYPE = 'Blue shop' THEN 'e) Blue Shop'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac hall' AND PTNR.MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'f) Postpaid VAN'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'g) Key Account'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'g) Key Account'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade' 
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Telesales' THEN 'i) Telesale'
            		      WHEN NTAD.SGMT_CD = '3000' AND COALESCE(NTAD.CORP_M2M,'-1') = '0' THEN 'i) Telesale'
            		      WHEN NTAD.SGMT_CD = '1000' AND COALESCE(NTAD.CORP_M2M,'-1') = '0'  THEN 'j) Corp'
            		      WHEN NTAD.SGMT_CD IN ('1000', '3000') AND COALESCE(NTAD.CORP_M2M,'-1') = 1 THEN 'k) Corp M2M'
            		      ELSE 'p) Others' 
            		END),'') AS SUB_CHNL
            		,COALESCE(TO_CHAR(NTAD.SWON_BY),'')
            		,COALESCE(TO_CHAR(CASE WHEN NTAD.ACTVN = 1 THEN 'Newsim' 
            			  WHEN NTAD.PORT_IN = 1 THEN 'MNP'  
            		      WHEN NTAD.PP2PO= 1 THEN 'PP2PO' 
            			  ELSE '0' 
            		 End),'') AS TTYPE 
            		,COALESCE(TO_CHAR(COALESCE(CMP.PACK_CD, MP.PACK_CD)),'') AS PACK_CODE
            		,COALESCE(TO_CHAR(COALESCE(CMP.PACK_NM, MP.PACK_NM)),'') AS PACK_NAME
            		,COALESCE(TO_CHAR(PROF.SIM_SPCL_TYPE_CD),'') AS SIM_SPCL_TYPE 
            		,COALESCE(TO_CHAR(Count(*)),'') AS N_SUBR
            		,COALESCE(TO_CHAR(SUM(ZEROIFNULL(COALESCE(CMP.FEE_RATE, MP.FEE_RATE)))::DECIMAL(18,4)),'') AS REVN_AMNT
            FROM ${OLPDB}.CLSTR_DAIL_NET_ADD AS NTAD
            LEFT JOIN ${OLPDB}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS PTNR
                ON NTAD.RTR_ID = PTNR.PRTNR_ID
            LEFT JOIN ${OLPDB}.SBSCRPN_LOGIC AS SL
                ON NTAD.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
            LEFT JOIN ${OLPDB}.MAPP_PACK AS MP       
            	ON NTAD.OFFER_ID = MP.OFFER_ID
            LEFT JOIN ${OLPDB}.SNP_SBSCRPN_POP AS SPO
                ON NTAD.SBSCRPN_ID = SPO.SBSCRPN_ID
            	AND Cast(SPO.SWON_DT AS DATE) = NTAD.DAY_ID
            	AND SPO.DAY_ID = NTAD.DAY_ID
            	AND SPO.SBSCRPN_STAT_CD = 'A' 
            LEFT JOIN ${OLPDB}.MAPP_PACK AS CMP
            	ON SPO.CURR_PKG_ID = CMP.OFFER_ID
            LEFT JOIN ${OLPDB}.DIM_SUBR_PROFL AS PROF
            	ON NTAD.SBSCRPN_ID = PROF.CURR_SBSCRPN_ID
            WHERE 1=1
            AND NTAD.DAY_ID = DATE '${BUSINESSDATE}'
            --AND NTAD.DAY_ID BETWEEN (ADD_MONTHS(DATE '${BUSINESSDATE}', -1)+1) AND DATE '${BUSINESSDATE}'
            AND (NTAD.ACTVN> 0 OR NTAD.PORT_IN  > 0 OR NTAD.PP2PO > 0 )   
            AND NTAD.ACCT_TYPE_CD = '1' 
            GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12
            
            UNION ALL
            
            -- GA Pretpaid --
            SELECT 
            	COALESCE(TO_CHAR(null),'') AS DTAC_ID
            	,COALESCE(TO_CHAR(NTAD.DAY_ID,'YYYY-MM-DD'),'')
            	,COALESCE(TO_CHAR(NTAD.SBSCRPN_ID),'')
            	,COALESCE(TO_CHAR(CASE 
            		WHEN NTAD.ACCT_TYPE_CD = '1' THEN 'Postpaid' 
            		WHEN NTAD.ACCT_TYPE_CD = '0' THEN  'Prepaid' 
            		ELSE 'N/A'  
            	END),'') AS ACCT_TYPE
            	,COALESCE(TO_CHAR(NTAD.ACCT_CLASS_CD),'')
            	,COALESCE(TO_CHAR(CASE 
            		WHEN NTAD.CHNL IN ('OnlineMedia' , 'OnlineStore' , 'Online') THEN 'DIGITAL' ELSE 'OTHER' 
            	END),'') AS CHNL
            	,COALESCE(TO_CHAR(CASE WHEN NTAD.CHNL = 'Call center' THEN 'l) Call center'
            		      WHEN NTAD.CHNL = 'OnlineMedia' THEN 'm) OnlineMedia'
            		      WHEN NTAD.CHNL = 'OnlineStore' THEN 'n) OnlineStore'
            		      WHEN NTAD.CHNL = 'Online' THEN 'z) Online'
            		      WHEN NTAD.CHNL = 'SelfService' THEN 'o) SelfService'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'a) FOFO'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac hall' AND PTNR.MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'b) dtac Hall'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac center COCO' THEN 'c) COCO'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac express' THEN 'd) dtac Express'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Retail'  AND PTNR.MAP_RTR_SUB_TYPE = 'Blue shop' THEN 'e) Blue Shop'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac hall' AND PTNR.MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'f) Postpaid VAN'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'g) Key Account'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'g) Key Account'
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade' 
            		      WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Telesales' THEN 'i) Telesale'
            		      WHEN NTAD.SGMT_CD = '3000' AND COALESCE(NTAD.CORP_M2M,'-1') = '0' THEN 'i) Telesale'
            		      WHEN NTAD.SGMT_CD = '1000' AND COALESCE(NTAD.CORP_M2M,'-1') = '0'  THEN 'j) Corp'
            		      WHEN NTAD.SGMT_CD IN ('1000', '3000') AND COALESCE(NTAD.CORP_M2M,'-1') = 1 THEN 'k) Corp M2M'
            		      ELSE 'p) Others' 
            		END),'') AS SUB_CHNL
            		,COALESCE(TO_CHAR(NTAD.SWON_BY),'')
            		,COALESCE(TO_CHAR(CASE WHEN NTAD.ACTVN = 1 THEN 'Newsim' 
            			  WHEN NTAD.PORT_IN = 1 THEN 'MNP'  
            		      WHEN NTAD.PO2PP= 1 THEN 'PO2PP' 
            			  ELSE '0' 
            		 End),'') AS TTYPE 
            		,COALESCE(TO_CHAR(COALESCE(CMP.PACK_CD, MP.PACK_CD)),'') AS PACK_CODE
            		,COALESCE(TO_CHAR(COALESCE(CMP.PACK_NM, MP.PACK_NM)),'') AS PACK_NAME
            		,COALESCE(TO_CHAR(PROF.SIM_SPCL_TYPE_CD),'') AS SIM_SPCL_TYPE 
            		,COALESCE(TO_CHAR(Count(*)),'') AS N_SUBR
            		,COALESCE(TO_CHAR(SUM(ZEROIFNULL(REVN.REVN_AF_SHAR))::DECIMAL(18,4)),'') AS REVN_AMNT
            FROM ${OLPDB}.CLSTR_DAIL_NET_ADD AS NTAD
            LEFT JOIN ${OLPDB}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS PTNR
                ON NTAD.RTR_ID = PTNR.PRTNR_ID
            LEFT JOIN ${OLPDB}.SBSCRPN_LOGIC AS SL
                ON NTAD.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
            LEFT JOIN ${OLPDB}.MAPP_PACK AS MP       
            	ON NTAD.OFFER_ID = MP.OFFER_ID
            LEFT JOIN ${OLPDB}.SNP_SBSCRPN_PRP AS SPR
                ON NTAD.SBSCRPN_ID = SPR.SBSCRPN_ID
            	AND Cast(SPR.SWON_DT AS DATE) = NTAD.DAY_ID
            	AND SPR.DAY_ID = NTAD.DAY_ID
            	AND SPR.SBSCRPN_STAT_CD = 'A' 
            LEFT JOIN ${OLPDB}.MAPP_PACK AS CMP
            	ON SPR.CURR_PKG_ID = CMP.OFFER_ID
            LEFT JOIN ${OLPDB}.CLSTR_DAIL_SUBR_PP_REVN_TTL AS REVN
            	ON NTAD.SUBR_ID = REVN.SUBR_ID
            	AND REVN.DAY_ID = NTAD.DAY_ID
            LEFT JOIN ${OLPDB}.DIM_SUBR_PROFL AS PROF
            	ON NTAD.SBSCRPN_ID = PROF.CURR_SBSCRPN_ID
            WHERE 1=1
            AND NTAD.DAY_ID = DATE '${BUSINESSDATE}'
            --AND NTAD.DAY_ID BETWEEN (ADD_MONTHS(DATE '${BUSINESSDATE}', -1)+1) AND DATE '${BUSINESSDATE}'
            AND (NTAD.ACTVN> 0 OR NTAD.PORT_IN  > 0 OR NTAD.PO2PP > 0 )   
            AND NTAD.ACCT_TYPE_CD = '0' 
            GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12
            ;
    "

    # ======================================================== #
    # Call FastExport Mode for Export data from Teradata table #
    # ======================================================== #
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}.tmp" -lf "${LOG_FILE_EXPORT}"
 
    RETURN_CODE=$?
    TOTAL_ROWS=$(expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )

    if [ ${RETURN_CODE} -ne 0 ]
    then
      iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
      iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
      return 9
    fi

    # ======================================================== #
    # Convert character set to unicode #                       #
    # ======================================================== #

    ##for unicode supported version
    #SSH_HOSTNAME="10.94.9.26"   #NICKEL7
    SSH_HOSTNAME="nickel7"
    #SSH_HOSTNAME="10.89.88.205" #NICKEL17
    CURR_USR=$(ps -o user= -p $$ | awk '{print $1}')

    #scp  ${EXPORT_FILE_NAME}.tmp ${CURR_USR}@${SSH_HOSTNAME}:${PathName}
    xfile=$(file ${EXPORT_FILE_NAME}.tmp  | awk '{print $2}')
    iecho $xfile
    # Comment by G-Able disapble ssh remote command iconv to local iconver 2020-09-29
    # ssh ${CURR_USR}@${SSH_HOSTNAME} "iconv -f ISO885911 -t UTF16 ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}"
    #iconv -f ISO885911 -t UTF16 ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}

    iconv -f iso-8859-11 -sc -t utf-8 -sc ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}
    #iconv -f utf-8 -sc -t utf-16 ${EXPORT_FILE_NAME}.utf8 > ${EXPORT_FILE_NAME}
    if [ $? -ne 0 ]
    then
       iecho "ERR: Convert file ${EXPORT_FILE_NAME}.tmp to ${EXPORT_FILE_NAME} failed" | tee -a ${LOGFILE}
       rm -f ${EXPORT_FILE_NAME}.tmp
       #rm - ${EXPORT_FILE_NAME}.utf8
    else
       rm -f ${EXPORT_FILE_NAME}.tmp
       #rm - ${EXPORT_FILE_NAME}.utf8
       #echo "OMR_AnalyticData_POST_${YYYYMM}_${FILE_NO}.txt|${ACTIVITY_COUNT}" > ${EXPORT_CTRL_FILE_NAME}
    fi
ACTIVITY_COUNT=${TOTAL_ROWS}
