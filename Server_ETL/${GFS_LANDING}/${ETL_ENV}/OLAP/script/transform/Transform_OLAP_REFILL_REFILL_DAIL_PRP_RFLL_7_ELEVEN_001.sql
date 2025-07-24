/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_DAIL_PRP_RFLL_7_ELEVEN_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_DAIL_PRP_RFLL_7_ELEVEN.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Pui Wilai
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG}.DAIL_PRP_RFLL_7_ELEVEN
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
#  2.0       Nantana.S             2025-03-26      Add RCPT_NO,RCPT_DATE
#  ---------------------------------------------------------------------
########################################################################*/ 

--STEP 1 CREATE TABLE--
CREATE TABLE IF NOT EXISTS ${DB_AGG}.DAIL_PRP_RFLL_7_ELEVEN
(
    TRAN_ID varchar(20),
    AS_OF_DT date NOT NULL,
    BANK_CD varchar(10),
    CHNL_CD varchar(5),
    TRAN_TYPE varchar(1),
    BUSINESSDATE date,
    RFLL_DT date,
    RFLL_TM varchar(8),
    BILL_AMT numeric(12,4),
    BILL_RND_AMT numeric(12,4),
    BILL_VAT_AMT numeric(12,4),
    TTL_AMT numeric(12,4),
    MOBILE_NUM varchar(50),
    SUBR_NUM varchar(30),
    PROV_RET_CD int,
    TRAN_LATE_STATE_SEQ int,
    TRAN_STATE_FLAG int,
    FROM_SYSTEM varchar(10),
    TO_SYSTEM varchar(10),
    SRVC_ID int,
    REF_NUM varchar(10),
    PROV_REF_NUM varchar(10),
    REMK1 varchar(255),
    BAT_NUM varchar(10),
    SYSTEM_DT timestamp(6),
    REC_START_DT timestamp(6),
    REC_END_DT timestamp(6),
    REC_DELETED_FLAG int,
    CTL_ID varchar(10),
    INS_PROC_NAME varchar(30),
    INS_TXF_BATCHID int,
    UPD_PROC_NAME varchar(30),
    UPD_TXF_BATCHID int,
	BUSINESS_DATE date NOT NULL,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600) NOT NULL,
    DW_LAST_UPDATE_TIME timestamp(0),
	RCPT_NO VARCHAR(532),
	RCPT_DATE timestamp(6)
)
SEGMENTED BY hash(AS_OF_DT,TRAN_ID) ALL NODES;

CREATE LOCAL TEMPORARY TABLE T_TRNS_SE ON COMMIT PRESERVE ROWS	 
AS 
(
SELECT  A.*
FROM    ${DB_ODS}.DWO_BANKGW_TRNS_SE A
LEFT OUTER JOIN ${DB_ODS}.DWO_BANKGW_TRNS_SE_1ST B
    ON  A.TRNS_ID = B.TRNS_ID 
    AND A.SUBR_NUMB = B.SUBR_NUMB
    AND A.BILL_AMOUNT = B.BILL_AMOUNT
WHERE   CAST(A.STORE_SYS_DATETIME AS DATE) = '${DATE_DATE}'
		AND B.TRNS_ID IS NULL
) SEGMENTED BY hash(TRNS_ID) ALL NODES;

CREATE LOCAL TEMPORARY TABLE T_MAST_TRNS_SE ON COMMIT PRESERVE ROWS	 
AS 
(
SELECT  A.*
FROM    ${DB_ODS}.DWO_BANKGW_MAST_TRNS_SE A
WHERE   CAST(A.TRNS_DATE AS DATE) = '${DATE_DATE}'
) SEGMENTED BY hash(TRNS_ID) ALL NODES;

CREATE LOCAL TEMPORARY TABLE T_TRNS_REF_NUMB ON COMMIT PRESERVE ROWS	 
AS 
(
SELECT CAST(A.STORE_BUS_DATE AS DATE) STORE_BUS_DATE
,MAX(A.HEADER_REF_NO)  HEADER_REF_NO   
FROM ${DB_ODS}.DWO_BANKGW_TRNS_SE A
LEFT JOIN ${DB_ODS}.DWO_BANKGW_TRNS_SE_1ST C
ON   A.TRNS_ID = C.TRNS_ID 
AND   SUBSTR(A.SUBR_NUMB,2,10) = SUBSTR(C.SUBR_NUMB,2,10) 
AND   A.BILL_AMOUNT/10000 = C.BILL_AMOUNT/10000
AND   A.STORE_SYS_DATETIME = C.STORE_SYS_DATETIME
WHERE CAST(A.STORE_BUS_DATE AS DATE) = '${DATE_DATE}' 
AND   C.TRNS_ID IS NULL
GROUP BY 1
);

CREATE LOCAL TEMPORARY TABLE T_DAIL_PRP_RFLL_7_ELEVEN  
(
    TRAN_ID VARCHAR(20) ,
    AS_OF_DT DATE,
    BANK_CD CHAR(10),
    CHNL_CD CHAR(5) ,
    TRAN_TYPE CHAR(1) ,
    BUSINESSDATE DATE ,
    RFLL_DT DATE ,
    RFLL_TM VARCHAR(8) ,
    BILL_AMT DECIMAL(12,4),
    BILL_RND_AMT DECIMAL(12,4),
    BILL_VAT_AMT DECIMAL(12,4),
    TTL_AMT DECIMAL(12,4),
    MOBILE_NUM VARCHAR(20) ,
    SUBR_NUM VARCHAR(20) ,
    PROV_RET_CD INTEGER,
    TRAN_LATE_STATE_SEQ INTEGER,
    TRAN_STATE_FLAG INTEGER,
    FROM_SYSTEM CHAR(10) ,
    TO_SYSTEM CHAR(10) ,
    SRVC_ID INTEGER,
    REF_NUM VARCHAR(10) ,
    PROV_REF_NUM VARCHAR(10),
    REMK1 VARCHAR(255) ,
    BAT_NUM VARCHAR(10) ,
    SYSTEM_DT TIMESTAMP(6),
    SRC  VARCHAR(50) 
) ON COMMIT PRESERVE ROWS	
SEGMENTED BY hash(TRAN_ID) ALL NODES;

INSERT INTO T_DAIL_PRP_RFLL_7_ELEVEN
(
	TRAN_ID,
	AS_OF_DT,
	BANK_CD,
	CHNL_CD,
	TRAN_TYPE,
	BUSINESSDATE,
	RFLL_DT,
	RFLL_TM,
	BILL_AMT,
	BILL_RND_AMT,
	BILL_VAT_AMT,
	TTL_AMT,
	MOBILE_NUM,
	SUBR_NUM,
	PROV_RET_CD,
	TRAN_LATE_STATE_SEQ,
	TRAN_STATE_FLAG,
	FROM_SYSTEM,
	TO_SYSTEM,
	SRVC_ID,
	REF_NUM,
	PROV_REF_NUM,
	REMK1,
	BAT_NUM,
	SYSTEM_DT,
	SRC
)
Select
	a.trns_id As TRAN_ID,
	CAST('${DATE_DATE}' As Date) As AS_OF_DT,
	'7-Eleven  ' AS BANK_CD,
	'PRC  ' As CHNL_CD,
	'U' As TRAN_TYPE,
	CAST(a.store_bus_date As Date) As BUSINESSDATE,
	CAST(a.store_sys_datetime As Date) As RFLL_DT,
	to_char(a.store_sys_datetime,'hh:mi:ss') As RFLL_TM,
	a.bill_amount/10000 As BILL_AMT,
	a.bill_round_amount/10000 As BILL_RND_AMT,
	a.bill_vat_amount/10000 As BILL_VAT_AMT,
	b.totl_amnt As TTL_AMT,
	a.subr_numb As MOBILE_NUM,
    a.subr_numb As SUBR_NUM,
	CAST(CASE WHEN LENGTH(a.Provider_return_code) > 1 THEN SUBSTR(a.Provider_return_code,1,INSTR(a.Provider_return_code,'.')-1) ELSE a.Provider_return_code END AS INT) As PROV_RET_CD,
	a.Tran_late_state_seq As TRAN_LATE_STATE_SEQ,
	a.Tran_state_flag  As TRAN_STATE_FLAG,
	'1' As FROM_SYSTEM,
	'SE        ' As TO_SYSTEM,
	'123'As SRVC_ID, --a.HEADER_SERVICE_ID As SRVC_ID,
	a.HEADER_REF_NO As REF_NUM,
	a.HEADER_REF_NO  As PROV_REF_NUM,
	Null As REMK1,
	a.HEADER_BATCH_NO As Bat_Num,
	a.HEADER_SYSTEM_DATETIME  As System_dt,
	'7-11 & BGW Under' AS SRC
from    T_TRNS_SE a
Left Outer Join T_MAST_TRNS_SE b
    On  a.trns_id = b.trns_id 
    And a.subr_numb = b.subr_numb
    And a.bill_amount/10000 = b.paid_amnt 
Where   b.trns_id is Null;

INSERT INTO T_DAIL_PRP_RFLL_7_ELEVEN
(
 TRAN_ID,
 AS_OF_DT,
 BANK_CD,
 CHNL_CD,
 TRAN_TYPE,
 BUSINESSDATE,
 RFLL_DT,
 RFLL_TM,
 BILL_AMT,
 BILL_RND_AMT,
 BILL_VAT_AMT,
 TTL_AMT,
 MOBILE_NUM,
 SUBR_NUM,
 PROV_RET_CD,
 TRAN_LATE_STATE_SEQ,
 TRAN_STATE_FLAG,
 FROM_SYSTEM,
 TO_SYSTEM,
 SRVC_ID,
 REF_NUM,
 PROV_REF_NUM,
 REMK1,
 BAT_NUM,
 SYSTEM_DT,
 SRC
)
Select
 b.trns_id As TRAN_ID,
 CAST('${DATE_DATE}' As Date) As AS_OF_DT,
 '7-Eleven  ' AS BANK_CD,
 'PRC  ' As CHNL_CD,
 'O' As TRAN_TYPE,
 Cast(b.bsn_date As date) As BUSINESSDATE,
 Cast(b.pmpt_dttm As date) As RFLL_DT,
 to_char(b.pmpt_dttm,'hh:mi:ss') As RFLL_TM,
 b.paid_amnt As BILL_AMT,
 0 As BILL_RND_AMT,
 0 As BILL_VAT_AMT,
 b.totl_amnt As TTL_AMT,
 b.subr_numb As MOBILE_NUM,
 b.subr_numb As SUBR_NUM,
 Null As PROV_RET_CD,
 Null As TRAN_LATE_STATE_SEQ,
 Null As TRAN_STATE_FLAG,
 '1' As FROM_SYSTEM,
 'SE        ' As TO_SYSTEM,
 '123' As SRVC_ID,--'1' As SRVC_ID,
 c.HEADER_REF_NO  As REF_NUM,
 COALESCE(Cast(c.HEADER_REF_NO As char(10)),
          Cast(Cast(b.bsn_date As date) As char(8)) ||
          Substr('${DATE_DATE}',9,2)) As PROV_REF_NUM,
 Null As REMK1,
 Null As Bat_Num,
 CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS System_dt,
 '7-11 & BGW Over' AS SRC

FROM    T_MAST_TRNS_SE B
LEFT OUTER JOIN T_TRNS_SE A
    ON  A.TRNS_ID = B.TRNS_ID 
    AND A.SUBR_NUMB = B.SUBR_NUMB
    AND A.BILL_AMOUNT/10000 = B.PAID_AMNT
LEFT JOIN T_TRNS_REF_NUMB C
    ON CAST(B.BSN_DATE AS DATE) = C.STORE_BUS_DATE
WHERE   A.TRNS_ID IS NULL;

INSERT INTO T_DAIL_PRP_RFLL_7_ELEVEN
(
 TRAN_ID,
 AS_OF_DT,
 BANK_CD,
 CHNL_CD,
 TRAN_TYPE,
 BUSINESSDATE,
 RFLL_DT,
 RFLL_TM,
 BILL_AMT,
 BILL_RND_AMT,
 BILL_VAT_AMT,
 TTL_AMT,
 MOBILE_NUM,
 SUBR_NUM,
 PROV_RET_CD,
 TRAN_LATE_STATE_SEQ,
 TRAN_STATE_FLAG,
 FROM_SYSTEM,
 TO_SYSTEM,
 SRVC_ID,
 REF_NUM,
 PROV_REF_NUM,
 REMK1,
 BAT_NUM,
 SYSTEM_DT,
 SRC
)
Select
 a.trns_id As TRAN_ID,
 CAST('${DATE_DATE}' As Date) As AS_OF_DT,
 '7-Eleven  ' AS BANK_CD,
 'PRC  ' As CHNL_CD,
 'M' As TRAN_TYPE,
 CAST(A.store_bus_date As Date) As BUSINESSDATE,
 CAST(A.store_sys_datetime As Date) As RFLL_DT,
 to_char(a.store_sys_datetime,'hh:mi:ss') As RFLL_TM,
 a.bill_amount/10000 As BILL_AMT,
 a.bill_round_amount/10000 As BILL_RND_AMT,
 a.bill_vat_amount/10000 As BILL_VAT_AMT,
 b.totl_amnt As TTL_AMT,
 a.subr_numb As MOBILE_NUM,
 a.subr_numb As SUBR_NUM,
 CAST(CASE WHEN LENGTH(a.Provider_return_code) > 1 THEN SUBSTR(a.Provider_return_code,1,INSTR(a.Provider_return_code,'.')-1) ELSE a.Provider_return_code END AS INT) As PROV_RET_CD,
 Tran_late_state_seq As TRAN_LATE_STATE_SEQ,
 Tran_state_flag  As TRAN_STATE_FLAG,
 '1' As FROM_SYSTEM,
 'SE        ' As TO_SYSTEM,
 '123' As SRVC_ID,--a.HEADER_SERVICE_ID As SRVC_ID,
 a.HEADER_REF_NO As REF_NUM,
 a.HEADER_REF_NO  As PROV_REF_NUM,
 Null As REMK1,
 a.HEADER_BATCH_NO As Bat_Num,
 CAST(cast('${DATE_DATE}' as date) || ' 00:00:00' AS TIMESTAMP(6)) AS System_dt,
 '7-11 & BGW Match' AS SRC
FROM    T_TRNS_SE A
INNER JOIN T_MAST_TRNS_SE B
	ON  A.TRNS_ID = B.TRNS_ID 
	AND A.SUBR_NUMB = B.SUBR_NUMB
	AND A.BILL_AMOUNT/10000 = B.PAID_AMNT
	And  CAST(A.STORE_SYS_DATETIME AS DATE) = Cast(B.TRNS_DATE As DATE)
WHERE   CAST(A.STORE_SYS_DATETIME AS DATE) = '${DATE_DATE}';



--##### DELETE DATA BEFORE INSERT TO TARGET ####--
SELECT DROP_PARTITIONS ('${DB_AGG}.DAIL_PRP_RFLL_7_ELEVEN',  hash('${DATE_DATE}'::DATE,'${PROCESS_NAME}'),  hash('${DATE_DATE}'::DATE,'${PROCESS_NAME}'));

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    TRAN_ID,
    AS_OF_DT,
    BANK_CD,
    CHNL_CD,
    TRAN_TYPE,
    BUSINESSDATE,
    RFLL_DT,
    RFLL_TM,
    BILL_AMT,
    BILL_RND_AMT,
    BILL_VAT_AMT,
    TTL_AMT,
    MOBILE_NUM,
    SUBR_NUM,
    PROV_RET_CD,
    TRAN_LATE_STATE_SEQ,
    TRAN_STATE_FLAG,
    FROM_SYSTEM,
    TO_SYSTEM,
    SRVC_ID,
    REF_NUM,
    PROV_REF_NUM,
    REMK1,
    BAT_NUM,
    SYSTEM_DT,
    BUSINESS_DATE,
    REC_START_DT,
    REC_END_DT,
    REC_DELETED_FLAG,
    CTL_ID,
    INS_PROC_NAME,
    INS_TXF_BATCHID,
    UPD_PROC_NAME,
    UPD_TXF_BATCHID,
    PROCESS_NAME
)
Select
    TRAN_ID,
    AS_OF_DT,
    BANK_CD,
    CHNL_CD,
    TRAN_TYPE,
    BUSINESSDATE,
    RFLL_DT,
    RFLL_TM,
    BILL_AMT,
    BILL_RND_AMT,
    BILL_VAT_AMT,
    TTL_AMT,
    MOBILE_NUM,
    SUBR_NUM,
    PROV_RET_CD,
    TRAN_LATE_STATE_SEQ,
    TRAN_STATE_FLAG,
    FROM_SYSTEM,
    TO_SYSTEM,
    SRVC_ID,
    REF_NUM,
    PROV_REF_NUM,
    REMK1,
    BAT_NUM,
    SYSTEM_DT,
   '${DATE_DATE}' :: DATE AS BUSINESS_DATE,
    CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT ,  
    CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT,
    0 AS REC_DELETED_FLAG,
    0 AS CTL_ID,
    NULL AS INS_PROC_NAME,
    NULL AS INS_TXF_BATCHID,
    NULL AS UPD_PROC_NAME,
    NULL AS UPD_TXF_BATCHID,
    '${PROCESS_NAME}' as PROCESS_NAME
 FROM    T_DAIL_PRP_RFLL_7_ELEVEN;

--##### GET RECEIPTS INFORMAION FROM RED APPLE ####--
CREATE LOCAL TEMPORARY TABLE T_RECEIPT ON COMMIT PRESERVE ROWS	 
AS 
(
	SELECT RECEIPT_NO
		,SRC_TRANS_DATE
		,TRIM(REPLACE(INNER_SERIAL_NO,'APIGW','')) AS INNER_SERIAL_NO
		,MSISDN
		,REGEXP_SUBSTR(EXT_ATTR,'("[Bb][Aa][Nn][Kk]_*[Cc][Oo][Dd][Ee]":")([A-Za-z0-9\-_][A-Za-z0-9\-_]*)',1,1,'b',2) AS BANK_CD
		,CAST((TRX_AMT+TAX_AMT)/10000 AS numeric(12,4)) AS PMT_AMT_INVAT
		,CHANNEL_ID
	FROM ${DB_BASE}.DWR_PHX_AR_CUST_EXT_PRINT_SRC dcaceps 
	WHERE SRC_TRANS_DATE BETWEEN CAST('${DATE_DATE}' AS TIMESTAMP) - INTERVAL '3' AND CAST('${DATE_DATE}' AS TIMESTAMP) + INTERVAL '3'
	AND SRC_FLAG ='REDAPPLE'
	AND TRANS_TYPE IN('RCG','VPO') -- RECHARGE ONLY
	AND CHANNEL_ID ='0020' --Partner Refill Counter
	AND INNER_SERIAL_NO LIKE 'APIGW%'
	AND DOCUMENT_TYPE='01'
) SEGMENTED BY hash(INNER_SERIAL_NO) ALL NODES;


--##### UPDATE RECEIPTS INFO ####--
UPDATE ${DB_STAGE}.${RTG_TABLE_NAME} 
SET
 RCPT_NO = T_RECEIPT.RECEIPT_NO,
 RCPT_DATE = T_RECEIPT.SRC_TRANS_DATE
FROM  T_RECEIPT
WHERE TRAN_ID=T_RECEIPT.INNER_SERIAL_NO 