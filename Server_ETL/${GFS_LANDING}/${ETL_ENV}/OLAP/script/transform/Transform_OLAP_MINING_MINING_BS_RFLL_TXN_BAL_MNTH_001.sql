/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_RFLL_TXN_BAL_MNTH_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_RFLL_TXN_BAL_MNTH.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Pui Wilai
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG_MN}.BS_RFLL_TXN_BAL_MNTH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Apicharn.L            2020-10-08      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/ 

--STEP 1 CREATE TABLE--
CREATE TABLE IF NOT EXISTS ${DB_AGG_MN}.BS_RFLL_TXN_BAL_MNTH
(
     ROOT_SBSCRPN_ID int,
    CURR_SBSCRPN_ID int,
    KEY_MNTH int NOT NULL,
    FULL_MNTH_FLG int,
    RFLL_AMT numeric(18,4),
    DEBT_AMT numeric(18,4),
    REMAIN_BAL_AF_RFLL_AMT numeric(18,4),
    REMAIN_BAL_BF_RFLL_AMT numeric(18,4),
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
PARTITION BY (BS_RFLL_TXN_BAL_MNTH);

SELECT DROP_PARTITIONS ('${DB_AGG_MN}.BS_RFLL_TXN_BAL_MNTH',${MONTH_ID},${MONTH_ID});

--STEP 2 INSERT DATA TO TABLE--

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 ROOT_SBSCRPN_ID
,CURR_SBSCRPN_ID
,KEY_MNTH
,FULL_MNTH_FLG
,RFLL_AMT
,DEBT_AMT
,REMAIN_BAL_AF_RFLL_AMT
,REMAIN_BAL_BF_RFLL_AMT
,BUSINESS_DATE
,START_DATE
,END_DATE
,RECORD_DELETED_FLAG
,CTL_ID
,INS_PROCESS_NAME
,PROCESS_ID
,UPDATE_PROCESS_NAME
,UPDATE_PROCESS_ID
 )
SELECT 
ROOT_SBSCRPN_ID
,CURR_SBSCRPN_ID 
,KEY_MNTH
,FULL_MNTH_FLG
,RFLL_AMT
,DEBT_AMT
,REMAIN_BAL_AF_RFLL_AMT
,(COALESCE(REMAIN_BAL_AF_RFLL_AMT, 0)) - (RFLL_AMT - DEBT_AMT) AS REMAIN_BAL_BF_RFLL_AMT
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
(
SELECT
	 SL.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
        ,SL.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID
        ,SL.KEY_MNTH AS KEY_MNTH
        ,SL.FULL_MNTH_FLG AS FULL_MNTH_FLG
        ,SUM(RECHRG_AMNT) AS RFLL_AMT
	,SUM(DEBT_AMNT) AS DEBT_AMT
	,SUM(CASE WHEN RN = 1 THEN BAL_AF_AMT ELSE 0 END) AS REMAIN_BAL_AF_RFLL_AMT
FROM ${DB_AGG_MN}.BS_CUST_MNTH SL
INNER JOIN
(SELECT SBSCRPN_ID ,
RECHRG_DT ,
RECHRG_AMNT,
DEBT_AMNT,
BAL_AF_AMT ,
ROW_NUMBER() OVER (PARTITION BY SBSCRPN_ID,RECHRG_DT ORDER BY BAL_AF_AMT DESC ) AS RN
FROM 
(
SELECT 
    SBSCRPN_ID
    ,RECHRG_DT
    ,FEE_TYPE_ID
	,SUM(CASE WHEN FEE_TYPE_ID = '1' THEN ZEROIFNULL(RECHRG_AMT) ELSE 0 END) AS RECHRG_AMNT
	,SUM(CASE WHEN FEE_TYPE_ID = '0' THEN ZEROIFNULL(RECHRG_AMT) ELSE 0 END) AS DEBT_AMNT
	,SUM(BAL_AFT_AMT) AS BAL_AF_AMT
FROM ${DB_COMMON}.REFILL_A_RECHARGE_POCKET_DAILY  
WHERE USG_SRVC_TYPE NOT IN (1700,1701)
AND POCKT_ID IN ('2000','2200')
AND FEE_TYPE_ID IN ('0','1')
AND RECHRG_DT BETWEEN '${MONTH_FDATE}' AND '${MONTH_LDATE}'
GROUP BY 1,2,3
) POCKET
) RC
ON SL.CURR_SBSCRPN_ID = RC.SBSCRPN_ID
WHERE SL.KEY_MNTH = ${MONTH_ID}
GROUP BY 1,2,3,4
) BS_TXN_BAL;