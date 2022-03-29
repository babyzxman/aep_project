##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : Deliverables: Weekly process (period 7 days and send file in every Monday), 1 zip file (no need to separate in region)
# AUTHOR           : Nattapong P.
# CREATED DATE     : 2016-03-02
##################################################################################################
# CHANGED REVISION
# 2017-04-26 : Thanapol P. : Q100160 New Dims Extend data length from 100 to 255 of DEVICE_MODEL.
##################################################################################################
# ${CLTVRDB}  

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



# ======================================================================== #
# Query for get data from database							      										 #
# ======================================================================== #

SCRIPT="
CREATE LOCAL TEMP TABLE VOL_1W_SUBR_LOCN ON COMMIT PRESERVE ROWS  AS 
(
    SELECT A.SUBR_ID
        ,F.MSISDN
        ,F.CURR_SBSCRPN_ID AS SBSCRPN_ID
        ,F.ACCT_ID
        ,F.IMEI_RNG
        ,F.COMP_CD
        ,G.FIRST_SWTCH_ON_DT
        ,A.CURR_SBSCRPN_ID
        ,COALESCE(J1.SBSCRPN_FIRST_NM,J2.SBSCRPN_FIRST_NM,H.CUST_FIRST_NM) AS CUST_FIRST_NM
        ,COALESCE(J1.SBSCRPN_LAST_NM,J2.SBSCRPN_LAST_NM,H.CUST_LAST_NM) AS CUST_LAST_NM
        ,A.ACCT_TYPE
        ,G.GNDR
        ,COALESCE(H.CUST_BIRTH_DT,G.DOB) AS DOB
        ,B.CLSTR_CD
        ,B.CLSTR_NM
        ,B.ZONE_EN
        ,B.PROVINCE_EN
        ,B.PROVINCE_TH
        ,B.AMPHUR_EN
        ,B.AMPHUR_TH
        ,B.TUMBON_EN
        ,B.TUMBON_TH
		,F.ACCT_CLASS_CD
		
        FROM ${OLPDB}.SNP_DAIL_SUBR_LOCN AS A
		
        INNER JOIN  ${TGTVDB}.ODS_DEF_CLSTR_MAST_POPP AS B
					
        ON  (CASE WHEN A.ACCT_TYPE = 'Prepaid' THEN A.L1W_TMBN_CD   ELSE A.L4W_TMBN_CD   END) = B.TUMBON_CD
        AND (CASE WHEN A.ACCT_TYPE = 'Prepaid' THEN A.L1W_AMPHUR_CD ELSE A.L4W_AMPHUR_CD END) = B.AMPHUR_CD
        AND (CASE WHEN A.ACCT_TYPE = 'Prepaid' THEN A.L1W_PROVNC_CD ELSE A.L4W_PROVNC_CD END) = B.PROVINCE_CD
        AND (CASE WHEN A.ACCT_TYPE = 'Prepaid' THEN A.L1W_TMBN_CD   ELSE A.L4W_TMBN_CD   END) > 0
		AND (CASE WHEN A.ACCT_TYPE = 'Prepaid' THEN 0 ELSE 1 END) = B.ACCT_TYPE_CD
       
        INNER JOIN ${OLPDB}.SNP_DAIL_SUBR_PROFL AS  F
        ON F.SUBR_ID = A.SUBR_ID

        INNER JOIN ${OLPDB}.DIM_SUBR_PROFL AS G
        ON G.SUBR_ID = A.SUBR_ID
                
        INNER JOIN ${TODSDB}.SNP_CUSTOMER AS H
        ON F.PARTY_ID = H.PARTY_ID
                
        LEFT OUTER JOIN ${TODSDB}.SNP_SBSCRPN_POP AS J1
        ON F.CURR_SBSCRPN_ID = J1.SBSCRPN_ID
        AND F.ACCT_TYPE_CD = 1
        AND J1.SBSCRPN_STAT_CD = 'A' 
        AND J1.DAY_ID = DATE'${BUSINESS_DATE_W2}'  - 1
        
        LEFT OUTER JOIN ${TODSDB}.SNP_SBSCRPN_PRP AS J2
        ON F.CURR_SBSCRPN_ID = J2.SBSCRPN_ID
        AND F.ACCT_TYPE_CD = 0
        AND J2.SBSCRPN_STAT_CD = 'A' 
        AND J2.DAY_ID = DATE'${BUSINESS_DATE_W2}'  - 1
        
        LEFT OUTER JOIN ${OLPDB}.DIM_OFFER AS K
        ON F.CURR_OFFER_ID = K.OFFER_ID
        AND UPPER(K.PKG_TYPE)  LIKE '%SWEETHEART%'
        
        WHERE A.DT = DATE'${BUSINESS_DATE_W2}' - 1
        AND F.DT = DATE'${BUSINESS_DATE_W2}'  - 1
		AND  H.DAY_ID = DATE'${BUSINESS_DATE_W2}'  - 1
        AND F.ACTV_TELENOR_FLG = 'Y'
        AND F.SBSCRPN_CLASS_CD = 'N' /*Normal Subscription */
        AND F.CCB_STAT_CD = 'A'
        AND K.OFFER_ID IS NULL /* Excluded SweetHeart */
		AND B.REC_END_DT = TIMESTAMP'9999-12-31 23:59:59'
		
)  
;
 

-- .IF ERRORCODE <> 0 THEN .QUIT 8;

CREATE LOCAL TEMP TABLE VOL_PO_REVN ON COMMIT PRESERVE ROWS  AS  
(
    SELECT  A.SUBR_ID  
            ,SUM(CASE WHEN B.INV_TYPE_CD =  '0'  THEN CAST((ZEROIFNULL(B.TOTL_BILL_AMT) - ZEROIFNULL(B.TOTL_TAX_AMT) - ZEROIFNULL(B.POP_TO_PRE_AMT)) AS DECIMAL(18,2)) ELSE 0.0000 END)  
            + SUM(CASE WHEN B.INV_TYPE_CD =  '1' THEN CAST((ZEROIFNULL(B.TOTL_BILL_AMT) - ZEROIFNULL(B.TOTL_TAX_AMT)) AS DECIMAL(18,2)) ELSE 0.0000 END ) AS REVN_AMNT
    FROM VOL_1W_SUBR_LOCN AS A
    INNER JOIN ${OLPDB}.FCT_MNTH_BILL AS B
    ON A.SUBR_ID = B.SUBR_ID
    WHERE B.MNTH_ID = ( SELECT MAX(MNTH_ID) FROM ${OLPDB}.FCT_MNTH_BILL )
    GROUP BY 1
)  
;
 

-- .IF ERRORCODE <> 0 THEN .QUIT 8;

CREATE LOCAL TEMP TABLE VOL_PP_USG_REVN ON COMMIT PRESERVE ROWS  AS  
(
    SELECT  A.SUBR_ID   
    ,SUM(CASE WHEN B.USG_TYPE <> 'Bonus usage' THEN B.USG_REV ELSE 0 END) AS REVN_AMNT
    ,SUM(CASE WHEN C.CALL_TYPE_GRP = 'Voice' AND C.CALL_NATION = 'Domestic' THEN B.SUM_OF_MOU ELSE 0 END) AS MOU
    ,SUM(CASE WHEN C.CALL_TYPE_GRP = 'DATA' AND C.CALL_NATION = 'Domestic' THEN B.SUM_OF_ACTL_VOL ELSE 0 END)/(1024.00*1024.00) AS DATA_MB
	FROM VOL_1W_SUBR_LOCN AS A
    INNER JOIN ${OLPDB}.FCT_USG_DAIL AS B
    ON A.SUBR_ID = B.SUBR_ID
    INNER JOIN ${TGTVDB}.DIM_CALL_TYPE AS C
    ON C.USG_SRVC_PROD_ID = B.USG_SRVC_PROD_ID
    
    WHERE B.DT BETWEEN CAST(TO_CHAR(DATE'${BUSINESS_DATE_W1}'-1,'YYYY-MM')||'-01' AS DATE) 
                  AND  CASE WHEN DATE'${BUSINESS_DATE_W2}'-1 <= ADD_MONTHS((TO_CHAR(DATE'${BUSINESS_DATE_W1}'-1 ,'YYYY-MM')||'-01')::DATE, 1)-1 
                            THEN DATE'${BUSINESS_DATE_W2}'-1 
                            ELSE ADD_MONTHS((TO_CHAR(DATE'${BUSINESS_DATE_W1}'-1 ,'YYYY-MM')||'-01')::DATE, 1)-1 END
    AND B.SRC =  'CDR'
    GROUP BY 1
)  
;
 

-- .IF ERRORCODE <> 0 THEN .QUIT 8;

CREATE LOCAL TEMP TABLE VOL_PP_FEE_REVN ON COMMIT PRESERVE ROWS  AS  
(
   SELECT  A.SUBR_ID   
    ,SUM(C.REVN_AMNT) AS REVN_AMNT
	FROM VOL_1W_SUBR_LOCN AS A
    INNER JOIN ${OLPDB}.SBSCRPN_LOGIC AS B
    ON A.SUBR_ID = B.SUBR_ID 
    INNER JOIN ${TGTVDB}.DAIL_VAS_REG AS C
    ON C.SBSCRPN_ID = B.CURR_SBSCRPN_ID    
    WHERE C.EVENT_START_DT BETWEEN  CAST(TO_CHAR(DATE'${BUSINESS_DATE_W1}'-1,'YYYY-MM')||'-01' AS DATE) 
                               AND CASE WHEN DATE'${BUSINESS_DATE_W2}'-1 <= ADD_MONTHS((TO_CHAR(DATE'${BUSINESS_DATE_W1}'-1 ,'YYYY-MM')||'-01')::DATE, 1)-1 
                                        THEN DATE'${BUSINESS_DATE_W2}'-1 
                                        ELSE ADD_MONTHS((TO_CHAR(DATE'${BUSINESS_DATE_W1}'-1 ,'YYYY-MM')||'-01')::DATE, 1)-1 END
    AND C.REVN_AMNT > 0
    AND C.EVENT_STAT_TYPE_NM = 'S'
    GROUP BY 1
)  
;
 

-- .IF ERRORCODE <> 0 THEN .QUIT 8;

-- .SET ERRORLEVEL 3807 SEVERITY 0;
DROP TABLE IF EXISTS  ${STGDB}.TGT_NPS_SENT_OUT;
-- .SET ERRORLEVEL 3807 SEVERITY 8;

CREATE TABLE ${STGDB}.TGT_NPS_SENT_OUT 
      
      
      
      
     (
      SUBR_ID INTEGER,
      MSISDN VARCHAR(15)  ,
      GENDER CHAR(1)  ,
      FIRST_NAME VARCHAR(500)  ,
      SURNAME VARCHAR(500)  ,
      BIRTHDAY DATE,
      SUBR_TYPE VARCHAR(20)  ,
      MOU INTEGER,
      DATA_MB DECIMAL(15,4),
      ZONE_NAME VARCHAR(50)  ,
      CLUSTER_NAME VARCHAR(50)  ,
      PROVINCE_NAME_EN VARCHAR(50)  ,
      AMPHUR_NAME_EN VARCHAR(50)  ,
      TUMBON_NAME_EN VARCHAR(50)  ,
      ARPU DECIMAL(18,6),
      FIRST_SWTCH_ON_DT TIMESTAMP(6),
      DEVICE_TYPE VARCHAR(50)  ,
      DEVICE_BRAND VARCHAR(50)  ,
      DEVICE_MODEL VARCHAR(255)  ,
      SUPPORT_3G VARCHAR(1)  ,
      SUPPORT_4G VARCHAR(1)  ,
      SUPPORT_3G_850 VARCHAR(1)  ,
      SUPPORT_3G_2100 VARCHAR(1)  ,
      SUPPORT_4G_1800 VARCHAR(1)  ,
      SUPPORT_4G_2100 VARCHAR(1)  ,
      ACCT_CLASS_CD CHAR(1)  )
;

-- .IF ERRORCODE <> 0 THEN .QUIT 8;

INSERT INTO ${STGDB}.TGT_NPS_SENT_OUT
SELECT  A.SUBR_ID
    ,A.MSISDN
    ,A.GNDR AS GENDER
    ,A.CUST_FIRST_NM AS FIRST_NAME
    ,A.CUST_LAST_NM AS SURNAME
    ,A.DOB AS BIRTHDAY
    ,A.ACCT_TYPE AS SUBR_TYPE
    ,COALESCE(R1.MOU,0) AS MOU
    ,COALESCE(R1.DATA_MB,0) AS DATA_MB
    ,A.ZONE_EN AS ZONE_NAME
    ,A.CLSTR_NM AS CLUSTER_NAME
    ,A.PROVINCE_EN AS PROVINCE_NAME_EN
    ,A.AMPHUR_EN AS AMPHUR_NAME_EN
    ,A.TUMBON_EN AS TUMBON_NAME_EN
    ,COALESCE(R3.REVN_AMNT,0) + COALESCE(R2.REVN_AMNT,0) + COALESCE(R1.REVN_AMNT,0) AS ARPU
    ,A.FIRST_SWTCH_ON_DT AS FIRST_SWTCH_ON_DT
    ,C.DVC_TYPE AS DEVICE_TYPE
    ,C.DVC_BRAND AS DEVICE_BRAND
    ,C.DVC_MODEL AS DEVICE_MODEL
    ,CASE WHEN C.DVC_3G_850_CAPABLE = 'Yes'  OR C.DVC_3G_2100_CAPABLE = 'Yes' THEN 'Y' ELSE 'N' END AS SUPPORT_3G
    ,CASE WHEN C.DVC_4G_2100_CAPABLE = 'Yes' OR C.DVC_4G_1800_CAPABLE = 'Yes' THEN 'Y' ELSE 'N' END AS SUPPORT_4G
    ,CASE WHEN C.DVC_3G_850_CAPABLE = 'Yes' THEN 'Y' ELSE 'N' END AS SUPPORT_3G_850  
    ,CASE WHEN C.DVC_3G_2100_CAPABLE = 'Yes' THEN 'Y' ELSE 'N' END AS SUPPORT_3G_2100
	,CASE WHEN C.DVC_4G_1800_CAPABLE = 'Yes' THEN 'Y' ELSE 'N' END AS SUPPORT_4G_1800  
    ,CASE WHEN C.DVC_4G_2100_CAPABLE = 'Yes' THEN 'Y' ELSE 'N' END AS SUPPORT_4G_2100
	,A.ACCT_CLASS_CD AS ACCT_CLASS_CD
	FROM VOL_1W_SUBR_LOCN AS A

    LEFT OUTER JOIN ${OLPDB}.DIM_DVC AS C
    ON A.IMEI_RNG = C.IMEI_RNG
    
    LEFT OUTER JOIN VOL_PP_USG_REVN AS R1
    ON R1.SUBR_ID = A.SUBR_ID
    AND  A.ACCT_TYPE = 'Prepaid'
    
    LEFT OUTER JOIN VOL_PP_FEE_REVN AS R2
    ON R2.SUBR_ID = A.SUBR_ID
    AND  A.ACCT_TYPE = 'Prepaid'
    
    LEFT OUTER JOIN VOL_PO_REVN AS R3
    ON R3.SUBR_ID = A.SUBR_ID
    AND  A.ACCT_TYPE = 'Postpaid' 
;
"

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi



# ================================================================================== #
# Export Path Name: /DEV/EDW/OUTPUT/OUTBOUND/NPS/YYYYMMDD                                     #
# Export File Name: NPSCustProfile_yyyymmdd.txt.gz                            #
# ================================================================================== #


ExpQryLOG1="SELECT TO_CHAR('${BUSINESS_DATE_W2}'::DATE,'YYYYMMDD') -- FROM DBC.TABLES WHERE DATABASENAME='DBC' AND TABLENAME='TABLES';"
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQryLOG1}" -ef "${LOG_FILE_EXPORT}.date" -lf "${LOG_FILE_EXPORT}"
RETURN_CODE=$?

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

#EDIT BY G-ABLE TEAM
# FullPathName=${PathName}`cat ${LOG_FILE_EXPORT}.date`/
FullPathName=${PathName}`tail -1 ${LOG_FILE_EXPORT}`/
# FILE_NAME=NPSCustProfile_`cat ${LOG_FILE_EXPORT}.date`.txt
FILE_NAME=NPSCustProfile_`tail -1 ${LOG_FILE_EXPORT}`.txt
EXPORT_FILE_NAME=${FullPathName}${FILE_NAME}
FullFileName=${EXPORT_FILE_NAME}

mkdir ${FullPathName}  > /dev/null  2>&1

ExpQry="
 SELECT COALESCE (CAST(DTPVTB.SECUREACCESS('AlphaNumeric',A.MSISDN) AS VARCHAR(255)) , '') ||'|'||
             COALESCE (CAST(A.GENDER AS VARCHAR(255)) , '') ||'|'||
             COALESCE (CAST(A.FIRST_NAME AS VARCHAR(255)), '') ||'|'||
             COALESCE (CAST(A.SURNAME AS VARCHAR(255)), '') ||'|'||
             COALESCE(TO_CHAR(A.BIRTHDAY::DATE,'YYYY-MM-DD'), '') ||'|'||
			 COALESCE (CAST(A.SUBR_TYPE AS VARCHAR(255)) , '') ||'|'||
             TRIM(COALESCE(TO_CHAR(A.MOU::DECIMAL(18,0),'FM9999999999999999' ),'')) ||'|'||
			 TRIM(COALESCE(TO_CHAR(A.DATA_MB::DECIMAL(18,2),'FM9999999999999999.99' ),'')) ||'|'||
             COALESCE (CAST(A.ZONE_NAME AS VARCHAR(255)) , '') ||'|'||
             COALESCE (CAST(A.CLUSTER_NAME AS VARCHAR(255)) , '') ||'|'||
             COALESCE (CAST(A.PROVINCE_NAME_EN AS VARCHAR(255)) , '') ||'|'||
             COALESCE (CAST(A.AMPHUR_NAME_EN AS VARCHAR(255)) , '') ||'|'||
             COALESCE (CAST(A.TUMBON_NAME_EN AS VARCHAR(255)) , '') ||'|'||
			 TRIM(COALESCE(TO_CHAR(A.ARPU::DECIMAL(18,2),'FM9999999999999999.99' ),'')) ||'|'||
              COALESCE(TO_CHAR(A.FIRST_SWTCH_ON_DT::DATE,'YYYY-MM-DD'), '') ||'|'||
              COALESCE (CAST(A.DEVICE_TYPE AS VARCHAR(255)) , '')  ||'|'||
              COALESCE (CAST(A.DEVICE_BRAND AS VARCHAR(255)) , '')  ||'|'||
             COALESCE (CAST(REPLACE(A.DEVICE_MODEL,'|',';') AS VARCHAR(255)) , '') ||'|'||
             COALESCE (CAST(A.SUPPORT_3G AS VARCHAR(255)) , '') ||'|'||
             COALESCE (CAST(A.SUPPORT_4G AS VARCHAR(255)) , '') ||'|'||
             COALESCE (CAST(A.SUPPORT_3G_850 AS VARCHAR(255)) , '') ||'|'||
             COALESCE (CAST(A.SUPPORT_3G_2100 AS VARCHAR(255)) , '') ||'|'||
             COALESCE (CAST(A.SUPPORT_4G_1800 AS VARCHAR(255)) , '') ||'|'||
             COALESCE (CAST(A.SUPPORT_4G_2100 AS VARCHAR(255)) , '') ||'|'||
             COALESCE (CAST(A.ACCT_CLASS_CD AS VARCHAR(255)) , '')
 FROM ${STGDB}.TGT_NPS_SENT_OUT AS A 
 ;
"

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"
RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}
if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
else
  iecho "INF: Duplicate file and compress  (gzip ${FullFileName})"
  gzip -c ${FullFileName} > ${FullFileName}.gz
fi

OutFilePath=${FullPathName}
OutFileName=${FILE_NAME}
