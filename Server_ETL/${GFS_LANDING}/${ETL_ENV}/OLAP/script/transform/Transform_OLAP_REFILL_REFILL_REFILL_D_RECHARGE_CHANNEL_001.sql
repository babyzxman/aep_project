/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_REFILL_D_RECHARGE_CHANNEL_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_REFILL_D_RECHARGE_CHANNEL.sql (VERTICA)
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Wilai P.
#  Description     :  Contain bank information which relate to bank gateway master.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTC.REFILL_D_RECHARGE_CHANNEL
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
#  1.0       Apicharn.L            2020-09-18      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

--Step 1 : Create Table--
CREATE TABLE IF NOT EXISTS ${DB_TRG}.REFILL_D_RECHARGE_CHANNEL
(
    TRADE_CHNL_ID varchar(10),
    TRADE_CHNL_NM varchar(83),
    PMT_ID varchar(4),
    PMT_NM varchar(15),
    PMT_DESC varchar(25),
    PRTNR_ID varchar(3),
    PRTNR_NM varchar(15),
    PRTNR_DESC varchar(25),
    PRTNR_TYPE varchar(4),
    --FILE_NAME varchar(600),
    --FILE_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0),
    BUSINESS_DATE date
) SEGMENTED BY HASH (TRADE_CHNL_ID,PMT_ID,PRTNR_ID) ALL NODES;

--Step 2 : DELETE DATA BEFORE INSERT TO TARGET --
--TRUNCATE TABLE ${DB_COMMON}.REFILL_D_RECHARGE_CHANNEL;

--Step 3 : Insert Data To Table--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(	TRADE_CHNL_ID,
	TRADE_CHNL_NM,
	PMT_ID,
	PMT_NM,
	PMT_DESC,
	PRTNR_ID,
	PRTNR_NM,
	PRTNR_DESC,
	PRTNR_TYPE,
	BUSINESS_DATE
)
SELECT
	BKCD.CBS_BANK_CODE AS TRADE_CHNL_ID
	,CDDT.NAME_LANG1 AS TRADE_CHNL_NM
	,PMCL.PMNT_ID AS PMT_ID 
	,PMCL.PMNT_NAME AS PMT_NM
	,PMCL.PMNT_DESC AS PMT_DESC
	,BKCD.PRTN_ID AS PRTNR_ID
	,PRDL.PRTN_NAME AS PRTNR_NM
	,PRDL.PRTN_DESC AS PRTNR_DESC
	,PRDL.PRTN_TYPE AS PRTNR_TYPE 
	,'${DATE_DATE}' :: DATE AS BUSINESS_DATE

FROM  ${DB_ODS}.DIM_BANKGW_CBS_BANK_CODE AS BKCD
LEFT JOIN ${DB_ODS}.DIM_CBS_CODE_DICT AS CDDT
	ON BKCD.CBS_BANK_CODE  = CDDT.CODE
    AND CDDT.FILE_DATE = TO_DATE('${DATE_DATE}','YYYY-MM-DD') -1 
LEFT JOIN ${DB_ODS}.DIM_BANKGW_PMNT_CHNL AS PMCL
    ON BKCD.PMNT_ID = PMCL.PMNT_ID
    AND PMCL.FILE_DATE = TO_DATE('${DATE_DATE}','YYYY-MM-DD') -1
LEFT JOIN ${DB_ODS}.DIM_BANKGW_PRTN_DETL AS PRDL
    ON BKCD.PRTN_ID = PRDL.PRTN_ID 
    AND PRDL.FILE_DATE = TO_DATE('${DATE_DATE}','YYYY-MM-DD') -1
WHERE BKCD.FILE_DATE = TO_DATE('${DATE_DATE}','YYYY-MM-DD') -1
;