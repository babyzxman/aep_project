/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_DAIL_RFLL_SRC_SUM_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_DAIL_RFLL_SRC_SUM.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Wilai P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTA.DAIL_RFLL_SRC_SUM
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
#  2.0       Nattawut K.           2024-10-24      TPM240500005 TMN Proserm Improvement
#  ---------------------------------------------------------------------
########################################################################*/ 

--STEP 1 CREATE TABLE--

CREATE TABLE IF NOT EXISTS ${DB_AGG}.DAIL_RFLL_SRC_SUM
(
    DAY_ID date,
    TRNS_DATE date,
    COMP_CD varchar(2),
    USG_SRVC_PROD_SRC_CD varchar(20),
    SRC_TYPE varchar(20),
    RFLL_TYPE varchar(50),
    TRADE_TYPE_CD varchar(12),
    TRADE_CHNL_CD varchar(32),
    NTRAN int,
    RFLL_MAIN numeric(18,4),
    RFLL_BONUS numeric(18,4),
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
SELECT DROP_PARTITIONS ('${DB_AGG}.DAIL_RFLL_SRC_SUM', '${DATE_DATE}'::DATE, '${DATE_DATE}'::DATE);


 --STEP 3 INSERT DATA TO TABLE--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID,
 TRNS_DATE,
 COMP_CD,
 USG_SRVC_PROD_SRC_CD,
 SRC_TYPE,
 RFLL_TYPE,
 TRADE_TYPE_CD,
 TRADE_CHNL_CD,
 NTRAN,
 RFLL_MAIN,
 RFLL_BONUS,
 BUSINESS_DATE,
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
 DAY_ID,
 TRNS_DATE,
 COMP_CD,
 USG_SRVC_PROD_SRC_CD,
 SRC_TYPE,
 CASE WHEN RFLL_TYPE = 'Loan Money' THEN 'Loan-Money'
      WHEN RFLL_TYPE = 'E-Channel' THEN 'Dtac E-Channel'
      WHEN RFLL_TYPE = 'Loan Money' THEN 'Loan-Money'
      WHEN RFLL_TYPE = 'Loan from GUI' THEN 'N/A'
      WHEN RFLL_TYPE = 'e-Cash Card' THEN 'E-Cash Card'
      WHEN RFLL_TYPE = 'E-Channel' THEN 'Dtac E-Channel'
      WHEN RFLL_TYPE = 'Proserm Happy Online' THEN 'Happy Online'
      WHEN RFLL_TYPE = 'Unknown' THEN 'N/A'
      ELSE RFLL_TYPE
END RFLL_TYPE,
 TRADE_TYPE_CD,
 TRADE_CHNL_CD,
 NTRAN,
 RFLL_MAIN,
 RFLL_BONUS,
 BUSINESS_DATE,
 REC_START_DT ,
 REC_END_DT ,
 REC_DELETED_FLAG ,
 CTL_ID ,
 INS_PROC_NAME ,
 INS_TXF_BATCHID ,
 UPD_PROC_NAME ,
 UPD_TXF_BATCHID 
FROM 
( 
SELECT DAY_ID
      ,RECHRG_DT AS TRNS_DATE
      ,COMP_CD
      ,USG_SRVC_TYPE AS USG_SRVC_PROD_SRC_CD
      ,SUBSTR(PROCESS_NAME,8,3) AS SRC_TYPE
      ,CASE WHEN USG_SRVC_TYPE  = 1706 THEN RECHRG_VCHR_TYPE_DESC  
	        WHEN USG_SRVC_TYPE  = 3940 THEN 'POST2PRE'
			WHEN RECHRG_TYPE_CD  = '14' THEN 'Adjust Proserm'	/* TPM240500005 TMN Proserm Improvement */
		  ELSE TRADE_TYPE_DESC END  AS RFLL_TYPE
      ,TRADE_TYPE_CD AS TRADE_TYPE_CD
      ,TRADE_CHNL_ID AS TRADE_CHNL_CD
      ,SUM(NO_OF_TXN) AS NTRAN
      ,SUM(RECHRG_IN_MAIN_AMT) AS RFLL_MAIN
      ,SUM(RECHRG_IN_BONUS_AMT) AS RFLL_BONUS  
      ,'${DATE_DATE}' :: DATE AS BUSINESS_DATE
      ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT   
      ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,0 AS CTL_ID     
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID        
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID   	  
FROM ${DB_COMMON}.REFILL_A_RECHARGE_DAILY 
WHERE DAY_ID  = to_timestamp('${DATE_DATE}', 'yyyy-MM-dd')
GROUP BY DAY_ID
      ,RECHRG_DT 
      ,COMP_CD
      ,USG_SRVC_TYPE 
      ,SUBSTR(PROCESS_NAME,8,3) 
      ,CASE WHEN USG_SRVC_TYPE  = 1706 THEN RECHRG_VCHR_TYPE_DESC  
	        WHEN USG_SRVC_TYPE  = 3940 THEN 'POST2PRE'
			WHEN RECHRG_TYPE_CD  = '14' THEN 'Adjust Proserm'	/* TPM240500005 TMN Proserm Improvement */
		  ELSE TRADE_TYPE_DESC END
      ,TRADE_TYPE_CD 
      ,TRADE_CHNL_ID 
	  ,'${DATE_DATE}' :: DATE  
      ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6))
UNION 

SELECT DAY_ID
      ,BONUS_DT AS TRNS_DATE
      ,COMP_CD
      ,USG_SRVC_TYPE AS USG_SRVC_PROD_SRC_CD
      ,'VOU' AS SRC_TYPE
      ,'First Activation' AS RFLL_TYPE
      ,'0' AS TRADE_TYPE_CD
      ,TRADE_CHNL_ID AS TRADE_CHNL_CD
      ,SUM(NO_OF_TXN) AS NTRAN
      ,SUM(BONUS_IN_MAIN_AMT) AS RFLL_MAIN
      ,0 AS RFLL_BONUS      
	  ,'${DATE_DATE}' :: DATE AS BUSINESS_DATE
      ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT   
      ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,0 AS CTL_ID     
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID        
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID   	  

FROM ${DB_COMMON}.REFILL_A_BONUS_DAILY 
WHERE DAY_ID  = to_timestamp('${DATE_DATE}', 'yyyy-MM-dd')
AND USG_SRVC_TYPE  = 1703
GROUP BY DAY_ID
      ,BONUS_DT 
      ,COMP_CD
      ,USG_SRVC_TYPE 
      ,'VOU' 
      ,BONUS_TYPE_DESC 
      ,NULL 
      ,TRADE_CHNL_ID 
	  ,'${DATE_DATE}' :: DATE  
     ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6))
) SRC
