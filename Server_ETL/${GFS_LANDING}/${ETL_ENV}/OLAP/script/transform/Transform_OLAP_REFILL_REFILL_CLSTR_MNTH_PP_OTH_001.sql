/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_CLSTR_MNTH_PP_OTH_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_CLSTR_MNTH_PP_OTH.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Pui Wilai
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG}.CLSTR_MNTH_PP_OTH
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
CREATE TABLE IF NOT EXISTS ${DB_AGG}.CLSTR_MNTH_PP_OTH
(
    MNTH_ID int NOT NULL,
    PROVNC_CD varchar(10),
    AMPHUR_CD varchar(10),
    TMBN_CD varchar(10),
    COMP_CD varchar(2),
    ACCT_TYPE_CD int,
    ACCT_CLASS_CD varchar(1),
    AOU_SEG varchar(10),
    RFLL_PROD_ID varchar(255),
    DTR_CHNL varchar(20),
    TRADE_CHNL_ID varchar(255),
    GW_PRTN_CD varchar(50),
    GW_PRTN_NM varchar(255),
    RFLL_OTH_SALE_UNT int,
    RFLL_OTH_SALE_AMT numeric(20,4),
    EDW_RFLL_PROD_ID varchar(10),
    EDW_TRADE_CHNL_ID int,
    REC_START_DT timestamp(6),
    REC_END_DT timestamp(6),
    INS_PROC_NAME varchar(30),
    INS_TXF_BATCHID int,
    CTL_ID varchar(10),
    REC_DELETED_FLAG int,
    UPD_PROC_NAME varchar(30),
    UPD_TXF_BATCHID int,
    BUSINESS_DATE DATE,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0)
)
PARTITION BY (CLSTR_MNTH_PP_OTH.MNTH_ID);


SELECT DROP_PARTITIONS ('${DB_AGG}.CLSTR_MNTH_PP_OTH',${MONTH_ID},${MONTH_ID});

--STEP 2 INSERT DATA TO TABLE--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
 ( MNTH_ID
   ,PROVNC_CD
   ,AMPHUR_CD
   ,TMBN_CD
   ,COMP_CD
   ,ACCT_CLASS_CD
   ,AOU_SEG
   ,RFLL_PROD_ID
   ,DTR_CHNL
   ,TRADE_CHNL_ID
   ,GW_PRTN_CD
   ,GW_PRTN_NM
   ,RFLL_OTH_SALE_UNT
   ,RFLL_OTH_SALE_AMT
   ,BUSINESS_DATE
   ,REC_START_DT
   ,REC_END_DT
   ,REC_DELETED_FLAG
   ,CTL_ID
   ,INS_PROC_NAME
   ,INS_TXF_BATCHID
   ,UPD_PROC_NAME
   ,UPD_TXF_BATCHID
 )
SELECT 
    ${MONTH_ID} AS MNTH_ID
   ,PROVNC_CD
   ,AMPHUR_CD
   ,TMBN_CD
   ,COMP_CD
   ,ACCT_CLASS_CD
   ,AOU_SEG
   ,RFLL_PROD_ID
   ,DTR_CHNL
   ,TRADE_CHNL_ID
   ,GW_PRTN_CD
   ,GW_PRTN_NM
   ,SUM(RFLL_OTH_SALE_UNT) AS RFLL_OTH_SALE_UNT
   ,SUM(RFLL_OTH_SALE_AMT) AS RFLL_OTH_SALE_AMT
   ,'${MONTH_LDATE}'  AS BUSINESS_DATE
   ,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
   ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
   ,0 AS REC_DELETED_FLAG
   ,NULL AS CTL_ID
   ,NULL AS INS_PROC_NAME
   ,NULL AS INS_TXF_BATCHID
   ,NULL AS UPD_PROC_NAME
   ,NULL AS UPD_TXF_BATCHID 

FROM ${DB_AGG}.CLSTR_DAIL_PP_OTH
WHERE RFLL_DT BETWEEN '${MONTH_FDATE}'  AND '${MONTH_LDATE}'
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12;
