/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_BS_USG_CSITE_WEEK_USAGE_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_BS_USG_CSITE_WEEK_USAGE
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary usage postpaid daily.
#  Target Table         :  DTPVTC.BS_USG_CSITE_WEEK_USAGE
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
#  1.0     Thanyalak S.            2021-03-10         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_BS_USG_CSITE_WEEK_USAGE;

CREATE TABLE ${DB_STAGE}.IUSAGE_BS_USG_CSITE_WEEK_USAGE
AS
(
  SELECT
       NARU.CHRGD_SBSCRPN_ID    AS CHRGD_SBSCRPN_ID
      ,NARU.CALL_TYPE_GRP       AS CALL_TYPE_GRP
      ,NARU.ORIGNG_CELL_SITE_ID AS CELL_SITE_ID
      ,CAST(NARU.PRE_PST_NOW_PMT_CD AS INT)  AS PRE_PST_NOW_PMT_CD
      ,SUM(NCALL)               AS SUM_USG
      ,SUM(CASE WHEN NARU.DUR_UOM_CD = 'Second' THEN (
                            CASE WHEN NARU.DUR_MEAS % 60 = 0
                            THEN CAST(TRUNC(NARU.DUR_MEAS / 60) AS INTEGER)
                            ELSE CAST(TRUNC(NARU.DUR_MEAS / 60) AS INTEGER) + 1 END)
                WHEN NARU.DUR_UOM_CD = 'Items' THEN CAST(NARU.DUR_MEAS AS DECIMAL(38,6))
                            ELSE 0 END) AS SUM_MOU
      ,SUM(CASE WHEN NARU.DUR_UOM_CD = 'Second' THEN CAST(NARU.DUR_MEAS/60 AS DECIMAL(38,6))
                WHEN NARU.DUR_UOM_CD = 'Items' THEN CAST(NARU.DUR_MEAS AS DECIMAL(38,6))
                            ELSE 0 END) AS SUM_DURN
      ,SUM(CASE WHEN NARU.CALL_NATION = 'Domestic' THEN ZEROIFNULL(NARU.TTL_DATA_VOL_NUM) ELSE 0 END) AS SUM_VOL
      ,SUM(ZEROIFNULL(NARU.NTWK_ACTY_CHRG_AMT_MAIN))           AS SUM_REVENUE
  FROM  ${DB_COMMON}.USG_A_USAGE_DAILY     AS NARU
  WHERE NARU.CALL_NATION   IN ('Domestic', 'International')
    AND NARU.CALL_TYPE_GRP IN ('Voice', 'DATA')
   -- Condition: focus source from css only, exclude md source.
   -- AND NARU.process_name like 'cbs%'
    AND NARU.NTWK_ACTY_START_DT BETWEEN '${PREV_DATE_DATE[6]}' AND '${DATE_DATE}'
    AND NARU.DATA_DT            BETWEEN '${PREV_DATE_DATE[6]}' AND '${NEXT_DATE_DATE[1]}'
  GROUP BY 1,2,3,4
 );

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	chrgd_sbscrpn_id,
	call_type_grp,
	cell_site_id,
	pre_pst_now_pmt_cd,
	sum_usg,
	sum_mou,
	sum_durn,
	sum_vol,
	sum_revenue,
    BUSINESS_DATE
    --EXECUTION_ID,
    --PROCESS_NAME,
    --dw_last_update_time
 )
SELECT 
	chrgd_sbscrpn_id,
	call_type_grp,
	cell_site_id,
	pre_pst_now_pmt_cd,
	sum_usg,
	sum_mou,
	sum_durn,
	sum_vol,
	sum_revenue,
    CAST('${DATE_DATE}' as VARCHAR(10)) AS BUSINESS_DATE
FROM ${DB_STAGE}.IUSAGE_BS_USG_CSITE_WEEK_USAGE  AS USG

/*
CREATE TABLE dtphtA.BS_USG_CSITE_WEEK_USAGE (
	chrgd_sbscrpn_id DECIMAL(38,4),
	call_type_grp VARCHAR(200),
	cell_site_id VARCHAR(50),
	pre_pst_now_pmt_cd INT,
	sum_usg DECIMAL(38,4),
	sum_mou DECIMAL(38,6),
	sum_durn DECIMAL(38,6),
	sum_vol DECIMAL(38,4),
	sum_revenue DECIMAL(38,4),
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    dw_last_update_time timestamp
)
PARTITIONED BY (
  BUSINESS_DATE VARCHAR(10)
)
STORED AS PARQUET;

CREATE TABLE dtpvtA.BS_USG_CSITE_WEEK_USAGE (
	chrgd_sbscrpn_id DECIMAL(38,4),
	call_type_grp VARCHAR(200),
	cell_site_id VARCHAR(50),
	pre_pst_now_pmt_cd INT,
	sum_usg DECIMAL(38,4),
	sum_mou DECIMAL(38,6),
	sum_durn DECIMAL(38,6),
	sum_vol DECIMAL(38,4),
	sum_revenue DECIMAL(38,4),
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    dw_last_update_time timestamp(0),
    BUSINESS_DATE date not null
)
PARTITION BY (BS_USG_CSITE_WEEK_USAGE.BUSINESS_DATE);
*/
