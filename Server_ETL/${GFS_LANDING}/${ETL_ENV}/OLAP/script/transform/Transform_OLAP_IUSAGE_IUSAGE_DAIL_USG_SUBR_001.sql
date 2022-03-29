/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_USG_SUBR_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_DAIL_USG_SUBR
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary usage postpaid daily.
#  Target Table         :  DTPHTC.IUSAGE_DAIL_USG_SUBR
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
#  1.0     Gun T.            2020-10-27         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

-- ---------------------------------------------------------------------
-- 1. Create Temporary table VOL_CDR.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_SUBR_VOL_CDR;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_SUBR_VOL_CDR -- VOL_CDR
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
(
SELECT   
       CAST(SUBSTR(NTWK_ACTY_START_DT,1,10) AS VARCHAR(10)) AS CALL_DT	   
      ,USG.DATA_DT                                          AS START_DATE            
      ,USG.CHRGD_SBSCRPN_ID  
      ,USG.PRE_PST_NOW_PMT_CD
      ,DCT.USG_SRVC_PROD_SRC_CD  
      ,DCT.CALL_TYPE_GRP
      ,DCT.CALL_NATION
      ,USG.DUR_UOM_CD
      ,MAX(USG.NTWK_ACTY_START_DT)  AS MAX_CALL_DT         
      ,SUM(USG.dur_meas )           AS  DUR_MEAS_SEC
      ,SUM(CASE WHEN USG.DUR_UOM_CD = '3'     /* SECOND */ THEN CAST(USG.DUR_MEAS AS DECIMAL(18, 4)) / 60.0000
                WHEN USG.DUR_UOM_CD = '101'   /* ITEM   */ THEN USG.DUR_MEAS
                ELSE 0 END)         AS  ACTL_DURN
      ,SUM(CASE WHEN USG.DUR_UOM_CD = '3' 
	            THEN CASE WHEN ZEROIFNULL(USG.DUR_MEAS) % 60 = 0
                          THEN CAST((ZEROIFNULL(USG.DUR_MEAS)/60) AS INTEGER)
                          ELSE CAST((ZEROIFNULL(USG.DUR_MEAS)/60) AS INTEGER) + 1
                     END
                WHEN USG.DUR_UOM_CD = '101' THEN CAST(USG.DUR_MEAS AS INTEGER)
                ELSE 0  END )       AS MOU                             
      ,SUM(USG.TTL_DATA_VOL_NUM)    AS DATA_VOL                         
FROM      DTPHTC.USG_A_USAGE_DAILY  AS USG
LEFT JOIN DTPHTA.DIM_CALL_TYPE      AS DCT
       ON DCT.USG_SRVC_PROD_ID = USG.usg_srvc_prod_id                                      
WHERE USG.DATA_DT = '${DATE_DATE}'
 -- AND COALESCE(USG.NTWK_ACTY_RERATED_IND,0) = 0
  AND USG.PRE_PST_NOW_PMT_CD IN ('1', '2') 
  AND COALESCE(DCT.USG_SRVC_PROD_NM,'XX') NOT IN ('Voice Free Call' ,'Free Short Number')
GROUP BY 1,2,3,4,5,6,7,8
);

-- ---------------------------------------------------------------------
-- 2. Create Temporary table get profile subr_logic, access_method_id
-- ---------------------------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_SUBR_SUM_T01;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_SUBR_SUM_T01
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT
        USG.CALL_DT
       ,USG.START_DATE                    AS DT
       ,CASE WHEN USG.CHRGD_SBSCRPN_ID IS NULL THEN -1 ELSE USG.CHRGD_SBSCRPN_ID END    AS SBSCRPN_ID
       ,CASE WHEN SL.SUBR_ID IS NULL THEN -1 ELSE SL.SUBR_ID END AS SUBR_ID
       ,SL.ACCT_ID
       ,SL.MSISDN
       ,CASE WHEN USG.PRE_PST_NOW_PMT_CD IS NULL THEN '0' ELSE '1' END AS ACCT_TYPE_CD
       ,ACH.CLSSFCN_TYP_CD                AS ACCT_CLASS_CD
       ,USG.MAX_CALL_DT
       ,USG.CHRGD_SBSCRPN_ID
       ,USG.PRE_PST_NOW_PMT_CD
       ,USG.CALL_TYPE_GRP
       ,USG.CALL_NATION
       ,USG.MOU
       ,USG.ACTL_DURN
       ,USG.DATA_VOL
FROM DTPHTT.IUSAGE_DAIL_USG_SUBR_VOL_CDR AS USG
LEFT JOIN DTPHTC.SBSCRPN_LOGIC                AS SL
    ON USG.CHRGD_SBSCRPN_ID = SL.CURR_SBSCRPN_ID
LEFT JOIN DTPHTB.DWR_ACCT_CLASS_HIST          AS ACH
    ON  SL.ACCT_ID = ACH.ACCT_ID
    AND ACH.RCRD_STRT_DT  <= '${DATE_DATE} 23:59:59'
    AND ACH.RCRD_END_DT   >= '${DATE_DATE} 23:59:59'
);

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_SUBR_SUM;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_SUBR_SUM
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT
        USG.CALL_DT
       ,USG.DT
       ,USG.SBSCRPN_ID
       ,USG.SUBR_ID
       ,USG.ACCT_ID
       ,USG.MSISDN
       ,USG.ACCT_TYPE_CD
       ,USG.ACCT_CLASS_CD
       ,SUB.SUBR_TYPE                     AS SBSCRPN_CLASS_CD
       ,AMST.spcl_type_cd                 AS SIM_SPCL_TYPE_CD
       ,CASE WHEN USG.PRE_PST_NOW_PMT_CD IS NULL
                THEN CASE WHEN SIM.SEGMENT_NM IS NULL
                                THEN 'Mass SIM'
                                ELSE SIM.SEGMENT_NM
                         END
                ELSE 'Mass SIM'
        END AS SIM_TYPE
       ,MAX(USG.MAX_CALL_DT) AS MAX_CALL_DT
       ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'Voice' AND USG.CALL_NATION = 'Domestic' THEN  USG.MOU  ELSE 0.00  END ) AS VC_DOM_MOU
       ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'Voice' AND USG.CALL_NATION = 'International' THEN  USG.MOU  ELSE 0.00  END ) AS VC_IDD_MOU
       ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'Voice' AND USG.CALL_NATION = 'Roaming'  THEN USG.MOU  ELSE 0.00  END ) AS VC_IR_MOU
       ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'Voice' AND USG.CALL_NATION = 'Domestic' THEN  USG.ACTL_DURN  ELSE 0.00  END ) AS VC_DOM_ACTL_DURN
       ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'Voice' AND USG.CALL_NATION = 'International' THEN  USG.ACTL_DURN  ELSE 0.00  END ) AS VC_IDD_ACTL_DURN
       ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'Voice' AND USG.CALL_NATION = 'Roaming'  THEN USG.ACTL_DURN  ELSE 0.00  END ) AS VC_IR_ACTL_DURN
       ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'  AND USG.CALL_NATION = 'Domestic' THEN CAST(USG.DATA_VOL AS DECIMAL(38,4)) ELSE CAST(0.0000 AS DECIMAL(38,4)) END) AS DATA_DOM_VOL
       ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'  AND USG.CALL_NATION = 'Roaming'  THEN CAST(USG.DATA_VOL AS DECIMAL(38,4)) ELSE CAST(0.0000 AS DECIMAL(38,4)) END) AS DATA_IR_VOL
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_SUBR_SUM_T01 AS USG
LEFT JOIN DTPHTB.DWR_CCB_CS_SUBR_PCN          AS SUB
    ON USG.CHRGD_SBSCRPN_ID = SUB.SBSCRPN_ID
LEFT JOIN DTPHTB.DWR_MSISDN_SIM_SPECIAL_TYPE_HIST AS AMST
    ON  SUB.SUBR_NUMB = AMST.MSISDN
    AND USG.MAX_CALL_DT >= AMST.RCRD_STRT_DT
    AND USG.MAX_CALL_DT <= AMST.RCRD_END_DT
LEFT JOIN DTPHTA.DIM_SIM_SPCL_TYPE                AS SIM
    ON AMST.spcl_type_cd = SIM.SIM_SPCL_TYPE_CD
GROUP BY 1,2,3,4,5,6,7,8,9,10,11
);

-- ---------------------------------------------------------------------
-- 3. INSERT TO READY TABLE. DTPHTT.DAIL_USG_SUBR_IUSAGE
-- ---------------------------------------------------------------------

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     DT
    ,CALL_DT
    ,SUBR_ID
    ,SBSCRPN_ID
    ,ACCT_ID
    ,MSISDN
    ,ACCT_TYPE_CD
    ,ACCT_CLASS_CD
    ,SBSCRPN_CLASS_CD
    ,SIM_SPCL_TYPE_CD
    ,SIM_TYPE
    ,MAX_CALL_DT
    ,VC_DOM_MOU
    ,VC_IDD_MOU
    ,VC_IR_MOU
    ,VC_DOM_ACTL_DURN
    ,VC_IDD_ACTL_DURN
    ,VC_IR_ACTL_DURN              
    ,DATA_DOM_VOL
    ,DATA_IR_VOL
-- processing columns.
    ,REC_START_DT
    ,REC_END_DT
    ,REC_DELETED_FLAG
    ,CTL_ID
    ,INS_PROC_NAME
    ,INS_TXF_BATCHID
    ,UPD_PROC_NAME
    ,UPD_TXF_BATCHID
    ,PROCESS_NAME
    ,EXECUTION_ID
    ,BUSINESS_DATE
)
SELECT 
     CAST(DT AS VARCHAR(10))
    ,CALL_DT
    ,CAST(SUBR_ID AS VARCHAR(19))
    ,CAST(SBSCRPN_ID AS VARCHAR(19))
    ,CAST(ACCT_ID AS VARCHAR(19))
    ,CAST(MSISDN AS VARCHAR(15))
    ,CAST(ACCT_TYPE_CD AS VARCHAR(19))
    ,CAST(ACCT_CLASS_CD AS CHAR(1)) 
    ,CAST(SBSCRPN_CLASS_CD AS CHAR(1))
    ,CAST(SIM_SPCL_TYPE_CD AS VARCHAR(5))
    ,CAST(SIM_TYPE AS VARCHAR(20))
    ,CAST(MAX_CALL_DT AS TIMESTAMP)
    ,CAST(VC_DOM_MOU AS DECIMAL(18,4))
    ,CAST(VC_IDD_MOU AS DECIMAL(18,4))
    ,CAST(VC_IR_MOU AS DECIMAL(18,4))
    ,CAST(VC_DOM_ACTL_DURN AS DECIMAL(18,4))
    ,CAST(VC_IDD_ACTL_DURN AS DECIMAL(18,4))
    ,CAST(VC_IR_ACTL_DURN AS DECIMAL(18,4))
    ,DATA_DOM_VOL
    ,DATA_IR_VOL
-- processing columns.
    ,to_timestamp('${DATE_DATE} 00:00:00','yyyy-MM-dd HH:mm:ss') AS REC_START_DT
    ,to_timestamp('9999-12-31 23:59:59','yyyy-MM-dd HH:mm:ss')   AS REC_END_DT
    ,CAST(0 AS INT)                             AS REC_DELETED_FLAG
    ,cast(NULL AS CHAR(10))                     AS CTL_ID
    ,cast('${PROCESS_NAME}' AS CHAR(30))        AS INS_PROC_NAME
    ,0                                          AS INS_TXF_BATCHID
    ,CAST(NULL AS CHAR(30))                     AS UPD_PROC_NAME
    ,CAST(NULL AS INT)                          AS UPD_TXF_BATCHID
    ,CAST('${PROCESS_NAME}' AS varchar(600))    AS PROCESS_NAME
    ,CAST(${EXECUTION_ID}   AS varchar(19))     AS EXECUTION_ID
    ,CAST('${DATE_DATE}' AS VARCHAR(10))        AS BUSINESS_DATE
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_SUBR_SUM
;
