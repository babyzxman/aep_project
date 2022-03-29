/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_RFLL_BALTF_MNTH_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_RFLL_BALTF_MNTH.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Pui Wilai
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG_MN}.BS_RFLL_BALTF_MNTH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_MN}   =  DTPVTA_MN
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Apicharn.L            2020-10-08      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/ 

--STEP 1 CREATE TABLE--
CREATE TABLE IF NOT EXISTS ${DB_AGG_MN}.BS_RFLL_BALTF_MNTH
(
    ROOT_SBSCRPN_ID int,
    CURR_SBSCRPN_ID int,
    KEY_MNTH int NOT NULL,
    FULL_MNTH_FLG int,
    BALTF_TYPE int,
    BALTF_SBSCRPN_ID int,
    BALTF_MSISDN varchar(30),
    BALTF_CNT int,
    BALTF_AMT numeric(18,4),
    START_DATE date,
    END_DATE date,
    RECORD_DELETED_FLAG int,
    CTL_ID varchar(10),
    INS_PROCESS_NAME varchar(30),
    PROCESS_ID int,
    UPDATE_PROCESS_NAME varchar(30),
    UPDATE_PROCESS_ID int,
    START_TS timestamp(6),
    END_TS timestamp(6),
	BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0)
)
PARTITION BY (BS_RFLL_BALTF_MNTH.KEY_MNTH);

SELECT DROP_PARTITIONS ('${DB_AGG_MN}.BS_RFLL_BALTF_MNTH',${MONTH_ID},${MONTH_ID});


--STEP 2 INSERT DATA TO TABLE--

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
ROOT_SBSCRPN_ID,
 CURR_SBSCRPN_ID,
 KEY_MNTH,
 FULL_MNTH_FLG,
 BALTF_TYPE,
 BALTF_SBSCRPN_ID,
 BALTF_MSISDN,
 BALTF_CNT,
 BALTF_AMT,
 BUSINESS_DATE,
 START_DATE,
 END_DATE,
 RECORD_DELETED_FLAG,
 CTL_ID,
 INS_PROCESS_NAME,
 PROCESS_ID,
 UPDATE_PROCESS_NAME,
 UPDATE_PROCESS_ID
 )
 SELECT 
	 SL.SUBR_ID AS ROOT_SBSCRPN_ID
	,BCM.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID
	,BCM.KEY_MNTH AS KEY_MNTH
	,BCM.FULL_MNTH_FLG AS FULL_MNTH_FLG
	,FATD.TRNF_TYPE_CD::INTEGER AS BALTF_TYPE
	,SL_RCV.CURR_SBSCRPN_ID AS BALTF_SBSCRPN_ID
	,FATD.TRNFRRE_MSISDN AS BALTF_MSISDN
        ,SUM(FATD.NO_OF_TXN) AS BALTF_CNT
	,SUM(FATD.TRNF_AMT) AS TRANSF_MNTRY_AMT
	,'${MONTH_LDATE}' :: DATE AS BUSINESS_DATE
    ,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS START_DATE   
    ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS END_DATE
    ,0 AS RECORD_DELETED_FLAG
    ,0 AS CTL_ID     
    ,NULL AS INS_PROCESS_NAME
    ,NULL AS PROCESS_ID    
    ,NULL AS UPDATE_PROCESS_NAME
    ,NULL AS UPDATE_PROCESS_ID   
FROM ${DB_AGG_MN}.BS_CUST_MNTH AS BCM
	INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
		ON BCM.ROOT_SBSCRPN_ID = SL.SUBR_ID
	INNER JOIN ${DB_COMMON}.FINANCE_A_TRANSFER_DAILY AS FATD
		ON SL.CURR_SBSCRPN_ID = FATD.SBSCRPN_ID
	    AND FATD.USG_SRVC_TYPE_CD = '3914'
	    AND FATD.BUSINESS_DATE BETWEEN '${MONTH_FDATE}' AND '${MONTH_LDATE}'
	INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL_RCV
		ON FATD.MSISDN = SL_RCV.MSISDN
		AND '${MONTH_FDATE}' <= SL_RCV.SBSCRPN_END_DT AND '${MONTH_LDATE}'>= SL_RCV.SBSCRPN_START_DT
WHERE BCM.KEY_MNTH = ${MONTH_ID}
GROUP BY 1,2,3,4,5,6,7,10,11,12;
