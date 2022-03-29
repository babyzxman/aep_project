/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_VOU_REFILL_A_RECHARGE_DAILY_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_VOU_REFILL_A_RECHARGE_DAILY.sql (VERTICA)
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Wilai P.
#  Description     :  Contain all the recharged information that prepaid subscriber refill via various top-up channel.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTC.REFILL_A_RECHARGE_DAILY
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
#  1.0       Apicharn.L            2020-09-17      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

--STEP 1 DROP AND CREATE EXTERNAL VERTICA TABLE--
DROP TABLE IF EXISTS ${DB_STAGE}.EXT_DWT_VC_RECHARGE_TMP1 ;

CREATE EXTERNAL TABLE IF NOT EXISTS ${DB_STAGE}.EXT_DWT_VC_RECHARGE_TMP1 (
day_id VARCHAR(10),
rechrg_dttm VARCHAR(14),
--sbscrpn_id INT,
--prmry_acct_id INT,
acct_id VARCHAR(20),
msisdn VARCHAR(66),
acct_type VARCHAR(4),
rechrg_type_cd VARCHAR(10),
rechrg_rsn_cd VARCHAR(10),
rechrg_rsn_desc VARCHAR(50),
usg_srvc_type INT,
rechrg_vchr_num VARCHAR(20),
rechrg_vchr_type_desc VARCHAR(28), 
bill_prmry_offer_id VARCHAR(32), 
cbs_offer_id VARCHAR(24),
offer_id VARCHAR(10),
rechrg_prod_id VARCHAR(30),
trade_chnl_id VARCHAR(32),
supl_id VARCHAR(20),
vldy_day_add INT,
applcn_cd VARCHAR(40),
applcn_nm VARCHAR(254),
applcn_desc VARCHAR(254),
loan_type_cd VARCHAR(1),
loan_type_desc VARCHAR(10),
loan_amt DECIMAL(18,0),
loan_fee_amt DECIMAL(18,0),
operated_by VARCHAR(64),
trade_type_cd VARCHAR(12),
trade_type_desc VARCHAR(52),
rechrg_price_sell DECIMAL(18,4),
rechrg_price_load DECIMAL(18,4),
--rchrg_extra_price DECIMAL(18,4),
--no_of_txn INT,
rechrg_in_main_amt DECIMAL(18,4),
rechrg_in_bonus_amt DECIMAL(18,4),
bonus_in_main_amt DECIMAL(18,4),
bonus_in_bonus_amt DECIMAL(18,4),
bonus_2500_pocket_amt DECIMAL(18,4),
bonus_2501_pocket_amt DECIMAL(18,4),
deduct_in_main_amt DECIMAL(18,4),
deduct_in_bonus_amt DECIMAL(18,4),
comp_cd VARCHAR(20),
date_id VARCHAR(10)
) 
AS COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/dwt_vc_recharge_tmp1/*/*.parq' PARQUET(hive_partition_cols='date_id',allow_no_match='true')
;

--STEP 2 DROP AND CREATE VERTICA TABLE--
DROP TABLE IF EXISTS ${DB_STAGE}.DWT_VC_RECHARGE_TMP1 ;

CREATE TABLE IF NOT EXISTS ${DB_STAGE}.DWT_VC_RECHARGE_TMP1(
day_id DATE,
rechrg_dttm TIMESTAMP,
--sbscrpn_id INT,
--prmry_acct_id INT,
acct_id VARCHAR(20),
msisdn VARCHAR(66),
acct_type VARCHAR(4),
rechrg_type_cd VARCHAR(10),
rechrg_rsn_cd VARCHAR(10),
rechrg_rsn_desc VARCHAR(50),
usg_srvc_type INT,
rechrg_vchr_num VARCHAR(20),
rechrg_vchr_type_desc VARCHAR(28), 
bill_prmry_offer_id VARCHAR(32), 
cbs_offer_id VARCHAR(24),
offer_id VARCHAR(10),
rechrg_prod_id VARCHAR(30),
trade_chnl_id VARCHAR(32),
supl_id VARCHAR(20),
vldy_day_add INT,
applcn_cd VARCHAR(40),
applcn_nm VARCHAR(254),
applcn_desc VARCHAR(254),
loan_type_cd VARCHAR(1),
loan_type_desc VARCHAR(10),
loan_amt DECIMAL(18,0),
loan_fee_amt DECIMAL(18,0),
operated_by VARCHAR(64),
trade_type_cd VARCHAR(12),
trade_type_desc VARCHAR(52),
rechrg_price_sell DECIMAL(18,4),
rechrg_price_load DECIMAL(18,4),
--rchrg_extra_price DECIMAL(18,4),
--no_of_txn INT,
rechrg_in_main_amt DECIMAL(18,4),
rechrg_in_bonus_amt DECIMAL(18,4),
bonus_in_main_amt DECIMAL(18,4),
bonus_in_bonus_amt DECIMAL(18,4),
bonus_2500_pocket_amt DECIMAL(18,4),
bonus_2501_pocket_amt DECIMAL(18,4),
deduct_in_main_amt DECIMAL(18,4),
deduct_in_bonus_amt DECIMAL(18,4),
comp_cd VARCHAR(20),
date_id DATE);

--STEP 3 TRUNCATE VERTICA TABLE--
TRUNCATE TABLE ${DB_STAGE}.DWT_VC_RECHARGE_TMP1;

--STEP 4 INSERT DATA FROM EXTERNAL TABLE TO VERTICA TABLE--
INSERT INTO ${DB_STAGE}.DWT_VC_RECHARGE_TMP1
SELECT CAST(TO_DATE(day_id,'YYYY-MM-DD') AS DATE) AS  day_id ,	CAST(TO_TIMESTAMP(rechrg_dttm, 'YYYYMMDDHHMISS') AS TIMESTAMP) AS  rechrg_dttm,	acct_id ,	msisdn ,	acct_type ,	rechrg_type_cd ,	rechrg_rsn_cd ,	rechrg_rsn_desc ,	
usg_srvc_type ,	rechrg_vchr_num ,	rechrg_vchr_type_desc ,	bill_prmry_offer_id ,	cbs_offer_id ,	offer_id , rechrg_prod_id ,	trade_chnl_id ,	supl_id , vldy_day_add ,	
applcn_cd ,	applcn_nm ,	applcn_desc ,	loan_type_cd ,	loan_type_desc ,	loan_amt ,	loan_fee_amt ,	operated_by ,	trade_type_cd ,	trade_type_desc ,	
rechrg_price_sell ,	rechrg_price_load ,	rechrg_in_main_amt ,	rechrg_in_bonus_amt ,	bonus_in_main_amt ,	bonus_in_bonus_amt ,	
bonus_2500_pocket_amt ,	bonus_2501_pocket_amt ,	deduct_in_main_amt ,	deduct_in_bonus_amt ,	comp_cd, CAST(TO_DATE(date_id,'YYYY-MM-DD') AS DATE) AS  date_id 
FROM ${DB_STAGE}.EXT_DWT_VC_RECHARGE_TMP1;

--Step 5 : Create Table--
CREATE TABLE IF NOT EXISTS ${DB_TRG}.REFILL_A_RECHARGE_DAILY
(
    DAY_ID DATE,
	RECHRG_DT DATE,
	SBSCRPN_ID INT,
	PRMRY_ACCT_ID INT,
	ACCT_ID VARCHAR(20),
	MSISDN VARCHAR(66),
	SBSCRPN_TYPE VARCHAR(20),
	RECHRG_TYPE_CD VARCHAR(10),
	RECHRG_RSN_CD VARCHAR(10),
	RECHRG_RSN_DESC VARCHAR(50),
	USG_SRVC_TYPE INT,
	RECHRG_VCHR_NUM VARCHAR(20),
	RECHRG_VCHR_TYPE_DESC VARCHAR(28),
	BILL_PRMRY_OFFER_ID VARCHAR(32),
	CBS_OFFER_ID VARCHAR(24),
	OFFER_ID VARCHAR(10),
	RECHRG_PROD_ID VARCHAR(30),
	TRADE_CHNL_ID VARCHAR(32),
	SUPL_ID VARCHAR(20),
	VLDY_DAY_ADD INT,
	APPLCN_CD VARCHAR(40),
	APPLCN_NM VARCHAR(254),
	APPLCN_DESC VARCHAR(254),
	LOAN_TYPE_CD VARCHAR(1),
	LOAN_TYPE_DESC VARCHAR(10),
	LOAN_AMT DECIMAL(18,0),
	LOAN_FEE_AMT DECIMAL(18,0),
	OPERATED_BY VARCHAR(64),
	TRADE_TYPE_CD VARCHAR(12),
	TRADE_TYPE_DESC VARCHAR(52),
	RECHRG_PRICE_SELL DECIMAL(18,4),
	RECHRG_PRICE_LOAD DECIMAL(18,4),
	RECHRG_EXTRA_PRICE DECIMAL(18,4),
	NO_OF_TXN INT,
	RECHRG_IN_MAIN_AMT DECIMAL(18,4),
	RECHRG_IN_BONUS_AMT DECIMAL(18,4),
	BONUS_IN_MAIN_AMT DECIMAL(18,4),
	BONUS_IN_BONUS_AMT DECIMAL(18,4),
	BONUS_2500_POCKT_AMT DECIMAL(18,4),
	BONUS_2501_POCKT_AMT DECIMAL(18,4),
	DEDUCT_IN_MAIN_AMT DECIMAL(18,4),
	DEDUCT_IN_BONUS_AMT DECIMAL(18,4),
	COMP_CD VARCHAR(20),
    --FILE_NAME varchar(600),
    --FILE_DATE date,
   	EXECUTION_ID INT,
    PROCESS_NAME VARCHAR(600),
    DW_LAST_UPDATE_TIME TIMESTAMP(0),
    BUSINESS_DATE DATE
) SEGMENTED BY HASH (DAY_ID,ACCT_ID,MSISDN,USG_SRVC_TYPE) ALL NODES;

--Step 6 : DELETE DATA BEFORE INSERT TO TARGET --
SELECT DROP_PARTITIONS ('${DB_COMMON}.REFILL_A_RECHARGE_DAILY',  hash('${DATE_DATE}'::DATE,'${PROCESS_NAME}'),  hash('${DATE_DATE}'::DATE,'${PROCESS_NAME}'));

--Step 7 : Insert Data To Table--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(	DAY_ID,
	RECHRG_DT,
	SBSCRPN_ID,
	PRMRY_ACCT_ID,
	ACCT_ID,
	MSISDN,
	SBSCRPN_TYPE,
	RECHRG_TYPE_CD,
	RECHRG_RSN_CD,
	RECHRG_RSN_DESC,
	USG_SRVC_TYPE,
	RECHRG_VCHR_NUM,
	RECHRG_VCHR_TYPE_DESC,
	BILL_PRMRY_OFFER_ID,
	CBS_OFFER_ID,
	OFFER_ID,
	RECHRG_PROD_ID,
	TRADE_CHNL_ID,
	SUPL_ID,
	VLDY_DAY_ADD,
	APPLCN_CD,
	APPLCN_NM,
	APPLCN_DESC,
	LOAN_TYPE_CD,
	LOAN_TYPE_DESC,
	LOAN_AMT,
	LOAN_FEE_AMT,
	OPERATED_BY,
	TRADE_TYPE_CD,
	TRADE_TYPE_DESC,
	RECHRG_PRICE_SELL,
	RECHRG_PRICE_LOAD,
	RECHRG_EXTRA_PRICE,
	NO_OF_TXN,
	RECHRG_IN_MAIN_AMT,
	RECHRG_IN_BONUS_AMT,
	BONUS_IN_MAIN_AMT,
	BONUS_IN_BONUS_AMT,
	BONUS_2500_POCKT_AMT,
	BONUS_2501_POCKT_AMT,
	DEDUCT_IN_MAIN_AMT,
	DEDUCT_IN_BONUS_AMT,
	COMP_CD,
	BUSINESS_DATE
)
SELECT
	 VC_TMP.DAY_ID     
	,VC_TMP.RECHRG_DTTM::DATE AS RECHRG_DT
	,COALESCE(SBSK1.SKEY_SUB_ID,SBSK2.SKEY_SUB_ID) AS SBSCRPN_ID
	,NVL(DLMT.CUST_NUMB::INTEGER, VC_TMP.ACCT_ID::INTEGER) AS PRMRY_ACCT_ID
	,VC_TMP.ACCT_ID
	,VC_TMP.MSISDN
	,CAST(CASE WHEN VC_TMP.ACCT_TYPE = '0' THEN 'Prepaid' ELSE ' Postpaid' END AS VARCHAR(20)) AS SBSCRPN_TYPE
	,VC_TMP.RECHRG_TYPE_CD
    ,VC_TMP.RECHRG_RSN_CD
    ,VC_TMP.RECHRG_RSN_DESC
	,VC_TMP.USG_SRVC_TYPE
	,VC_TMP.RECHRG_VCHR_NUM
	,CAST(VC_TMP.RECHRG_VCHR_TYPE_DESC AS VARCHAR(20)) AS RECHRG_VCHR_TYPE_DESC
	,VC_TMP.BILL_PRMRY_OFFER_ID
	,VC_TMP.CBS_OFFER_ID
	,VC_TMP.OFFER_ID
	,VC_TMP.RECHRG_PROD_ID
	,VC_TMP.TRADE_CHNL_ID
	,VC_TMP.SUPL_ID
	,VC_TMP.VLDY_DAY_ADD
	,VC_TMP.APPLCN_CD
	,VC_TMP.APPLCN_NM
	,VC_TMP.APPLCN_DESC
	,VC_TMP.LOAN_TYPE_CD
	,VC_TMP.LOAN_TYPE_DESC
	,VC_TMP.LOAN_AMT
	,VC_TMP.LOAN_FEE_AMT
	,VC_TMP.OPERATED_BY
	,VC_TMP.TRADE_TYPE_CD
	,VC_TMP.TRADE_TYPE_DESC
	,VC_TMP.RECHRG_PRICE_SELL
	,VC_TMP.RECHRG_PRICE_LOAD
	,VC_TMP.RECHRG_PRICE_LOAD - VC_TMP.RECHRG_PRICE_SELL AS RECHRG_EXTRA_PRICE
	,Count(*) AS NO_OF_TXN             
	,Sum(Cast(VC_TMP.RECHRG_IN_MAIN_AMT AS DEC(18,4))) AS RECHRG_IN_MAIN_AMT
	,Sum(Cast(VC_TMP.RECHRG_IN_BONUS_AMT AS DEC(18,4)))  AS RECHRG_IN_BONUS_AMT         
	,Sum(Cast(VC_TMP.BONUS_IN_MAIN_AMT AS DEC(18,4))) AS BONUS_IN_MAIN_AMT
	,Sum(Cast(VC_TMP.BONUS_IN_BONUS_AMT AS DEC(18,4))) AS BONUS_IN_BONUS_AMT
	,Sum(Cast(VC_TMP.BONUS_2500_POCKET_AMT AS DEC(18,4))) AS BONUS_2500_POCKET_AMT
	,Sum(Cast(VC_TMP.BONUS_2501_POCKET_AMT AS DEC(18,4))) AS BONUS_2501_POCKET_AMT 
	,Sum(Cast(VC_TMP.DEDUCT_IN_MAIN_AMT AS DEC(18,4))) AS DEDUCT_IN_MAIN_AMT
	,Sum(Cast(VC_TMP.DEDUCT_IN_BONUS_AMT AS DEC(18,4))) AS DEDUCT_IN_BONUS_AMT
	,VC_TMP.COMP_CD
    ,'${DATE_DATE}' :: DATE AS BUSINESS_DATE 	
FROM ${DB_STAGE}.DWT_VC_RECHARGE_TMP1 VC_TMP
LEFT JOIN ${DB_BASE}.DWR_CCB_CS_DUAL_MAST AS DLMT
	 ON VC_TMP.ACCT_ID = DLMT.SCND_CUST_NUMB
LEFT JOIN ${DB_ODS}.DWL_PRIMARY_MSISDN_LKP AS SBSK1
	 ON VC_TMP.MSISDN = SBSK1.MSISDN_ENCR --ON SUBSTR(VC_TMP.MSISDN,3)  = SBSK1.MSISDN_ENCR
	 AND Nvl(DLMT.CUST_NUMB::INTEGER, VC_TMP.ACCT_ID::INTEGER) = SBSK1.SUB_ID  
	 AND VC_TMP.RECHRG_DTTM BETWEEN SBSK1.START_DATE AND SBSK1.END_DATE 
LEFT JOIN ${DB_ODS}.DWL_PRIMARY_MSISDN_LKP AS SBSK2
	 ON VC_TMP.MSISDN = SBSK2.MSISDN_ENCR --ON SUBSTR(VC_TMP.MSISDN,3)  = SBSK2.MSISDN_ENCR  
	 AND VC_TMP.RECHRG_DTTM BETWEEN SBSK2.START_DATE AND SBSK2.END_DATE 
 
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,43,44;

CREATE LOCAL TEMPORARY TABLE T_VC_RECHARGE_UPD ON COMMIT PRESERVE ROWS	 
AS
(
SELECT VC.MSISDN,
LKP.SKEY_SUB_ID ,
LKP.START_DATE::DATE ,
LKP.END_DATE 
FROM 
(
SELECT MSISDN
FROM  ${DB_STAGE}.${RTG_TABLE_NAME}
WHERE  BUSINESS_DATE  = '${DATE_DATE}'
AND SBSCRPN_ID  IS NULL
)  VC 
INNER JOIN ${DB_ODS}.DWL_PRIMARY_MSISDN_LKP LKP
ON VC.MSISDN = LKP.MSISDN_ENCR 
LIMIT 1 OVER(PARTITION BY VC.MSISDN ORDER BY END_DATE DESC,START_DATE DESC)
) SEGMENTED BY HASH(MSISDN) ALL NODES;


UPDATE ${DB_STAGE}.${RTG_TABLE_NAME}
SET SBSCRPN_ID = X.SKEY_SUB_ID
FROM T_VC_RECHARGE_UPD X
WHERE BUSINESS_DATE  = '${DATE_DATE}'
AND X.MSISDN = ${DB_STAGE}.${RTG_TABLE_NAME}.MSISDN 
AND  X.START_DATE = ${DB_STAGE}.${RTG_TABLE_NAME}.RECHRG_DT
AND SBSCRPN_ID  IS NULL;


--Step 7 : DROP EXTERNAL AND TEMP TABLE --
DROP TABLE IF EXISTS ${DB_STAGE}.EXT_DWT_VC_RECHARGE_TMP1 ;
DROP TABLE IF EXISTS ${DB_STAGE}.DWT_VC_RECHARGE_TMP1 ;

