/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_DAIL_RFLL_SOS_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_DAIL_RFLL_SOS.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Wilai P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTA.DAIL_RFLL_SOS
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
CREATE TABLE IF NOT EXISTS ${DB_AGG}.DAIL_RFLL_SOS
(
    BORROW_DTTM timestamp(6),
    ACCT_TXN_ID int,
    SBSCRPN_ID int,
    CUST_NUMB int,
    SUBR_NUMB varchar(30),
    SOS_AMNT numeric(18,4),
    FEE_AMT numeric(18,4),
    MSISDN varchar(30),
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
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0)
);

 --STEP 2 DELETE BEFORE INSERT DATA TO TABLE--
SELECT DROP_PARTITIONS('${DB_AGG}.DAIL_RFLL_SOS', '${DATE_DATE}'::DATE, '${DATE_DATE}'::DATE);

 --STEP 3 INSERT DATA TO TABLE--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
BORROW_DTTM,
 ACCT_TXN_ID,
 SBSCRPN_ID,
 CUST_NUMB,
 SUBR_NUMB,
 SOS_AMNT,
 FEE_AMT,
 MSISDN ,
 BUSINESS_DATE ,
 REC_START_DT ,
 REC_END_DT ,
 REC_DELETED_FLAG ,
 CTL_ID ,
 INS_PROC_NAME ,
 INS_TXF_BATCHID ,
 UPD_PROC_NAME ,
 UPD_TXF_BATCHID
 )
SELECT 
ATX.RECHRG_DTTM AS BORROW_DTTM
,ATX.RECHRG_ID AS ACCT_TXN_ID
,ATX.SBSCRPN_ID AS  SBSCRPN_ID 
,CAST(ATX.ACCT_ID AS INT) AS CUST_NUMB
,MSISDN AS SUBR_NUMB
,COALESCE(ATX.LOAN_AMT,0)  AS SOS_AMNT
,COALESCE(ATX.LOAN_FEE_AMT ,0)  AS FEE_AMT
,ATX.MSISDN AS MSISDN
,'${DATE_DATE}' :: DATE AS BUSINESS_DATE
,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT   
,'9999-12-31 23:59:59' AS REC_END_DT
,0 AS REC_DELETED_FLAG
,0 AS CTL_ID     
,NULL AS INS_PROC_NAME
,NULL AS INS_TXF_BATCHID        
,NULL AS UPD_PROC_NAME
,NULL AS UPD_TXF_BATCHID
FROM  ${DB_COMMON}.REFILL_T_RECHARGE_DAILY AS ATX
WHERE LOAN_TYPE_DESC = 'Loan-Money'
AND RECHRG_DTTM::DATE = '${DATE_DATE}'; 