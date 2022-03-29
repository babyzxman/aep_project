/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_CLSTR_DAIL_USG_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_CLSTR_DAIL_USG
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary Cluster Daily Usage[CLSTR_DAIL_USG].
#  Target Table         :  DTPHTC.CLSTR_DAIL_USG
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
#  1.0     Gun T.            2020-10-19         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

--**************************************************************************************--
-- 1. Create lookup call type.
--**************************************************************************************--
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_CLSTR_DAIL_USG_CALL_TYPE;

CREATE TABLE ${DB_STAGE}.IUSAGE_CLSTR_DAIL_USG_CALL_TYPE
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
(
  SELECT DCT.USG_SRVC_PROD_ID
        ,CASE WHEN UPPER(DCT.CALL_TYPE_CAT) = 'VOICE' THEN 'VOICE' ELSE 'DATA' END USG_TYPE
  FROM ${DB_AGG}.DIM_CALL_TYPE AS DCT
  WHERE DCT.SRC_FLAG = 'U'
  AND ( (UPPER(DCT.CALL_TYPE_CAT) = 'VOICE' AND DCT.USG_SRVC_PROD_SRC_CD NOT IN ('1108' , '220') AND DCT.CALL_NATION = 'Domestic')
        OR
        (UPPER(DCT.CALL_TYPE_CAT) = 'NON-VOICE' AND UPPER(DCT.CALL_TYPE_GRP) = 'DATA' AND UPPER(DCT.CALL_TYPE_AREA) = 'BASIC CALL TYPES')
      )
 );

--**************************************************************************************--
-- 2. Summary usage by subr.
--**************************************************************************************--
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_CLSTR_DAIL_USG_SUM;

CREATE TABLE ${DB_STAGE}.IUSAGE_CLSTR_DAIL_USG_SUM -- VOL_CLSTR_DAIL_USG
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
(
 SELECT
     USG.NTWK_ACTY_START_DT                       AS DAY_ID
    ,COALESCE(SL.SUBR_ID,USG.CHRGD_SBSCRPN_ID,-1) AS SUBR_ID
    ,USG.CHRGD_SBSCRPN_ID                         AS SBSCRPN_ID
    ,USG.PRE_PST_NOW_PMT_CD                       AS ACCT_TYPE_CD  /* 0:Prepaid, 1: Postpaid */
    ,USG.COMP_CD
	,SUM(CASE WHEN USG.DUR_UOM_CD = 'Second' AND DCT.USG_TYPE = 'VOICE' THEN
			(CASE WHEN COALESCE(USG.DUR_MEAS,0) % 60 = 0 THEN 
                   CAST((COALESCE(USG.DUR_MEAS,0)/60) AS INTEGER)					
				 ELSE 
                    CASE WHEN COALESCE(USG.DUR_MEAS,0) >= 0 THEN CAST(TRUNC(COALESCE(USG.DUR_MEAS,0)/60) AS INTEGER) + 1
                         ELSE (CAST(TRUNC(ABS(COALESCE(USG.DUR_MEAS,0))/60) AS INTEGER) + 1)*-1
                    END
				END)
			 WHEN USG.DUR_UOM_CD = 'Items' AND DCT.USG_TYPE = 'VOICE' THEN
		          CAST(USG.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_ACTL_DUR_MOU
    ,SUM(CASE WHEN DCT.USG_TYPE = 'DATA' THEN USG.TTL_DATA_VOL_NUM / (1024*1024.0) ELSE CAST(0.0 AS DECIMAL(18,4)) END) AS DATA_ACTL_VOL_MB
 FROM  ${DB_COMMON}.USG_A_USAGE_DAILY  AS USG
 INNER JOIN ${DB_STAGE}.IUSAGE_CLSTR_DAIL_USG_CALL_TYPE AS DCT
   ON USG.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID
 LEFT JOIN ${DB_COMMON}.SBSCRPN_LOGIC AS SL
   ON USG.CHRGD_SBSCRPN_ID = SL.CURR_SBSCRPN_ID
 WHERE USG.DATA_DT = '${DATE_DATE}'
   AND COALESCE(USG.NTWRK_ACTY_RERATED_IND,0) = 0
   AND ADJUSTMENT_FLAG = 0
GROUP BY 1,2,3,4,5
);

-- INSERT TO RTG: DTPHTT.CLSTR_DAIL_USG_IUSAGE
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
  DAY_ID
 ,SUBR_ID
 ,SBSCRPN_ID
 ,ACCT_TYPE_CD
 ,COMP_CD
 ,VC_DOM_OUTG_ACTL_DUR_MOU
 ,DATA_OUTG_ACTL_VOL_MB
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
  cast(DAY_ID       AS varchar(20))          AS DAY_ID
 ,cast(SUBR_ID      AS bigint)               AS SUBR_ID
 ,cast(SBSCRPN_ID   AS bigint)               AS SBSCRPN_ID
 ,cast(ACCT_TYPE_CD AS bigint)               AS ACCT_TYPE_CD
 ,cast(COMP_CD      AS varchar(2))           as COMP_CD
 ,cast(VC_ACTL_DUR_MOU as decimal(18,4))     AS VC_DOM_OUTG_ACTL_DUR_MOU
 ,cast(DATA_ACTL_VOL_MB as decimal(18,4))    AS DATA_OUTG_ACTL_VOL_MB
 ,cast('${DATE_DATE} 00:00:00' as timestamp) AS REC_START_DT
 ,cast('9999-12-31 23:59:59' as timestamp)   AS REC_END_DT
 ,0                                          AS REC_DELETED_FLAG
 ,cast('0'         AS varchar(10))           AS CTL_ID
 ,cast('${PROCESS_NAME}' AS varchar(30))     AS INS_PROC_NAME
 ,${EXECUTION_ID}                            AS INS_TXF_BATCHID
 ,NULL                                       AS UPD_PROC_NAME
 ,NULL                                       AS UPD_TXF_BATCHID
 ,cast('${PROCESS_NAME}' AS varchar(100))    AS PROCESS_NAME
 ,cast(${EXECUTION_ID}   AS bigint)          AS EXECUTION_ID
 ,cast('${DATE_DATE}' AS varchar(10))	     AS BUSINESS_DATE
FROM ${DB_STAGE}.IUSAGE_CLSTR_DAIL_USG_SUM
;
