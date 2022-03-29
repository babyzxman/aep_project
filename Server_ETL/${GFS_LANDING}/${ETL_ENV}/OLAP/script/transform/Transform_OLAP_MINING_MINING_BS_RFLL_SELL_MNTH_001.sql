/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_RFLL_SELL_MNTH_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_RFLL_SELL_MNTH.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Pui Wilai
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG}.BS_RFLL_SELL_MNTH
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
CREATE TABLE IF NOT EXISTS ${DB_AGG_MN}.BS_RFLL_SELL_MNTH
(
    ROOT_SBSCRPN_ID int,
    CURR_SBSCRPN_ID int,
    KEY_MNTH int NOT NULL,
    FULL_MNTH_FLG int,
    RFLL_PRICE_SELL numeric(18,4),
    RFLL_CNT int,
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
PARTITION BY (BS_RFLL_IDR_MNTH.KEY_MNTH);

SELECT DROP_PARTITIONS ('${DB_AGG_MN}.BS_RFLL_SELL_MNTH',${MONTH_ID},${MONTH_ID});
--STEP 2 INSERT DATA TO TABLE--

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 ROOT_SBSCRPN_ID
, CURR_SBSCRPN_ID
, KEY_MNTH
, FULL_MNTH_FLG
, RFLL_PRICE_SELL
, RFLL_CNT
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
 CAST((ROOT_SBSCRPN_ID) AS INTEGER) AS ROOT_SBSCRPN_ID
    ,CAST((CURR_SBSCRPN_ID) AS INTEGER) AS CURR_SBSCRPN_ID
    ,CAST((KEY_MNTH) AS INTEGER) AS KEY_MNTH
    ,CAST((FULL_MNTH_FLG) AS INTEGER) AS FULL_MNTH_FLG
    ,CAST(RFLL_PRICE_SELL AS DECIMAL(18,4)) AS RFLL_PRICE_SELL
    ,CAST(NO_OF_RFLL AS INTEGER) AS RFLL_CNT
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
BCM.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
,BCM.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID
,${MONTH_ID} AS KEY_MNTH
,FULL_MNTH_FLG  AS FULL_MNTH_FLG
,SUM(ABS(FDR.RFLL_SELL_AMT)) AS RFLL_PRICE_SELL
,SUM(FDR.NO_OF_RFLL) AS NO_OF_RFLL
FROM ${DB_AGG_MN}.BS_CUST_MNTH BCM
INNER JOIN ${DB_AGG}.FCT_DAIL_RFLL FDR
  ON BCM.ROOT_SBSCRPN_ID  = FDR.SUBR_ID 
INNER JOIN ${DB_COMMON}.DIM_RFLL_TYPE DRT 
  ON FDR.RFLL_TYPE_CD  = DRT.RFLL_TYPE_CD 
WHERE FDR.RFLL_DT BETWEEN '${MONTH_FDATE}' AND '${MONTH_LDATE}'
AND BCM.KEY_MNTH = ${MONTH_ID}
AND DIRECT_RFLL_FLG  = 'Y'
GROUP BY 1,2,3,4
) BS_SELL;
