/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_CLSTR_MNTH_PP_CSHCARD_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_CLSTR_MNTH_PP_CSHCARD.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Pui Wilai
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTC.CLSTR_MNTH_PP_CSHCARD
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
CREATE TABLE IF NOT EXISTS ${DB_TRG}.CLSTR_MNTH_PP_CSHCARD
(
    MNTH_ID int NOT NULL,
    PROVNC_CD varchar(10),
    AMPHUR_CD varchar(10),
    TMBN_CD varchar(10),
    COMP_CD varchar(2),
    ACCT_TYPE_CD int,
    ACCT_CLASS_CD varchar(1),
    AOU_SEG varchar(20),
    RTR_ID varchar(50),
    DTR_ID varchar(50),
    RECHRG_VCHR_TYPE_CD int,
    RFLL_SALE_UNT int,
    RFLL_SALE_AMT numeric(18,4),
    EDW_RTR_ID int,
    EDW_DTR_ID int,
    REC_START_DT timestamp(6),
    REC_END_DT timestamp(6),
    REC_DELETED_FLAG int,
    CTL_ID varchar(10),
    INS_PROC_NAME varchar(30),
    INS_TXF_BATCHID int,
    UPD_PROC_NAME varchar(30),
    UPD_TXF_BATCHID int,
	BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0)
) SEGMENTED BY hash(MNTH_ID,PROVNC_CD,AMPHUR_CD,TMBN_CD,AOU_SEG) ALL NODES
PARTITION BY (MNTH_ID);


SELECT DROP_PARTITIONS ('${DB_AGG}.CLSTR_MNTH_PP_CSHCARD',${MONTH_ID},${MONTH_ID});

--STEP 2 INSERT DATA TO TABLE--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
 ( MNTH_ID,
   PROVNC_CD,
   AMPHUR_CD,
   TMBN_CD,
   COMP_CD,
   ACCT_CLASS_CD,
   AOU_SEG,
   RTR_ID,
   DTR_ID,
   RECHRG_VCHR_TYPE_CD,
   RFLL_SALE_UNT,
   RFLL_SALE_AMT,
   BUSINESS_DATE,
   REC_START_DT,
   REC_END_DT,
   REC_DELETED_FLAG,
   CTL_ID,
   INS_PROC_NAME,
   INS_TXF_BATCHID,
   UPD_PROC_NAME,
   UPD_TXF_BATCHID
 )
SELECT ${MONTH_ID} AS MNTH_ID
   ,PROVNC_CD
   ,AMPHUR_CD
   ,TMBN_CD
   ,COMP_CD
   ,ACCT_CLASS_CD
   ,AOU_SEG
   ,RTR_ID
   ,DTR_ID
   ,RECHRG_VCHR_TYPE_CD
   ,SUM(RFLL_SALE_UNT) AS RFLL_SALE_UNT
   ,SUM(RFLL_SALE_AMT) AS RFLL_SALE_AMT
   ,'${MONTH_LDATE}'  AS BUSINESS_DATE
   ,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
   ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
   ,'0' AS REC_DELETED_FLAG
   ,NULL AS CTL_ID
   ,NULL AS INS_PROC_NAME
   ,NULL AS INS_TXF_BATCHID
   ,NULL AS UPD_PROC_NAME
   ,NULL AS UPD_TXF_BATCHID 

FROM ${DB_AGG}.CLSTR_DAIL_PP_CSHCARD
WHERE RFLL_DT BETWEEN '${MONTH_FDATE}'  AND '${MONTH_LDATE}'
GROUP BY 1,2,3,4,5,6,7,8,9,10;
