/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_RFLL_IDR_MNTH_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_RFLL_IDR_MNTH.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Pui Wilai
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG}.BS_RFLL_IDR_MNTH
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
CREATE TABLE IF NOT EXISTS ${DB_AGG_MN}.BS_RFLL_IDR_MNTH
(
    ROOT_SBSCRPN_ID int,
    CURR_SBSCRPN_ID int,
    KEY_MNTH int ,
    FULL_MNTH_FLG int,
    RTFY_CNT int,
    RTFY_AMT numeric(18,4),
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

SELECT DROP_PARTITIONS ('${DB_AGG_MN}.BS_RFLL_IDR_MNTH',${MONTH_ID},${MONTH_ID});

--STEP 2 INSERT DATA TO TABLE--

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 ROOT_SBSCRPN_ID
, CURR_SBSCRPN_ID
, KEY_MNTH
, FULL_MNTH_FLG
, RTFY_CNT
, RTFY_AMT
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
	,CAST((SUM(CASE WHEN RFLL_TYPE_NM LIKE 'Rectify%' THEN ZEROIFNULL(NO_OF_RFLL) ELSE 0 END)) AS INTEGER) AS RTFY_CNT
	,CAST((SUM(CASE WHEN RFLL_TYPE_NM LIKE 'Rectify%' THEN ZEROIFNULL(NO_OF_RFLL) * ZEROIFNULL(RFLL_SELL_AMT) ELSE 0 END)) AS DECIMAL(18,4)) AS RTFY_AMT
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
    SL.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
    ,SL.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID
    ,SL.KEY_MNTH AS KEY_MNTH
    ,SL.FULL_MNTH_FLG AS FULL_MNTH_FLG
    ,FDR.RFLL_TYPE_CD AS RFLL_TYPE_CD
	,FDR.RFLL_DT AS RFLL_DT
	,FDR.RFLL_LOAD_AMT AS RFLL_LOAD_AMT
	,FDR.RFLL_SELL_AMT AS RFLL_SELL_AMT
	,FDR.NO_OF_RFLL AS NO_OF_RFLL
	,DRT.RFLL_TYPE_NM AS RFLL_TYPE_NM
FROM ${DB_AGG_MN}.BS_CUST_MNTH SL
INNER JOIN ${DB_AGG}.FCT_DAIL_RFLL FDR
  ON SL.ROOT_SBSCRPN_ID  = FDR.SUBR_ID 
INNER JOIN ${DB_AGG}.DIM_RFLL_TYPE DRT 
  ON FDR.RFLL_TYPE_CD  = DRT.RFLL_TYPE_CD 
WHERE SL.KEY_MNTH = ${MONTH_ID} 
AND FDR.RFLL_DT BETWEEN '${MONTH_FDATE}' AND '${MONTH_LDATE}'
AND DIRECT_RFLL_FLG  = 'N'
) AS BS_IDR
GROUP BY 1, 2, 3, 4