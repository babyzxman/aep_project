/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_IR_OUTBOUND_USG_003.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_DAIL_IR_OUTBOUND_USG
#  Team                 :  BI
#  Developer            :  Aman M.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 .
#  Target Table         :  DTPHTC.DAIL_IR_OUTBOUND_USG
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Aman M.            2020-12-03         Initial Version
#  2.0     Gun  T.            2021-03-15         IR Outbound data source usage Postpaid.
#  3.0     Nattawut K.        2023-10-09         Add column IMSI_NUM
#  ---------------------------------------------------------------------
########################################################################*/
DROP TABLE IF EXISTS DTPHTT.DAIL_IR_OUTB_USG_POP;

CREATE TABLE DTPHTT.DAIL_IR_OUTB_USG_POP
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT 
     USG.NTWK_ACTY_START_DT
    ,USG.NTWK_ACTY_START_DTTM
    ,USG.ORIGNG_SRVC_NUM_VAL                       AS ORIGNG_SRVC_NUM_VAL
    ,USG.TRMNG_ACCS_METH_ID                        AS TRMNG_SRVC_NUM_VAL
    ,USG.NTWK_ACTY_DIRCTN_CD
    ,USG.NTWK_ACTY_DIRCTN_DSC
    ,(CASE WHEN USG.NTWK_ACTY_DIRCTN_DSC = 'MT' /* Mobile terminating */
           THEN cast(replace(cast(USG.TRMNG_ROAMG_NTWK_OPR_ID as varchar(80)),'.0000','') as varchar(80)) 
           ELSE cast(replace(cast(USG.ORIGNG_ROAMG_NTWK_OPR_ID as varchar(80)),'.0000','') as varchar(80)) END)    AS ORIGNG_NTWK_CD
    ,(CASE WHEN USG.NTWK_ACTY_DIRCTN_DSC = 'MT' /* Mobile terminating */ 
           THEN USG.CALLD_FROM_HM_CNTRY_ID
           ELSE USG.CALLD_TO_HM_CNTRY_ID END)      AS TRMNG_CNTRY_ID
    ,(CASE WHEN USG.NTWK_ACTY_DIRCTN_DSC = 'MT' /* Mobile terminating*/ 
           THEN USG.CALLD_TO_ROAMG_CNTRY_ID
           ELSE USG.CALLD_FROM_ROAMG_CNTRY_ID END) AS ORIGNG_CNTRY_ID
    ,USG.CHRGD_SBSCRPN_ID 
    ,USG.TRMNG_SBSCRPN_ID
    ,USG.CALLD_TO_HM_CNTRY_ID
    ,USG.CALLD_FROM_HM_CNTRY_ID
    ,USG.ORIGNG_HM_NTWK_OPR_ID
    ,USG.TRMNG_ROAMG_NTWK_OPR_ID
    ,USG.ORIGNG_ROAMG_NTWK_OPR_ID 
    ,USG.CALLD_TO_ROAMG_CNTRY_ID  
    ,USG.CALLD_FROM_ROAMG_CNTRY_ID        
    ,USG.SRVC_TYPE_CD
    ,USG.NTWRK_ACTVTY_ID            AS NTWK_ACTY_ID
    ,USG.COMP_CD                    AS CO_PARTY_ID    
    ,USG.ORIGNG_IMSI_NUM
    ,USG.DUR_UOM_CD
    ,USG.CHRG_DUR_UOM_CD
    ,USG.TTL_DATA_VOL_NUM
    ,USG.RAT_TYPE_CD
    ,USG.USG_SRVC_PROD_ID
    ,USG.PRIM_OFFER_ID                 AS MAIN_OFFER_ID
    ,USG.PRIM_PROD_ID                  AS CHRGD_PROD_ID
    ,USG.USG_SRVC_PROD_ID              AS SRVC_PROD_ID
    ,CAST(USG.CHRGD_ACCT_ID AS BIGINT) AS CHRGD_ACCT_ID
    ,DIM.USG_SRVC_PROD_SRC_CD
	,(CASE WHEN USG.NTWK_ACTY_DIRCTN_DSC = 'MT' /* Mobile terminating*/ 
           THEN USG.TRMNG_IMSI_NUM
           ELSE USG.ORIGNG_IMSI_NUM END) AS IMSI_NUM
    ,CAST(SUM(COALESCE(USG.NTWK_ACTY_CHRG_AMT_MAIN,0)+COALESCE(USG.NTWK_ACTY_CHRG_AMT_LOAN,0)+
              COALESCE(USG.NTWK_ACTY_CHRG_AMT_BONUS,0)+COALESCE(USG.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY,0)+
              COALESCE(USG.NTWK_ACTY_CHRG_AMT_OTHER,0)+COALESCE(USG.NTWK_ACTY_CHRG_DEBT_AMT,0)) AS DECIMAL(18,4)) AS NTWK_ACTY_CHRG_AMT
    ,SUM(USG.DUR_MEAS)             AS DUR_MEAS
    ,SUM(USG.CHRG_DUR_MEAS)        AS CHRG_DUR_MEAS
    ,SUM(USG.NCALL)                AS NCALL
    ,SUM(CHRG_BYTE)                AS CHRG_BYTE
 FROM DTPHTC.USG_A_USAGE_DAILY     AS USG
 INNER JOIN /*+ broadcast */ DTPHTA.DIM_CALL_TYPE  AS DIM
  ON  DIM.USG_SRVC_PROD_ID = USG.USG_SRVC_PROD_ID
  AND DIM.SRC_FLAG = 'U'
 WHERE USG.DATA_DT = '${DATE_DATE}'
  AND USG.PRE_PST_NOW_PMT_CD = '1'  -- Postpaid.
  AND UPPER(USG.CALL_NATION) = 'ROAMING'
 GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33
);

DROP TABLE IF EXISTS DTPHTT.VOL_DAIL_IR_OUTB_USG_POP;

CREATE TABLE DTPHTT.VOL_DAIL_IR_OUTB_USG_POP
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT
    IR_USG.NTWK_ACTY_START_DT
    ,CAST((CASE WHEN IR_USG.NTWK_ACTY_DIRCTN_DSC = 'MT' /* Mobile terminating */
                THEN IR_USG.TRMNG_SBSCRPN_ID
                ELSE IR_USG.CHRGD_SBSCRPN_ID END) AS BIGINT)                  AS SBSCRPN_ID
    ,IR_USG.NTWK_ACTY_DIRCTN_CD
    ,IR_USG.USG_SRVC_PROD_ID
    ,CAST(IR_USG.SRVC_TYPE_CD AS INTEGER)                                AS SRVC_TYPE_CD
    ,CAST(1 AS INT)                                                      AS ACCT_TYPE_CD -- Postpaid.
    ,CAST(ACH.CLSSFCN_TYP_CD AS VARCHAR(2))                              AS ACCT_CLASS_CD
    ,CAST(IR_USG.MAIN_OFFER_ID AS VARCHAR(80))                           AS OFFER_ID
    ,CAST(NULL AS VARCHAR(80))                                           AS ADD_OFFER_ID
    ,CAST(IR_USG.CHRGD_PROD_ID AS VARCHAR(80))                           AS ADD_PROD_ID
    ,CAST(IR_USG.SRVC_PROD_ID  AS VARCHAR(80))                           AS SRVC_PROD_ID
    ,IR_USG.ORIGNG_NTWK_CD
    ,IR_USG.ORIGNG_CNTRY_ID                                              AS ORIGNG_CNTRY_ID
    ,IR_USG.TRMNG_CNTRY_ID                                               AS TRMNG_CNTRY_ID
    ,CAST(NULL AS VARCHAR(80))                                           AS TRMNG_CONTINENT_ZONE_ID
    ,CAST(CASE WHEN CTHC.CNTRY_NM = 'THAILAND' THEN '0'                     -- Back Home
               WHEN IR_USG.ORIGNG_CNTRY_ID = IR_USG.TRMNG_CNTRY_ID THEN '1' -- Local
               WHEN IR_USG.ORIGNG_CNTRY_ID IS NULL AND IR_USG.TRMNG_CNTRY_ID IS NULL THEN '5' -- Not Available
		  ELSE '2'  -- International
          END  AS VARCHAR(80))                                           AS CALL_DEST
    ,CAST(NULL AS VARCHAR(80))                                           AS R2M_IND
    ,CAST(CASE WHEN IR_USG.MAIN_OFFER_ID = '0212010402' THEN 1 ELSE 0 END AS INT) AS HAPP_GO_INTR_IND
    ,CAST(CASE WHEN IR_USG.USG_SRVC_PROD_SRC_CD IN ('1113', '1114', '1313') THEN '1' ELSE '0' END  AS VARCHAR(80)) AS PREP_CAML_IND
    ,CAST(1 AS INT)                                                       AS INFO_SRC -- Data from CDR Source.
    ,CAST(IR_USG.CO_PARTY_ID AS VARCHAR(2))                                   AS CO_TYPE_CD
    ,CAST(IR_USG.RAT_TYPE_CD AS INTEGER)                                  AS RAT_TYPE_CD
	,IR_USG.IMSI_NUM
	,SUM(IR_USG.NCALL)                                                    AS NCALL
    ,CAST(SUM(CASE WHEN IR_USG.DUR_UOM_CD = 'Second' THEN IR_USG.DUR_MEAS  
                   WHEN IR_USG.DUR_UOM_CD = 'Items'  THEN IR_USG.DUR_MEAS * 60 
              ELSE 0.0 END) AS DECIMAL(18,4))                                 AS ACTL_DUR_SEC
    ,CAST(SUM(CASE WHEN IR_USG.DUR_UOM_CD = 'Second' THEN IR_USG.DUR_MEAS
                   WHEN IR_USG.DUR_UOM_CD = 'Items'  THEN IR_USG.DUR_MEAS * 60 
              ELSE 0.0 END) AS DECIMAL(18,4))/60                              AS ACTL_DUR_MIN
    ,CAST(SUM(CASE WHEN IR_USG.CHRG_DUR_UOM_CD = 'Second' THEN IR_USG.CHRG_DUR_MEAS  
                   WHEN IR_USG.CHRG_DUR_UOM_CD = 'Items'  THEN IR_USG.CHRG_DUR_MEAS * 60 
              ELSE 0.0 END) AS DECIMAL(18,4))                                 AS CHRG_DUR_SEC
    ,CAST(SUM(CASE WHEN IR_USG.CHRG_DUR_UOM_CD = 'Second' THEN IR_USG.CHRG_DUR_MEAS  
                   WHEN IR_USG.CHRG_DUR_UOM_CD = 'Items'  THEN IR_USG.CHRG_DUR_MEAS * 60 
              ELSE 0.0 END) AS DECIMAL(18,4))/60                              AS CHRG_DUR_MIN
    ,SUM(ZEROIFNULL(CAST(IR_USG.TTL_DATA_VOL_NUM AS DECIMAL(18,4))/1024))     AS ACTL_VOL -- KBytes
    /*,SUM(CASE WHEN IR_USG.CHRG_DUR_UOM_CD = 'Byte' THEN CAST(IR_USG.CHRG_DUR_MEAS  AS DECIMAL(18,4))/1024 ELSE 0.0 END) AS CHRG_VOL*/
    ,SUM(CASE WHEN IR_USG.CHRG_DUR_UOM_CD = 'Byte' THEN CAST(IR_USG.CHRG_BYTE  AS DECIMAL(18,4))/1024 ELSE 0.0 END) AS CHRG_VOL
    ,CAST(SUM(IR_USG.NTWK_ACTY_CHRG_AMT) AS DECIMAL(18,4))                    AS ACTL_AMNT
    ,CAST(0 AS DECIMAL(18,4))                                                 AS SDR_AMNT
    ,CAST(SUM(IR_USG.NTWK_ACTY_CHRG_AMT) AS DECIMAL(18,4))                    AS BASE_AMNT
FROM DTPHTT.DAIL_IR_OUTB_USG_POP              AS IR_USG
LEFT JOIN DTPHTB.DWR_ACCT_CLASS_HIST          AS ACH
 ON  IR_USG.CHRGD_ACCT_ID = ACH.ACCT_ID
 AND CAST(ACH.RCRD_STRT_DT AS TIMESTAMP) <= IR_USG.NTWK_ACTY_START_DTTM
 AND CAST(ACH.RCRD_END_DT AS TIMESTAMP)  >= IR_USG.NTWK_ACTY_START_DTTM
LEFT JOIN DTPHTA.CNTRY                        AS CTHC
 ON IR_USG.TRMNG_CNTRY_ID = CTHC.CNTRY_ID
GROUP BY  1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23
);


