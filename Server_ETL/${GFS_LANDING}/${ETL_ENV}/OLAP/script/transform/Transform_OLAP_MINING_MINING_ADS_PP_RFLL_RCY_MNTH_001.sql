/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_ADS_PP_RFLL_RCY_MNTH_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  MINING_ADS_PP_RFLL_RCY_MNTH.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Pui Wilai
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG_MN}.ADS_PP_RFLL_RCY_MNTH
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
CREATE TABLE IF NOT EXISTS ${DB_AGG_MN}.ADS_PP_RFLL_RCY_MNTH
(
    ROOT_SBSCRPN_ID int,
    CURR_SBSCRPN_ID int,
    KEY_MNTH int NOT NULL,
    RF_LSTDRRFAMT numeric(18,2),
    RF_RECENCYDRRF int,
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
PARTITION BY (ADS_PP_RFLL_RCY_MNTH.KEY_MNTH);

--STEP 2 DELETE DATA BEFORE INSERT TO TARGET--

SELECT DROP_PARTITIONS ('${DB_AGG_MN}.ADS_PP_RFLL_RCY_MNTH', ${MONTH_ID},  ${MONTH_ID});

--STEP 3 INSERT DATA TO TABLE--

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
ROOT_SBSCRPN_ID,
 CURR_SBSCRPN_ID,
 KEY_MNTH,
 RF_LSTDRRFAMT,
 RF_RECENCYDRRF,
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
	,SUBR.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID
	,SUBR.KEY_MNTH AS KEY_MNTH
	,CAST((COALESCE(BRRM.RF_LSTDRRFAMT, ARRM.RF_LSTDRRFAMT, 0)) AS DECIMAL(18,2)) AS RF_LSTDRRFAMT
	,CAST((COALESCE(('${MONTH_LDATE}' ::DATE + 1) - BRRM.RFLL_DR_LST_DT, ARRM.RF_RECENCYDRRF + ${MONTH_LDAY}, NULL)) AS INTEGER) AS RF_RECENCYDRRF
	,'${MONTH_LDATE}' :: DATE AS BUSINESS_DATE
    ,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS START_DATE   
    ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS END_DATE
    ,0 AS RECORD_DELETED_FLAG
    ,0 AS CTL_ID     
    ,NULL AS INS_PROCESS_NAME
    ,NULL AS PROCESS_ID    
    ,NULL AS UPDATE_PROCESS_NAME
    ,NULL AS UPDATE_PROCESS_ID   
FROM ${DB_AGG_MN}.V_CMN_PP_VLD_SUBR_MNTH AS SUBR
	LEFT OUTER JOIN 
( SELECT 
	 BRRM.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
	,CAST((BRRM.RFLL_DR_LST_AMT) AS DECIMAL(20,2)) AS RF_LSTDRRFAMT
	,BRRM.RFLL_DR_LST_DT AS RFLL_DR_LST_DT
FROM ${DB_AGG_MN}.BS_RFLL_RCY_MNTH AS BRRM
WHERE BRRM.KEY_MNTH <= ${MONTH_ID}
LIMIT 1 OVER (PARTITION BY BRRM.ROOT_SBSCRPN_ID ORDER BY BRRM.KEY_MNTH DESC ) 
) AS BRRM
		ON SUBR.ROOT_SBSCRPN_ID = BRRM.ROOT_SBSCRPN_ID
	LEFT OUTER JOIN ${DB_AGG_MN}.ADS_PP_RFLL_RCY_MNTH AS ARRM
		ON SUBR.ROOT_SBSCRPN_ID = ARRM.ROOT_SBSCRPN_ID
		AND (ARRM.KEY_MNTH = ${PREV_MONTH_ID})
WHERE (SUBR.KEY_MNTH = ${MONTH_ID}) AND (SUBR.ACCT_TYPE_CD = 0);
