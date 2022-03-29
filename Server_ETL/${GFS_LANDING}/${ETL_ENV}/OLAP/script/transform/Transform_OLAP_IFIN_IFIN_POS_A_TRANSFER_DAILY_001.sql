/* #######################################################################
#  Script        :  Transform_OLAP_IFIN_IFIN_POS_A_TRANSFER_DAILY_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  IFIN_POS_A_TRANSFER_DAILY
#  Team          :  BI
#  Developer     :  Puvadee.I 
#  SA            :  Kosin Yodped
#  Description   :  Postpaid Balance Transfer
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Impala for Preparing T3
#  Target Table  :  DTPHTT.FINANCE_A_TRANSFER_DAILY_POS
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
#  1.0       Puvade I.        2020-10-05         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */ 
SET MEM_LIMIT=10gb;

REFRESH ${DB_ODS}.DWO_CBS_CDR_OMGR;

DROP TABLE IF EXISTS ${DB_STAGE}.FINANCE_A_TRANSFER_DAILY_POS ; 

CREATE TABLE ${DB_STAGE}.FINANCE_A_TRANSFER_DAILY_POS (
  TRNF_TMSTMP STRING
  ,BLLNG_CYCL_ID STRING
  ,BLLNG_ACCT_ID STRING
  ,ACCT_ID STRING
  ,MSISDN STRING
  ,TRNFRRR_MSISDN STRING
  ,TRNFRRE_MSISDN STRING
  ,SUBR_TYPE STRING
  ,USG_SRVC_TYPE_CD STRING
  ,BLLNG_PRMRY_OFFRNG_ID STRING
  ,CBS_OFFER_ID STRING
  ,VLDY_DYS_ADD STRING
  ,APPLCN_CD STRING
  ,CRTD_BY STRING
  ,TRNF_TYPE_CD STRING
  ,TRNF_TYPE_DESC STRING
  ,TRNF_PRICE_SELL DECIMAL(38,4)
  ,NO_OF_TXN INT
  ,TRNF_AMT DECIMAL(38,4)
  ,TRNF_FEE_AMT DECIMAL(38,4)
  ,TRNF_TAX_AMT DECIMAL(38,4)
  ,COMP_CD STRING
)
PARTITIONED BY (DAY_ID STRING )
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
 STORED AS PARQUET ; 

REFRESH ${DB_STAGE}.FINANCE_A_TRANSFER_DAILY_POS;

/*######################################################################################
  Postpaid Balance Transfer
#######################################################################################*/

--INSERT INTO ${DB_STAGE}.FINANCE_A_TRANSFER_DAILY_POS 
REFRESH ${DB_STAGE}.${RTG_TABLE_NAME};
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
--PARTITION (DAY_ID = '${DATE_DATE}')
SELECT  
    MGR.TIMESTAMPX AS TRNF_TMSTMP 
	,NVL(MGR.BILLCYCLEID, CONCAT(LEFT(MGR.TIMESTAMPX , 6),'99')) AS BLLNG_CYCL_ID
	,CAST(MGR.ACCOUNTKEY AS STRING) AS BLLNG_ACCT_ID
	,MGR.ACCOUNTID AS ACCT_ID 
	,MGR.CHARGINGPARTYNUMBER AS MSISDN
	,MGR.CHARGINGPARTYNUMBER AS TRNFRRR_MSISDN   
	,MGR.OTHERPARTYNUMBER AS TRNFRRE_MSISDN  
	,'Postpaid' AS SUBR_TYPE
	,CAST(MGR.USAGESERVICETYPE AS STRING) AS USG_SRVC_TYPE_CD
	,CASE WHEN  LENGTH(MGR.PrimaryOfferCode) > 1 
		THEN CONCAT(SUBSTR( MGR.PRIMARYOFFERCODE, INSTR (MGR.PRIMARYOFFERCODE, '_' )+1 ,2)
		,SUBSTR( MGR.PRIMARYOFFERCODE,1 ,INSTR ( MGR.PRIMARYOFFERCODE  , '_' )-1 ) )
	END AS BLLNG_PRMRY_OFFRNG_ID 
	,NVL(MGR.OFFERID,'') AS CBS_OFFER_ID
	,NVL(CAST(MGR.VALIDDAYADDED AS STRING),'') AS VLDY_DYS_ADD  
	,regexp_extract(upper(MGR.LOGID),'([[:upper:]]+)(\\\\d+)',1 ) AS APPLCN_CD
	,NVL(MGR.OPERATORID,'') AS CRTD_BY 
	,CAST(MGR.REQUESTACTION AS STRING) AS TRNF_TYPE_CD 
	,CASE WHEN MGR.REQUESTACTION = 0 THEN 'Outgoing Transfer' ELSE 'Incoming Transfer' END   AS TRNF_TYPE_DESC
	,CAST(ZEROIFNULL(MGR.TRANFERAMOUNT/10000.0000) AS DECIMAL(38,4)) AS TRNF_PRICE_SELL
	,CAST(COUNT(*) AS INT) AS NO_OF_TXN   
	,CAST(SUM(ZEROIFNULL(MGR.TRANFERAMOUNT)/10000.0000) AS DECIMAL(38,4)) AS TRNF_AMT  
	,CAST(SUM(ZEROIFNULL(MGR.TRANSITIONFEE)/10000.0000) AS DECIMAL(38,4)) AS TRNF_FEE_AMT  
	,CAST(SUM(MGR.TRANSFERTAXAMOUNT/10000.0000) AS DECIMAL(38,4)) AS TRNF_TAX_AMT 
	,MGR.COMP_CD AS COMP_CD	
  ,'${DATE_DATE}' AS DAY_ID
FROM ${DB_ODS}.DWO_CBS_CDR_OMGR AS MGR
WHERE MGR.FILE_DATE = '${DATE_DATE}'
AND MGR.USAGESERVICETYPE  IN (3940 , 3920) 
AND MGR.REQUESTACTION = 0
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,22 ; 

REFRESH ${DB_STAGE}.${RTG_TABLE_NAME};

