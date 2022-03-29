/*#######################################################################
#  Script          :  Transform_OLAP_MINING_BS_RFLL_STAT_MNTH_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_RFLL_STAT_MNTH.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Pui Wilai
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG}.BS_RFLL_STAT_MNTH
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
CREATE TABLE IF NOT EXISTS ${DB_TRG}.BS_RFLL_STAT_MNTH
(
    ROOT_SBSCRPN_ID int,
    CURR_SBSCRPN_ID int,
    KEY_MNTH int NOT NULL,
    FULL_MNTH_FLG int,
    CE_CNT int,
    CE_BAL_AMT numeric(18,4),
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
PARTITION BY (BS_RFLL_STAT_MNTH.KEY_MNTH);

SELECT DROP_PARTITIONS ('${DB_COMMON}.BS_RFLL_STAT_MNTH',${MONTH_ID},${MONTH_ID});

--STEP 2 INSERT DATA TO TABLE--

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 ROOT_SBSCRPN_ID,
 CURR_SBSCRPN_ID,
 KEY_MNTH,
 FULL_MNTH_FLG,
 CE_CNT,
 CE_BAL_AMT,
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
	 SUBR.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
	,SUBR.CURR_SBSCRPN_ID_BS AS CURR_SBSCRPN_ID
	,SUBR.KEY_MNTH AS KEY_MNTH
	,SUBR.FULL_MNTH_FLG AS FULL_MNTH_FLG
	,COUNT(DISTINCT SUBR.CE_START_DT) AS CE_CNT
	,SUM(FABD.MAIN_POCKT_AMT + FABD.LOAN_POCKT_AMT) AS CE_BAL_AMT
        ,'${MONTH_LDATE}' :: DATE AS BUSINESS_DATE
        ,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS START_DATE   
        ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS END_DATE
       ,0 AS RECORD_DELETED_FLAG
       ,0 AS CTL_ID     
       ,NULL AS INS_PROCESS_NAME
       ,NULL AS PROCESS_ID    
       ,NULL AS UPDATE_PROCESS_NAME
       ,NULL AS UPDATE_PROCESS_ID   
FROM 
( SELECT 
	 SL.SUBR_ID AS ROOT_SBSCRPN_ID
	,BCM.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID_BS
	,SL.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID_SLO
	,BCM.KEY_MNTH AS KEY_MNTH
	,BCM.FULL_MNTH_FLG AS FULL_MNTH_FLG
	,SL.ACCT_ID AS ACCT_ID
	,DPSH.CE_START_DT AS CE_START_DT
FROM 
(SELECT  DPSH.SUBR_NUMB AS SUBR_NUMB 
	,CAST(DPSH.RCRD_STRT_DT AS DATE) AS CE_START_DT
	,DPSH.RCRD_STRT_DT AS CE_START_DTTM
FROM ${DB_BASE}.DWR_PREPAID_STATUS_HIST DPSH
WHERE DPSH.SBSCRPN_IN_STAT_CD = '4'
AND DPSH.RCRD_STRT_DT BETWEEN '${MONTH_FDATE}' AND '${MONTH_LDATE}'
GROUP BY 1,2,3
) AS DPSH
	INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
		ON DPSH.SUBR_NUMB = SL.MSISDN
		AND DPSH.CE_START_DTTM BETWEEN SL.SBSCRPN_START_DT AND SL.SBSCRPN_END_DT
	INNER JOIN ${DB_AGG_MN}.BS_CUST_MNTH AS BCM
		ON SL.SUBR_ID = BCM.ROOT_SBSCRPN_ID
WHERE BCM.KEY_MNTH = ${MONTH_ID}
GROUP BY 1, 2, 3, 4, 5, 6, 7
) AS SUBR
	INNER JOIN ${DB_COMMON}.FINANCE_A_BALANCE_DAILY AS FABD
		ON SUBR.ACCT_ID = FABD.ACCT_ID
		AND BAL_TYPE_DESC = 'Balance'
		AND FABD.BUSINESS_DATE BETWEEN '${MONTH_FDATE}' AND '${MONTH_LDATE}'
WHERE FABD.BUSINESS_DATE = SUBR.CE_START_DT
GROUP BY 1, 2, 3, 4;
