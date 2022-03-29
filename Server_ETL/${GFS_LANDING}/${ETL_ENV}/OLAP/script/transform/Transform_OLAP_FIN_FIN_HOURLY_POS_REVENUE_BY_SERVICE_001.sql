/* #######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_HOURLY_POS_REVENUE_BY_SERVICE_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  FIN_HOURLY_POS_REVENUE_BY_SERVICE
#  Team          :  BI
#  Developer     :  Sasipin S.
#  SA            :  Kosin
#  Description   :
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Vertica for Preparing T3
#  Target Table  :  DTPVTA.HOURLY_POS_REVENUE_BY_SERVICE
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sasipin S.     2021-06-18         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */


------GET DATA FROM IMPALA
DROP TABLE IF EXISTS ${DB_STAGE}.HOURLY_POS_REVENUE_BY_SERVICE;

CREATE EXTERNAL TABLE ${DB_STAGE}.HOURLY_POS_REVENUE_BY_SERVICE
(
        DAY_ID VARCHAR(10),
	HOURLY_ID VARCHAR(50),
        CDR_TYPE VARCHAR(20),
        USG_SRVC_TYPE_CD INTEGER,
        NO_OF_TRANS INTEGER,
        REVN_AMNT DECIMAL(22,4),
        DEBT_AMNT DECIMAL(22,4),
        BUSINESS_DATE VARCHAR(10)
)
 AS
COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/HOURLY_POS_REVENUE_BY_SERVICE/*/*.parq'
PARQUET (hive_partition_cols='business_date',allow_no_match='true') ;


CREATE LOCAL TEMPORARY TABLE TEMP_HOURLY_POS_REVENUE_BY_SERVICE ON COMMIT PRESERVE ROWS AS
SELECT
        CAST(DAY_ID AS DATE) AS DAY_ID
	,HOURLY_ID::INT
        ,CDR_TYPE
	,USG_SRVC_TYPE_CD::INT		
	,NO_OF_TRANS
        ,REVN_AMNT
        ,DEBT_AMNT
	,CAST(BUSINESS_DATE AS DATE) AS BUSINESS_DATE
FROM ${DB_STAGE}.HOURLY_POS_REVENUE_BY_SERVICE;


-----GET DATA FROM
INSERT INTO  TEMP_HOURLY_POS_REVENUE_BY_SERVICE
SELECT
        DAY_ID
	,HOUR (CHRG_TMSTMP)::INT AS HOURLY_ID
        ,case WHEN substring(OFFRNG_ID,1,3) = '021' THEN 'MAIN-FEE' else 'TOPPING-FEE' end AS CDR_TYPE
        ,USG_SRVC_TYPE_CD::INT AS USG_SRVC_TYPE_CD
        ,SUM(NO_OF_TXN) AS NO_OF_TRANS
        ,SUM(CHRG_AMT) AS REVN_AMNT
        ,0 AS DEBT_AMNT
        ,DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM ${DB_COMMON}.FINANCE_A_CHARGE_DAILY
where SUBR_TYPE = 'Postpaid'
and DAY_ID BETWEEN DATE '${PREV_DATE_DATE[2]}' AND DATE '${DATE_DATE}'
and CHRG_AMT <> 0
GROUP BY 1,2,3,4 ;


-------DELETE DATA FROM TARGET 
SELECT DROP_PARTITIONS('${DB_COMMON}.HOURLY_POS_REVENUE_BY_SERVICE', (DATE'${DATE_DATE}'- 2),'${DATE_DATE}','true');
SELECT PARTITION_TABLE('${DB_COMMON}.HOURLY_POS_REVENUE_BY_SERVICE');


--------INSERT INTO READY TO TARGET TABLE
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT
        DAY_ID
	,HOURLY_ID
        ,CDR_TYPE
        ,USG_SRVC_TYPE_CD
        ,NO_OF_TRANS
        ,REVN_AMNT
        ,DEBT_AMNT 
        ,DAY_ID AS BUSINESS_DATE
FROM TEMP_HOURLY_POS_REVENUE_BY_SERVICE;
