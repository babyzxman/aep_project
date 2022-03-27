#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_GA_REFILL_ACC_RELL_D.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: GA&Refill_by_Account_Pum_Bteq_RELL.txt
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


Output_path="/gfs_landing1/OUTPUT/USERDATA/SALEPREF"

rm -f ${LogTemp} ${FileTempA}



BD_MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
BD_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_DAY=`echo ${BUSINESS_DATE} | cut -c9-10`


#### EXPORT file register_yyyymmdd.txt #### 
FileName="GA&Refill_by_Account_Pum_Bteq_RFLL.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}GA&Refill_by_Account_Pum_Bteq_RFLL.log"

if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT="
CREATE LOCAL TEMPORARY TABLE TEMP_DATE ON COMMIT PRESERVE ROWS AS 
(
SELECT 
ADD_MONTHS(CURRENT_DATE -1 - (extract (day from current_date-1) -1),-1) AS A,
CURRENT_DATE -1 AS B
)SEGMENTED BY HASH(A)ALL NODES;

DROP TABLE IF EXISTS ${STGDB}.PTAB_RFLL_DETL;

CREATE TABLE ${STGDB}.PTAB_RFLL_DETL AS (
    SELECT
     CAST(TO_CHAR(A.RFLL_DT , 'YYYYMM') AS INT) AS MNTH_ID,  
    'Cash Card' REFILL_TYPE,
    A.RFLL_DT,
    COALESCE(C.ZONE_EN,'Unknown') AS ZONE_EN, 
	COALESCE(C.CLSTR_NM,'Unknown') AS CLSTR_NM,
    CAST(CASE WHEN D.MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'Retail Sales'
  			   WHEN D.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND D.MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'Direct Sales'
  			   WHEN D.MAP_PRTNR_CHNL_TYPE = 'Branded' THEN 'Branded'
  			   WHEN D.MAP_PRTNR_CHNL_TYPE = 'Partner' AND D.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
  			   WHEN D.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND D.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'Key Account'
  			   WHEN D.MAP_PRTNR_CHNL_TYPE = 'Partner' AND D.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
  			   WHEN D.MAP_PRTNR_CHNL_TYPE = 'Partner' AND D.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'Whole Sales'
    ELSE 'Other' END AS VARCHAR(30)) AS CHANNEL,
    DTR_INFO.PRTNR_CD,
    DTR_INFO.PRTNR_NM,
    CAST((CASE WHEN E.SPCL_TYPE_CD IN ('Y2', 'Y3', 'A57', 'S7', 'B30', 'B09', 'D21', 'D22', 'D23','A57','D45','D46','D75') THEN 'Myanmar'
                  WHEN E.SPCL_TYPE_CD IN ('S6', 'B37', 'B38', 'B31', 'B10', 'B75','D47','D48','D86') THEN 'Cambodia'
                  ELSE 'Other' END) AS VARCHAR(50)) SIM_SPCL_TYPE,
    0 AS ES_FLAG,  
    NULL AS TRADE_CHNL_ID,    
    SUM(A.RFLL_SALE_AMT) AS RFLL_AMT,
    SUM(A.RFLL_SALE_UNT) AS RFLL_UNT
    FROM ${DB_AGG}.CLSTR_DAIL_PP_CSHCARD AS A
    LEFT JOIN ${DB_AGG}.MAST_DMS_PRTNR_HRCY AS B
    ON B.PRTNR_ID = A.RTR_ID  
    LEFT JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO  AS DTR_INFO 
    ON DTR_INFO.PRTNR_ID = B.DTR_ID 
    LEFT JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO AS RTR_INFO
    ON RTR_INFO.PRTNR_ID = B.RTR_ID  
    LEFT JOIN ${DB_AGG}.CLSTR_MAST_POPP AS C
    ON A.AMPHUR_CD = C.AMPHUR_CD 
    AND A.PROVNC_CD = C.PROVINCE_CD 
    AND A.TMBN_CD = C.TUMBON_CD  
    AND C.ACCT_TYPE_CD = 0
    LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS D
    ON A.RTR_ID=D.PRTNR_ID
    LEFT JOIN ${DB_AGG}.CURR_SBSCRPN_PRP AS E
    ON E.SBSCRPN_ID = A .SBSCRPN_ID   
    WHERE  A.RFLL_DT BETWEEN (SELECT A FROM TEMP_DATE) AND (SELECT B FROM TEMP_DATE)
    GROUP BY 1,2,3,4,5,6,7,8,9,10,11

    UNION  
  
    SELECT
    CAST(TO_CHAR(A.RFLL_DT , 'YYYYMM') AS INT) AS MNTH_ID,  
    'DOL' REFILL_TYPE,
    A.RFLL_DT,
    COALESCE(E.ZONE_EN,'Unknown') AS ZONE_EN,   
	COALESCE(E.CLSTR_NM,'Unknown') AS CLSTR_NM,
    CAST(CASE WHEN D.HOL_CHNL IN ('Retail Sales','Direct Sales','Whole Sales','Key Account') 
        THEN D.HOL_CHNL
    ELSE 'Other' END AS VARCHAR(30)) AS CHANNEL,    
    C.DTR_CD,
    C.DTR_NM,  
    CAST((CASE WHEN F.SPCL_TYPE_CD IN ('Y2', 'Y3', 'A57', 'S7', 'B30', 'B09', 'D21', 'D22', 'D23','A57','D45','D46','D75') THEN 'Myanmar'
                  WHEN F.SPCL_TYPE_CD IN ('S6', 'B37', 'B38', 'B31', 'B10', 'B75','D47','D48','D86') THEN 'Cambodia'
                  ELSE 'Other' END) AS VARCHAR(50)) SIM_SPCL_TYPE,  
    0 AS ES_FLAG,
    NULL AS TRADE_CHNL_ID,  
    SUM(A.RFLL_HOL_SALE_AMT) AS RFLL_AMT,
    SUM(A.RFLL_HOL_SALE_UNT) AS RFLL_UNT
      
    FROM  ${DB_AGG}.CLSTR_DAIL_PP_HOL  AS A
    LEFT JOIN ${DB_AGG}.MAST_RTR_PROF AS B
    ON A.RTR_ID=B.RTR_ID
    LEFT JOIN ${DB_AGG}.MAST_DTR_PROF AS C
    ON B.DTR_ID=C.DTR_ID
    LEFT JOIN ${DB_AGG}.ODS_DEF_MAPP_HOL_CHNL AS D
    ON  C.DTR_CD=D.DTR_CD
    LEFT JOIN ${DB_AGG}.CLSTR_MAST_POPP AS E
    ON A.AMPHUR_CD=E.AMPHUR_CD 
    AND A.PROVNC_CD=E.PROVINCE_CD 
    AND A.TMBN_CD=E.TUMBON_CD  
    AND E.ACCT_TYPE_CD = 0
    LEFT JOIN ${DB_AGG}.CURR_SBSCRPN_PRP AS F
    ON F.SBSCRPN_ID = A.SBSCRPN_ID    
    WHERE  A.RFLL_DT BETWEEN (SELECT A FROM TEMP_DATE) AND (SELECT B FROM TEMP_DATE)
    GROUP BY 1,2,3,4,5,6,7,8,9,10,11
    
    UNION
    
    SELECT
      CAST(TO_CHAR(A.RFLL_DT , 'YYYYMM') AS INT) AS MNTH_ID,  
      'E-Channel	/Other' REFILL_TYPE,
      A.RFLL_DT,
      COALESCE(C.ZONE_EN,'Unknown') AS ZONE_EN, 
	  COALESCE(C.CLSTR_NM,'Unknown') AS CLSTR_NM,
      CAST(CASE 
    	  WHEN COALESCE(( A.DTR_CHNL ),'#') = 'dtac Center' AND B.PROD_SRC_CD = '1707' THEN 'Branded'
    	  WHEN COALESCE(( A.DTR_CHNL ),'#') = 'Modern Trade' AND B.PROD_SRC_CD = '1707' THEN 'Modern Trade'
    	  WHEN COALESCE(( A.DTR_CHNL ),'#') = 'Other' AND B.PROD_SRC_CD = '1707' THEN 'Financial Service'
    	  WHEN COALESCE(( A.DTR_CHNL ),'#') = 'Whole Sales' AND B.PROD_SRC_CD = '1706' THEN 'Whole Sales'
    	  ELSE 'Other' END AS VARCHAR(30)) AS CHANNEL,
      A.GW_PRTN_CD,
      (CASE WHEN TRIM(A.GW_PRTN_NM) = '7-11' THEN ' 7-11' ELSE A.GW_PRTN_NM END) GW_PRTN_NM,  
      CAST((CASE WHEN D.SPCL_TYPE_CD IN ('Y2', 'Y3', 'A57', 'S7', 'B30', 'B09', 'D21', 'D22', 'D23','A57','D45','D46','D75') THEN 'Myanmar'
    				WHEN D.SPCL_TYPE_CD IN ('S6', 'B37', 'B38', 'B31', 'B10', 'B75','D47','D48','D86') THEN 'Cambodia'
    				ELSE 'Other' END) AS VARCHAR(50)) SIM_SPCL_TYPE,
    (CASE WHEN (B.PROD_NM = 'Postpaid top up to prepaid' AND A.TRADE_CHNL_ID = 'ESPO') THEN 1 ELSE 0 END) AS ES_FLAG,
    A.TRADE_CHNL_ID,
    SUM(A.RFLL_OTH_SALE_AMT) AS RFLL_AMT,
    SUM(A.RFLL_OTH_SALE_UNT) AS RFLL_UNT
    FROM  ${DB_AGG}.CLSTR_DAIL_PP_OTH AS A
    LEFT JOIN ${DB_AGG}.DIM_PROD_USG_SRVC AS B
    ON A.RFLL_PROD_ID=B.PROD_ID
    LEFT JOIN ${DB_AGG}.CLSTR_MAST_POPP AS C
    ON A.AMPHUR_CD=C.AMPHUR_CD 
    AND A.PROVNC_CD=C.PROVINCE_CD 
    AND A.TMBN_CD=C.TUMBON_CD  
    AND C.ACCT_TYPE_CD = 0
    LEFT JOIN ${DB_AGG}.CURR_SBSCRPN_PRP AS D
    ON D.SBSCRPN_ID = A.SBSCRPN_ID    
       WHERE A.RFLL_DT BETWEEN (SELECT A FROM TEMP_DATE) AND (SELECT B FROM TEMP_DATE)
    GROUP BY 1,2,3,4,5,6,7,8,9,10,11
)SEGMENTED BY HASH(RFLL_DT)ALL NODES;


DROP TABLE IF EXISTS ${STGDB}.TEMP_GA_REFILL;

CREATE TABLE ${STGDB}.TEMP_GA_REFILL  AS (
	SELECT
	A.MNTH_ID
	, A.RFLL_DT
	, A.CHANNEL
	, A.PRTNR_CD
	, A.PRTNR_NM
	, A.REFILL_TYPE
	, A.ZONE_EN
	,( CASE  WHEN A.CHANNEL = 'Retail Sales' THEN (CASE WHEN A.REFILL_TYPE = 'Cash Card' THEN 'CC@DTR' ELSE 'DOL@DTR' END)
			 WHEN A.CHANNEL = 'Branded' THEN 'Branded' 
			 WHEN A.CHANNEL = 'Modern Trade' THEN (CASE WHEN A.REFILL_TYPE = 'Cash Card' 
													THEN (CASE WHEN (A.PRTNR_NM = ' 7-11' OR A.PRTNR_CD = '50002602') THEN 'CC@7-11' ELSE 'CC@MDT (non 7-11)' END) 
													ELSE (CASE WHEN (A.PRTNR_NM = ' 7-11' OR A.PRTNR_CD = '50002602') THEN 'DOL@7-11' ELSE 'DOL@MDT (non 7-11)' END) 
												   END)
			 WHEN A.CHANNEL = 'Whole Sales' THEN 'Kiosk (Top-up box)'
			 WHEN A.CHANNEL = 'Key Account' THEN (CASE WHEN A.PRTNR_CD IN ('50002562', '50002710', '50003451') THEN 'CC@MDT (non 7-11)' ELSE 'Other' END)
			 WHEN A.CHANNEL = 'Financial Service' THEN (CASE WHEN (A.TRADE_CHNL_ID = '1048') THEN 'Mobile App / Web' 
															  WHEN A.PRTNR_NM = 'Omise' THEN 'Omise'  
															  WHEN A.PRTNR_NM = 'KIOSK Cash' THEN 'Other'
															  WHEN A.PRTNR_NM IS NULL OR A.PRTNR_NM = '?' THEN 'Other' 
															  ELSE 'Bank' 
														END)	
			 WHEN A.PRTNR_CD = '68798' THEN 'CC@DTR'
			 WHEN A.ES_FLAG = 1 THEN 'PO2PP@ES' 	 
		ELSE 'Other' END 
	 ) DIGITAL_CHANNEL
	,CAST(A.SIM_SPCL_TYPE AS VARCHAR(50)) AS SIM_SPCL_TYPE
	,COALESCE(TRIM(A.CHANNEL),NULL)||COALESCE(TRIM(A.PRTNR_NM),NULL) AS KEY_NM
	,SUM(A.RFLL_AMT) AS RFLL_AMT
	,SUM(A.RFLL_UNT) AS RFLL_UNT
	FROM DTPVTT.PTAB_RFLL_DETL AS A
	GROUP BY  1,2,3,4,5,6,7,8,9,10
	)SEGMENTED BY HASH(RFLL_DT)ALL NODES;
	
"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "


--Header
SELECT 'MNTH_ID'
,'RFLL_DT'
,'CHANNEL'
,'PRTNR_CD'
,'PRTNR_NM'
,'REFILL_TYPE'
,'ZONE_EN'
,'DIGITAL_CHANNEL'
,'SIM_SPCL_TYPE'
,'KEY_NM'
,'RFLL_AMT'
,'RFLL_UNT'
;

--Data

SELECT COALESCE(CAST(A.MNTH_ID AS VARCHAR(255)),'')
	, COALESCE(CAST(A.RFLL_DT AS VARCHAR(255)),'')
	, COALESCE(CAST(A.CHANNEL AS VARCHAR(255)),'')
	, COALESCE(CAST(A.PRTNR_CD AS VARCHAR(255)),'')
	, COALESCE(CAST(A.PRTNR_NM AS VARCHAR(255)),'')
	, COALESCE(CAST(A.REFILL_TYPE AS VARCHAR(255)),'')
	, COALESCE(CAST(A.ZONE_EN AS VARCHAR(255)),'')
	, COALESCE(CAST(A.DIGITAL_CHANNEL AS VARCHAR(255)),'')
	, COALESCE(CAST(A.SIM_SPCL_TYPE AS VARCHAR(255)),'')
	, COALESCE(CAST(A.KEY_NM AS VARCHAR(255)),'')
	, COALESCE(CAST(A.RFLL_AMT AS VARCHAR(255)),'')
	, COALESCE(CAST(A.RFLL_UNT AS VARCHAR(255)),'')
	FROM ${STGDB}.TEMP_GA_REFILL AS A
	GROUP BY  1,2,3,4,5,6,7,8,9,10,11,12
	;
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
#iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"

if [ ${RETURN_CODE} -ne 0 ]
then
	 iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
	 iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
	 return 9;
 fi


if [ ${TOTAL_ROWS} -eq 0 ]
then
    iecho "Remark: There are no data in selection. ::" | tee -a ${LOGFILE}
#	return 4;
fi
