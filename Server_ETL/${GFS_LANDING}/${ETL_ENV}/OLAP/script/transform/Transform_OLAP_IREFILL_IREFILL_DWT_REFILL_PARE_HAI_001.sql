/*#######################################################################
#  Script          :  Transform_OLAP_IREFILL_IREFILL_DWT_REFILL_PARE_HAI_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  IREFILL_DWT_REFILL_PARE_HAI.sql (IMPALA)
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Wilai P.
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPHTT.DWT_REFILL_PARE_HAI
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#      [Fix Schema]   =  dtpv2htb 
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Apicharn.L            2020-11-25      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
--Step 1 : Set Memory and Drop Temp Table--
SET MEM_LIMIT=20gb;

REFRESH ${DB_COMMON}.usg_a_usage_daily;

DROP TABLE IF EXISTS ${DB_STAGE}.DWT_REFILL_PARE_HAI ;

--Step 2 : Create Temp Table--
CREATE TABLE IF NOT EXISTS ${DB_STAGE}.DWT_REFILL_PARE_HAI
(
START_DATE STRING,
SBSCRPN_ID DECIMAL(38,4),
ACCT_ID VARCHAR(50),
ACCS_METH_ID VARCHAR(66),
CO_TYPE_CD VARCHAR(2),
PARE_HAI_CNT INTEGER,
PARE_HAI_AMT DECIMAL(18,4)
)PARTITIONED BY ( DATE_ID STRING )
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;

REFRESH ${DB_STAGE}.DWT_REFILL_PARE_HAI;

--Step 3 : Insert Data To Table--
REFRESH ${DB_STAGE}.${RTG_TABLE_NAME};
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT      
       UUD.NTWK_ACTY_START_DT AS START_DATE
      ,UUD.chrgd_sbscrpn_id      AS SBSCRPN_ID  
      ,UUD.chrgd_acct_id  AS ACCT_ID
      ,UUD.chrgd_accs_meth_id       AS ACCS_METH_ID  
            ,CAST(UUD.COMP_CD AS VARCHAR(2)) AS CO_TYPE_CD
      ,CAST(SUM (UUD.ncall ) AS INT) AS PARE_HAI_CNT
      ,CAST(SUM(UUD.ntwk_acty_chrg_amt ) AS DECIMAL(18,4)) AS PARE_HAI_AMT
      ,'${DATE_DATE}' AS DATE_ID
FROM   ${DB_COMMON}.usg_a_usage_daily  UUD
WHERE  UUD.trmng_accs_meth_id = 'dw*nBAM'
       AND  UUD.data_dt = '${DATE_DATE}' 
GROUP BY 1,2,3,4,5;

REFRESH ${DB_STAGE}.${RTG_TABLE_NAME};

