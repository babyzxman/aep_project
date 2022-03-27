#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : export file to landing zone for commission
# AUTHOR           : Kosin Y
# CREATED DATE     : 2021-04-28
##################################################################################################
# CHANGED REVISION
# 2021-06-22 : Change .sql To .sh and Convert encoding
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
# Export File Name: refill_Other_YYYYMMDD.csv                                        #
# ================================================================================== #

    ExpQry="
            --Header
            SELECT 
            'DTAC_ID'
            ,'RFLL_DT'
            ,'REFILL_TYPE'
			,'MAP_PRTNR_CHNL_TYPE'
			,'MAP_PRTNR_CHNL_SUB_TYPE'
			,'HOL_CHNL'
			,'PROD_SRC_CD'
			,'GW_PRTN_NM'
			,'DTR_CHNL'
			,'TRADE_CHNL_ID'
            ,'CHANNEL'
            ,'DIGITAL_CHANNEL'
            ,'CHNL_DESC'
            ,'PRTNR_CD'
            ,'PRTNR_NM'
            ,'RFLL_AMT'
            ,'RFLL_UNT'
            ,'USER'
            ;
            
            --DATA
            SELECT
                 COALESCE(TO_CHAR(NULL),'') AS DTAC_ID 
            	,COALESCE(TO_CHAR(A.RFLL_DT, 'YYYY-MM-DD')) AS RFLL_DT
            	,COALESCE(TO_CHAR(A.REFILL_TYPE),'') AS REFILL_TYPE
				,COALESCE(TO_CHAR(A.MAP_PRTNR_CHNL_TYPE),'') AS MAP_PRTNR_CHNL_TYPE
				,COALESCE(TO_CHAR(A.MAP_PRTNR_CHNL_SUB_TYPE),'') AS MAP_PRTNR_CHNL_SUB_TYPE
				,COALESCE(TO_CHAR(A.HOL_CHNL),'') AS HOL_CHNL
				,COALESCE(TO_CHAR(A.PROD_SRC_CD),'') AS PROD_SRC_CD
				,COALESCE(TO_CHAR(A.GW_PRTN_NM),'') AS GW_PRTN_NM
				,COALESCE(TO_CHAR(A.DTR_CHNL),'') AS DTR_CHNL
				,COALESCE(TO_CHAR(A.TRADE_CHNL_ID),'') AS TRADE_CHNL_ID
            	,COALESCE(TO_CHAR(A.CHANNEL),'') AS CHANNEL
            	,COALESCE(TO_CHAR(CASE  
            		WHEN A.CHANNEL = 'Retail Sales' THEN (CASE WHEN A.REFILL_TYPE = 'Cash Card' THEN 'CC@DTR' ELSE 'DOL@DTR' END)
                    WHEN A.CHANNEL = 'Branded' THEN 'Branded' 
                    WHEN A.CHANNEL = 'Modern Trade' THEN (CASE WHEN A.REFILL_TYPE = 'Cash Card' 
                                                                THEN (CASE WHEN (A.PRTNR_NM = ' 7-11' OR A.PRTNR_CD = '50002602') THEN 'CC@7-11' ELSE 'CC@MDT (non 7-11)' END) 
                                                                ELSE (CASE WHEN (A.PRTNR_NM = ' 7-11' OR A.PRTNR_CD = '50002602') THEN 'DOL@7-11' ELSE 'DOL@MDT (non 7-11)' END) 
                                                               END)
                         WHEN A.CHANNEL = 'Whole Sales' THEN 'Kiosk (Top-up box)'
                         WHEN A.CHANNEL = 'Key Account' THEN (CASE WHEN A.PRTNR_CD IN ('50002562', '50002710', '50003451') THEN 'CC@MDT (non 7-11)' ELSE 'Other' END)
                         WHEN A.CHANNEL = 'Financial Service' THEN (CASE WHEN A.TRADE_CHNL_ID = '1048' THEN 'Mobile App / Web' 
                                                                          WHEN A.PRTNR_NM = 'Omise' THEN 'Omise'  /* Omise */
                                                                          WHEN A.PRTNR_NM = 'KIOSK Cash' THEN 'Other'  /* Jeaw Kiosk */
                                                                          WHEN A.PRTNR_NM IS NULL OR A.PRTNR_NM = '?' THEN 'Other' 
                                                                          ELSE 'Bank' 
                                                                    END)    
                         WHEN A.PRTNR_CD = '68798' THEN 'CC@DTR'
                         WHEN A.ES_FLAG = 1 THEN 'PO2PP@ES'      
                    ELSE 'Other' END),'')  AS DIGITAL_CHANNEL
            	,CASE WHEN A.CHNL_DESC IS NULL THEN 'Other' ELSE COALESCE(TO_CHAR(CHNL_DESC ),'') END AS CHNL_DESC
            	,COALESCE(TO_CHAR(A.PRTNR_CD),'') AS PRTNR_CD
                ,COALESCE(TO_CHAR(A.PRTNR_NM ),'') AS PRTNR_NM
            	,COALESCE(TO_CHAR(CAST(SUM(A.RFLL_AMT) AS DECIMAL(20,4))),'') AS RFLL_AMT
            	,COALESCE(TO_CHAR(SUM(A.RFLL_UNT)),'') AS RFLL_UNT
            	,COALESCE(TO_CHAR(COUNT(DISTINCT A.SBSCRPN_ID)),'') AS USER
            FROM
            ( 
            	-- Cach Card --
            	SELECT
            		TO_CHAR(A.RFLL_DT ,'YYYYMM') AS MNTH_ID
            		,'Cash Card' AS REFILL_TYPE
            		,A.RFLL_DT
            		,A.SBSCRPN_ID
            		,CAST(CASE WHEN D.MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'Retail Sales'
            		           WHEN D.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND D.MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'Direct Sales'
            		           WHEN D.MAP_PRTNR_CHNL_TYPE = 'Branded' THEN 'Branded'
            		           WHEN D.MAP_PRTNR_CHNL_TYPE = 'Partner' AND D.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
            		           WHEN D.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND D.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'Key Account'
            		           WHEN D.MAP_PRTNR_CHNL_TYPE = 'Partner' AND D.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
            		           WHEN D.MAP_PRTNR_CHNL_TYPE = 'Partner' AND D.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'Whole Sales'
            		ELSE 'Other' END AS VARCHAR(30)) AS CHANNEL
            		,DTR_INFO.PRTNR_CD
            		,DTR_INFO.PRTNR_NM 
            		,0 AS ES_FLAG
            		,NULL AS TRADE_CHNL_ID 
            		,NULL AS CHNL_DESC
					,D.MAP_PRTNR_CHNL_TYPE
					,D.MAP_PRTNR_CHNL_SUB_TYPE
					,NULL AS HOL_CHNL
					,NULL AS PROD_SRC_CD
					,NULL AS GW_PRTN_NM
					,NULL AS DTR_CHNL 
            		,SUM(CAST(A.RFLL_SALE_AMT AS DEC(18,4))) AS RFLL_AMT
            		,SUM(A.RFLL_SALE_UNT) AS RFLL_UNT 
            	FROM ${OLPDB}.CLSTR_DAIL_PP_CSHCARD AS A 
            	LEFT JOIN ${OLPDB}.MAST_DMS_PRTNR_HRCY AS B
            		ON B.PRTNR_ID = A.RTR_ID  
            	LEFT JOIN ${OLPDB}.MAST_DMS_PRTNR_INFO  AS DTR_INFO 
            		ON DTR_INFO.PRTNR_ID = B.DTR_ID 
            	LEFT JOIN ${OLPDB}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS D
            		ON A.RTR_ID=D.PRTNR_ID  
            	WHERE  A.RFLL_DT = DATE '${BUSINESSDATE}'  
            	GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16
            
            	UNION ALL
            
            	-- Dtac Happy Online --
            	SELECT
            		TO_CHAR(A.RFLL_DT, 'YYYYMM') AS MNTH_ID
            		,'DOL' REFILL_TYPE
            		,A.RFLL_DT
            		,A.SBSCRPN_ID
            		,CAST(CASE WHEN D.HOL_CHNL IN ('Retail Sales','Direct Sales','Whole Sales','Key Account') 
            		    THEN D.HOL_CHNL
            		ELSE 'Other' END AS VARCHAR(30)) AS CHANNEL   
            		,C.DTR_CD AS PRTNR_CD 
            		,C.DTR_NM AS PRTNR_NM
            		,0 AS ES_FLAG
            		,NULL AS TRADE_CHNL_ID 
            		,NULL AS CHNL_DESC
					,NULL AS MAP_PRTNR_CHNL_TYPE
					,NULL AS MAP_PRTNR_CHNL_SUB_TYPE
					,D.HOL_CHNL
					,NULL AS PROD_SRC_CD
					,NULL AS GW_PRTN_NM
					,NULL AS DTR_CHNL 
            		,SUM(CAST(A.RFLL_HOL_SALE_AMT AS DECIMAL(18,4))) AS RFLL_AMT
            		,SUM(A.RFLL_HOL_SALE_UNT) AS RFLL_UNT 
            	FROM  ${OLPDB}.CLSTR_DAIL_PP_HOL  AS A
            	LEFT JOIN ${OLPDB}.MAST_RTR_PROF AS B
            		ON A.RTR_ID=B.RTR_ID
            	LEFT JOIN ${OLPDB}.MAST_DTR_PROF AS C
            		ON B.DTR_ID=C.DTR_ID
            	LEFT JOIN ${OLPDB}.ODS_DEF_MAPP_HOL_CHNL AS D
            		ON  C.DTR_CD=D.DTR_CD 
            	WHERE  A.RFLL_DT = DATE '${BUSINESSDATE}'  
            	GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16
            
            	UNION ALL
            
            	-- E-Channel --
            	SELECT
            		TO_CHAR(A.RFLL_DT ,'YYYYMM') AS MNTH_ID
            		,'E-Channel/Other' REFILL_TYPE
            		,A.RFLL_DT 
            		,A.SBSCRPN_ID
            		,CAST(CASE 
            		  WHEN COALESCE(( A.DTR_CHNL ),'#') = 'dtac Center' AND B.PROD_SRC_CD = '1707' THEN 'Branded'
            		  WHEN COALESCE(( A.DTR_CHNL ),'#') = 'Modern Trade' AND B.PROD_SRC_CD = '1707' THEN 'Modern Trade'
            		  WHEN COALESCE(( A.DTR_CHNL ),'#') = 'Other' AND B.PROD_SRC_CD = '1707' THEN 'Financial Service'
            		  WHEN COALESCE(( A.DTR_CHNL ),'#') = 'Whole Sales' AND B.PROD_SRC_CD = '1706' THEN 'Whole Sales'
            		  ELSE 'Other' END AS VARCHAR(30)) AS CHANNEL
            		,A.GW_PRTN_CD AS PRTNR_CD
            		,(CASE WHEN TRIM(A.GW_PRTN_NM) = '7-11' THEN ' 7-11' ELSE A.GW_PRTN_NM END) AS PRTNR_NM 
            		,(CASE WHEN (B.PROD_NM = 'Postpaid top up to prepaid' AND E.CHNL_NM = 'eService Indy Postpaid (ESPO)') THEN 1 ELSE 0 END) AS ES_FLAG
            		,A.TRADE_CHNL_ID
            		,E.CHNL_DESC
					,NULL AS MAP_PRTNR_CHNL_TYPE
					,NULL AS MAP_PRTNR_CHNL_SUB_TYPE
					,NULL AS HOL_CHNL
					,B.PROD_SRC_CD
					,A.GW_PRTN_NM
					,A.DTR_CHNL 
            		,SUM(CAST(A.RFLL_OTH_SALE_AMT AS DECIMAL(18,4))) AS RFLL_AMT
            		,SUM(A.RFLL_OTH_SALE_UNT) AS RFLL_UNT  
            	FROM  ${OLPDB}.CLSTR_DAIL_PP_OTH AS A
            	LEFT JOIN ${OLPDB}.USAG_SEVE_TYPE AS B
            		ON A.RFLL_PROD_ID=B.PROD_ID 
            	LEFT JOIN ${OLPDB}.CHNL AS E
            		ON A.TRADE_CHNL_ID = E.CHNL_ID
            	WHERE A.RFLL_DT = DATE '${BUSINESSDATE}'  
            	GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16
            ) AS A 
            GROUP BY  1,2,3,4,5,6,7,8,9,10,11,12,13,14,15 ;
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
