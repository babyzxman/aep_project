/* #######################################################################
#  Script        :  Transform_OLAP_IMINING_IMINING_BS_INTR_BAL_IVR_MNTH_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  IMINING_BS_INTR_BAL_IVR_MNTH
#  Team          :  BI
#  Developer     :  Sunisa N.
#  SA            :  
#  Description   :  Prepare voice fee call usage
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Impala for Preparing T3
#  Target Table  :  DTPHTT.IMINING_BS_INTR_BAL_IVR_MNTH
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sunisa N.        2021-02-24         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */ 
SET MEM_LIMIT=10gb;

DROP TABLE IF EXISTS ${DB_STAGE}.IMINING_BS_INTR_BAL_IVR_MNTH ; 

CREATE TABLE ${DB_STAGE}.IMINING_BS_INTR_BAL_IVR_MNTH
(
       NTWRK_ACTVTY_ID STRING
      ,CHRGD_SBSCRPN_ID DECIMAL(38,4)
      ,TRMNG_ACCS_METH_ID STRING
) 
PARTITIONED BY (KEY_MNTH STRING )
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
 STORED AS PARQUET ;

-----------------------------------------------------------
-- INSERT TO TARGET TABLE
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       NTWRK_ACTVTY_ID
      ,CHRGD_SBSCRPN_ID
      ,TRMNG_ACCS_METH_ID
      ,KEY_MNTH
)
SELECT NTWRK_ACTVTY_ID
      ,CHRGD_SBSCRPN_ID
      ,TRMNG_ACCS_METH_ID
      ,'${MONTH_ID}' AS KEY_MNTH
FROM  ${DB_COMMON}.USG_A_USAGE_DAILY
WHERE USG_SRVC_PROD_ID = '1108'
AND   NTWK_ACTY_START_DTTM BETWEEN CAST('${MONTH_FDATE} 00:00:00' AS TIMESTAMP) AND CAST('${MONTH_LDATE} 23:59:59' AS TIMESTAMP)
AND   CHRGD_SBSCRPN_ID IS NOT NULL ;

