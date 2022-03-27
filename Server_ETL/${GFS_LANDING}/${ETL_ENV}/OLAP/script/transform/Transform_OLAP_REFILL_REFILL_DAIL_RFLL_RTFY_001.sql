/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_DAIL_RFLL_RTFY_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_DAIL_RFLL_RTFY.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Pui Wilai
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTA.DAIL_RFLL_RTFY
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
CREATE TABLE IF NOT EXISTS ${DB_AGG}.DAIL_RFLL_RTFY
(
    RTFY_ID varchar(35),
    RTFY_DTTM timestamp(6),
    PRP_ADJ_DT date,
    ACCT_ID int,
    SBSCRPN_ID int,
    ACCS_METH_ID varchar(30),
    ACCS_METH_VAL varchar(30),
    RTFY_AMNT numeric(12,2),
    RTFY_CHNL varchar(50),
    RFLL_ID varchar(35),
    RFLL_DTTM timestamp(6),
    PRP_RFLL_DT date NOT NULL,
    RFLL_AMNT numeric(12,2),
    RFLL_CHNL varchar(50),
    PRCE_LOAD numeric(12,2),
    DAY_LOAD int,
    CO_TYPE_CD int,
    REC_START_DT timestamp(6),
    REC_END_DT timestamp(6),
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
    BUSINESS_DATE date NOT NULL,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0)
)
PARTITION BY (BUSINESS_DATE) ;

--STEP 2 DELETE DATA BEFORE INSERT --

SELECT DROP_PARTITIONS ('${DB_AGG}.DAIL_RFLL_RTFY','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);


 --STEP 3 INSERT DATA TO TABLE--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       RTFY_ID
      ,RTFY_DTTM
      ,PRP_ADJ_DT
      ,ACCT_ID                      
      ,SBSCRPN_ID
      ,ACCS_METH_ID
      ,ACCS_METH_VAL                  
      ,RTFY_AMNT                      
      ,RTFY_CHNL                     
      ,RFLL_ID                       
      ,RFLL_DTTM           
      ,PRP_RFLL_DT   
      ,RFLL_AMNT                 
      ,RFLL_CHNL                       
      ,PRCE_LOAD                       
      ,DAY_LOAD
      ,CO_TYPE_CD   
      ,EDW_ACCS_METH_ID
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
SELECT TRNS_ID AS RTFY_ID
      ,FAAD.ADJ_TMSTMP           AS RTFY_DTTM
      ,CAST(FAAD.ADJ_TMSTMP AS DATE) AS PRP_ADJ_DT
      ,FAAD.ACCT_ID                  AS ACCT_ID                      
      ,FAAD.SBSCRPN_ID              AS SBSCRPN_ID
      ,FAAD.MSISDN                  AS ACCS_METH_ID
      ,FAAD.MSISDN             AS ACCS_METH_VAL                  
      ,FAAD.ADJ_AMT             AS RTFY_AMNT                      
      ,FAAD.CHNL_NM                   AS RTFY_CHNL                     
      ,FAAD.TRNS_ID           AS RFLL_ID                       
      ,FAAD.BUSINESS_DATE              AS RFLL_DTTM           
      ,CAST(FAAD.BUSINESS_DATE AS DATE) AS PRP_RFLL_DT    
      ,FAAD.ADJ_AMT             AS RFLL_AMNT                   
      ,FAAD.CHNL_NM                   AS RFLL_CHNL                       
      ,FAAD.ADJ_AMT               AS PRCE_LOAD                       
      ,FAAD.VLDY_DYS_ADD                   AS DAY_LOAD
      ,CAST(FAAD.COMP_CD AS INT)		    AS CO_TYPE_CD   
      ,NULL AS  EDW_ACCS_METH_ID
	  ,'${DATE_DATE}' :: DATE AS BUSINESS_DATE
      ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS START_DATE   
      ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS END_DATE
      ,0 AS RECORD_DELETED_FLAG
      ,0 AS CTL_ID     
      ,NULL AS INS_PROCESS_NAME
      ,NULL AS PROCESS_ID   
      ,NULL AS UPDATE_PROCESS_NAME
      ,NULL AS UPDATE_PROCESS_ID   
FROM ${DB_COMMON}.FINANCE_A_ADJUSTMENT_DAILY FAAD
WHERE FAAD.USG_SRVC_TYPE_CD IN  ('3906', '3919') 
AND FAAD.BUSINESS_DATE = '${DATE_DATE}'::DATE - 1
AND FAAD.SUBR_TYPE = 'Prepaid'
AND ADJ_AMT <> 0;