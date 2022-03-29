/* #######################################################################
#  Script        :  Transform_OLAP_IUSAGE_IUSAGE_MNTH_BILL_USAG_DETL_003.sql
#  Project       :  DTAC - AEP
#  Process name  :  IUSAGE_MNTH_BILL_USAG_DETL
#  Team          :  BI
#  Developer     :  Sunisa N.
#  SA            :
#  Description   :  Prepare cdr bill usage
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Impala for Preparing T3
#  Target Table  :  DTPHTT.IUSAGE_MNTH_BILL_USAG_DETL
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
#  1.0       Sunisa N.        2021-03-08        Initial Version
#  ---------------------------------------------------------------------
######################################################################## */

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_MNTH_BILL_USAG_DETL_T03;
CREATE TABLE ${DB_STAGE}.IUSAGE_MNTH_BILL_USAG_DETL_T03
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS (
SELECT --USG.CHRGD_ACCT_ID AS ACCT_ID
       USG.PRIMARY_ACCT_ID AS ACCT_ID
      ,MIN(USG.NTWK_ACTY_START_DTTM) AS START_NTWK_ACTY_DTTM	 
      ,MAX(USG.NTWK_ACTY_START_DTTM) AS END_NTWK_ACTY_DTTM		 
FROM  ${DB_STAGE}.IUSAGE_MNTH_BILL_USAG_DETL_T01  AS USG
--FROM  ${DB_STAGE}.IUSAGE_MNTH_BILL_USAG_DETL_T02  AS USG
GROUP BY 1
);

SELECT COUNT(*) FROM ${DB_STAGE}.IUSAGE_MNTH_BILL_USAG_DETL_T03;
REFRESH ${DB_STAGE}.IUSAGE_MNTH_BILL_USAG_DETL_T03;

