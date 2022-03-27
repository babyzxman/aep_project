/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_GFT_HAPPYBANK_REFILL_A_BONUS_DAILY_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_GFT_HAPPYBANK_REFILL_A_BONUS_DAILY.sql (VERTICA)
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Pui Wilai
#  Description     :  Contain all the refill bonus information that DTAC gave free resource as bonus to subscribers.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTC.REFILL_A_BONUS_DAILY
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
#  1.0       Apicharn.L            2020-10-12      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

--STEP 1 DROP AND CREATE EXTERNAL VERTICA TABLE--
DROP TABLE IF EXISTS ${DB_STAGE}.EXT_DWT_GFT_HAPPYBANK_TMP1 ;

CREATE EXTERNAL TABLE IF NOT EXISTS ${DB_STAGE}.EXT_DWT_GFT_HAPPYBANK_TMP1 (
day_id VARCHAR(10),
bonus_dttm VARCHAR(14),
bill_cycl_id VARCHAR(8),
bill_acct_id int,
acct_id VARCHAR(20),
msisdn VARCHAR(66),
acct_type VARCHAR(4),
usg_srvc_type INT,
bill_prmry_offer_id VARCHAR(32),
cbs_offer_id VARCHAR(24),
offer_id VARCHAR(10),
trade_chnl_id VARCHAR(32),
vldy_day_add INT,
applcn_cd VARCHAR(40),
applcn_nm VARCHAR(254),
applcn_desc VARCHAR(254),
operated_by VARCHAR(64),
bonus_type_desc VARCHAR(50),
bonus_rsn_cd VARCHAR(10),
cmpgn_id   VARCHAR(15),
cmpgn_offer_cd VARCHAR(20),
cmpgn_resp_dttm VARCHAR(10),
on_ntwk_age INT,
accm_bonus_criteria_val DECIMAL(18,4),
price_load DECIMAL(32,4),
bonus_in_main_amt DECIMAL(32,4),
bonus_in_bonus_amt DECIMAL(32,4),
bonus_2500_pockt_amt DECIMAL(32,4),
bonus_2501_pockt_amt DECIMAL(32,4),
comp_cd VARCHAR(20),
date_id VARCHAR(10)
) 
AS COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/dwt_gft_happybank_tmp1/*/*.parq' PARQUET(hive_partition_cols='date_id',allow_no_match='true')
;

--STEP 2 DROP AND CREATE VERTICA TABLE--
DROP TABLE IF EXISTS ${DB_STAGE}.DWT_GFT_HAPPYBANK_TMP1 ;

CREATE TABLE IF NOT EXISTS ${DB_STAGE}.DWT_GFT_HAPPYBANK_TMP1(
day_id DATE,
bonus_dttm TIMESTAMP,
bill_cycl_id VARCHAR(8),
bill_acct_id int,
acct_id VARCHAR(20),
msisdn VARCHAR(66),
acct_type VARCHAR(4),
usg_srvc_type INT,
bill_prmry_offer_id VARCHAR(32),
cbs_offer_id VARCHAR(24),
offer_id VARCHAR(10),
trade_chnl_id VARCHAR(32),
vldy_day_add INT,
applcn_cd VARCHAR(40),
applcn_nm VARCHAR(254),
applcn_desc VARCHAR(254),
operated_by VARCHAR(64),
bonus_type_desc VARCHAR(50),
bonus_rsn_cd VARCHAR(10),
cmpgn_id   VARCHAR(15),
cmpgn_offer_cd VARCHAR(20),
cmpgn_resp_dttm DATE,
on_ntwk_age INT,
accm_bonus_criteria_val DECIMAL(18,4),
price_load DECIMAL(32,4),
bonus_in_main_amt DECIMAL(32,4),
bonus_in_bonus_amt DECIMAL(32,4),
bonus_2500_pockt_amt DECIMAL(32,4),
bonus_2501_pockt_amt DECIMAL(32,4),
comp_cd VARCHAR(20),
date_id DATE);

--STEP 3 TRUNCATE VERTICA TABLE--
TRUNCATE TABLE ${DB_STAGE}.DWT_GFT_HAPPYBANK_TMP1;

--STEP 4 INSERT DATA FROM EXTERNAL TABLE TO VERTICA TABLE--
INSERT INTO ${DB_STAGE}.DWT_GFT_HAPPYBANK_TMP1
SELECT CAST(TO_DATE(day_id,'YYYY-MM-DD') AS DATE) AS  day_id,	CAST(TO_TIMESTAMP(bonus_dttm ,'YYYYMMDDHHMISS') AS TIMESTAMP) AS  bonus_dttm,	bill_cycl_id,	bill_acct_id,	acct_id,	
msisdn,	acct_type,	usg_srvc_type,	bill_prmry_offer_id,	cbs_offer_id,	offer_id,	trade_chnl_id,	
vldy_day_add,	applcn_cd,	applcn_nm,	applcn_desc,	operated_by,	bonus_type_desc, bonus_rsn_cd,	cmpgn_id  ,	
cmpgn_offer_cd,	CAST(TO_DATE(cmpgn_resp_dttm,'YYYY-MM-DD') AS DATE) AS cmpgn_resp_dttm,	on_ntwk_age,	accm_bonus_criteria_val, price_load,	bonus_in_main_amt,	
bonus_in_bonus_amt,	bonus_2500_pockt_amt,	bonus_2501_pockt_amt,	comp_cd, CAST(TO_DATE(date_id,'YYYY-MM-DD') AS DATE) AS  date_id
FROM ${DB_STAGE}.EXT_DWT_GFT_HAPPYBANK_TMP1;

--Step 5 : Create Table--
CREATE TABLE IF NOT EXISTS ${DB_TRG}.REFILL_A_BONUS_DAILY
(
    DAY_ID date,
	BONUS_DT date,
	BILL_CYCL_ID varchar(8),
	SBSCRPN_ID int,
	PRMRY_ACCT_ID int,
	BILL_ACCT_ID int,
	ACCT_ID varchar(20),
	MSISDN varchar(66),
	SBSCRPN_TYPE varchar(10),
	USG_SRVC_TYPE int,
	BILL_PRMRY_OFFER_ID varchar(32),
	CBS_OFFER_ID varchar(24),
	OFFER_ID varchar(10),
	TRADE_CHNL_ID varchar(32),
	VLDY_DAY_ADD int,
	APPLCN_CD varchar(40),
	APPLCN_NM varchar(254),
	APPLCN_DESC varchar(254),
	OPERATED_BY varchar(64),
	BONUS_TYPE_DESC varchar(50),
	BONUS_RSN_CD varchar(10),
	CMPGN_ID   varchar(15),
	CMPGN_OFFER_CD varchar(20),
	CMPGN_RESP_DTTM date,
	ON_NTWK_AGE int,
	ACCM_BONUS_CRITERIA_VAL decimal(18,4),
	PRICE_LOAD decimal(32,4),
	NO_OF_TXN int,
	BONUS_IN_MAIN_AMT decimal(32,4),
	BONUS_IN_BONUS_AMT decimal(32,4),
	BONUS_2500_POCKT_AMT decimal(32,4),
	BONUS_2501_POCKT_AMT decimal(32,4),
	COMP_CD varchar(20),
    --FILE_NAME varchar(600),
    --FILE_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0),
    BUSINESS_DATE date
) SEGMENTED BY HASH (DAY_ID,ACCT_ID,MSISDN,USG_SRVC_TYPE) ALL NODES;

--Step 6 : DELETE DATA BEFORE INSERT TO TARGET --
SELECT DROP_PARTITIONS ('${DB_COMMON}.REFILL_A_BONUS_DAILY',  hash('${DATE_DATE}'::DATE,'${PROCESS_NAME}'),  hash('${DATE_DATE}'::DATE,'${PROCESS_NAME}'));

--Step 7 : Insert Data To Table--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(	DAY_ID,
	BONUS_DT,
	BILL_CYCL_ID,
	SBSCRPN_ID,
	PRMRY_ACCT_ID,
	BILL_ACCT_ID,
	ACCT_ID,
	MSISDN,
	SBSCRPN_TYPE,
	USG_SRVC_TYPE,
	BILL_PRMRY_OFFER_ID,
	CBS_OFFER_ID,
	OFFER_ID,
	TRADE_CHNL_ID,
	VLDY_DAY_ADD,
	APPLCN_CD,
	APPLCN_NM,
	APPLCN_DESC,
	OPERATED_BY,
	BONUS_TYPE_DESC,
	BONUS_RSN_CD,
	CMPGN_ID  ,
	CMPGN_OFFER_CD,
	CMPGN_RESP_DTTM,
	ON_NTWK_AGE,
	ACCM_BONUS_CRITERIA_VAL,
	PRICE_LOAD,
	NO_OF_TXN,
	BONUS_IN_MAIN_AMT,
	BONUS_IN_BONUS_AMT,
	BONUS_2500_POCKT_AMT,
	BONUS_2501_POCKT_AMT,
	COMP_CD,
	BUSINESS_DATE
)
SELECT
	GFT_HAPPYBANK_TMP.DAY_ID   ,
	GFT_HAPPYBANK_TMP.BONUS_DTTM::DATE AS BONUS_DT ,
	GFT_HAPPYBANK_TMP.BILL_CYCL_ID ,
	COALESCE(SBSK1.SKEY_SUB_ID,SBSK2.SKEY_SUB_ID) AS SBSCRPN_ID,
	NVL(DLMT.CUST_NUMB::INTEGER, GFT_HAPPYBANK_TMP.ACCT_ID::INTEGER) AS PRMRY_ACCT_ID , 
	GFT_HAPPYBANK_TMP.BILL_ACCT_ID ,
	GFT_HAPPYBANK_TMP.ACCT_ID ,
	GFT_HAPPYBANK_TMP.MSISDN ,
	CAST(CASE WHEN GFT_HAPPYBANK_TMP.ACCT_TYPE = '0' THEN 'Prepaid' ELSE ' Postpaid' END AS VARCHAR(10)) AS SBSCRPN_TYPE ,
	GFT_HAPPYBANK_TMP.USG_SRVC_TYPE ,
	GFT_HAPPYBANK_TMP.BILL_PRMRY_OFFER_ID ,
	GFT_HAPPYBANK_TMP.CBS_OFFER_ID ,
	GFT_HAPPYBANK_TMP.OFFER_ID ,
	GFT_HAPPYBANK_TMP.TRADE_CHNL_ID ,
	GFT_HAPPYBANK_TMP.VLDY_DAY_ADD ,
	GFT_HAPPYBANK_TMP.APPLCN_CD ,
	GFT_HAPPYBANK_TMP.APPLCN_NM ,
	GFT_HAPPYBANK_TMP.APPLCN_DESC ,
	GFT_HAPPYBANK_TMP.OPERATED_BY ,
	GFT_HAPPYBANK_TMP.BONUS_TYPE_DESC ,
	GFT_HAPPYBANK_TMP.BONUS_RSN_CD,
	GFT_HAPPYBANK_TMP.CMPGN_ID   ,
	GFT_HAPPYBANK_TMP.CMPGN_OFFER_CD ,
	GFT_HAPPYBANK_TMP.CMPGN_RESP_DTTM,
	GFT_HAPPYBANK_TMP.ON_NTWK_AGE ,
	GFT_HAPPYBANK_TMP.ACCM_BONUS_CRITERIA_VAL ,
	GFT_HAPPYBANK_TMP.PRICE_LOAD,
	Count(*) AS NO_OF_TXN ,             
	Sum(Cast(GFT_HAPPYBANK_TMP.BONUS_IN_MAIN_AMT AS DEC(32,4))) AS BONUS_IN_MAIN_AMT ,
	Sum(Cast(GFT_HAPPYBANK_TMP.BONUS_IN_BONUS_AMT AS DEC(32,4)))  AS BONUS_IN_BONUS_AMT ,         
	Sum(Cast(GFT_HAPPYBANK_TMP.BONUS_2500_POCKT_AMT AS DEC(32,4))) AS BONUS_2500_POCKT_AMT ,
	Sum(Cast(GFT_HAPPYBANK_TMP.BONUS_2501_POCKT_AMT AS DEC(32,4))) AS BONUS_2501_POCKT_AMT , 
	GFT_HAPPYBANK_TMP.COMP_CD,
    '${DATE_DATE}' :: DATE AS BUSINESS_DATE 	
FROM ${DB_STAGE}.DWT_GFT_HAPPYBANK_TMP1 GFT_HAPPYBANK_TMP
LEFT JOIN ${DB_BASE}.DWR_CCB_CS_DUAL_MAST AS DLMT
	 ON GFT_HAPPYBANK_TMP.ACCT_ID = DLMT.SCND_CUST_NUMB
LEFT JOIN ${DB_ODS}.DWL_PRIMARY_MSISDN_LKP AS SBSK1
	 ON GFT_HAPPYBANK_TMP.MSISDN = SBSK1.MSISDN_ENCR --ON SUBSTR(GFT_HAPPYBANK_TMP.MSISDN,3)  = SBSK1.MSISDN_ENCR
	 AND Nvl(DLMT.CUST_NUMB::INTEGER, GFT_HAPPYBANK_TMP.ACCT_ID::INTEGER) = SBSK1.SUB_ID  
	 AND GFT_HAPPYBANK_TMP.BONUS_DTTM BETWEEN SBSK1.START_DATE AND SBSK1.END_DATE
LEFT JOIN ${DB_ODS}.DWL_PRIMARY_MSISDN_LKP AS SBSK2
	 ON GFT_HAPPYBANK_TMP.MSISDN = SBSK2.MSISDN_ENCR --ON SUBSTR(GFT_HAPPYBANK_TMP.MSISDN,3)  = SBSK2.MSISDN_ENCR
	 AND GFT_HAPPYBANK_TMP.BONUS_DTTM BETWEEN SBSK2.START_DATE AND SBSK2.END_DATE

GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,33,34;

CREATE LOCAL TEMPORARY TABLE T_BONUS_UPD ON COMMIT PRESERVE ROWS	 
AS
(
SELECT BONUS.MSISDN,
LKP.SKEY_SUB_ID ,
LKP.START_DATE::DATE ,
LKP.END_DATE 
FROM 
(
SELECT MSISDN
FROM  ${DB_STAGE}.${RTG_TABLE_NAME}
WHERE  BUSINESS_DATE  = '${DATE_DATE}'
AND SBSCRPN_ID  IS NULL
)  BONUS
INNER JOIN ${DB_ODS}.DWL_PRIMARY_MSISDN_LKP LKP
ON BONUS.MSISDN = LKP.MSISDN_ENCR 
LIMIT 1 OVER(PARTITION BY BONUS.MSISDN ORDER BY END_DATE DESC,START_DATE DESC)
) SEGMENTED BY HASH(MSISDN) ALL NODES;


UPDATE ${DB_STAGE}.${RTG_TABLE_NAME}
SET SBSCRPN_ID = X.SKEY_SUB_ID
FROM T_BONUS_UPD X
WHERE BUSINESS_DATE  = '${DATE_DATE}'
AND X.MSISDN = ${DB_STAGE}.${RTG_TABLE_NAME}.MSISDN 
AND  X.START_DATE = ${DB_STAGE}.${RTG_TABLE_NAME}.BONUS_DT
AND SBSCRPN_ID  IS NULL;

--Step 7 : DROP EXTERNAL AND TEMP TABLE --
DROP TABLE IF EXISTS ${DB_STAGE}.EXT_DWT_GFT_HAPPYBANK_TMP1 ;
DROP TABLE IF EXISTS ${DB_STAGE}.DWT_GFT_HAPPYBANK_TMP1 ;