-- ======================================================================================================================
-- Script Name    : Transform_OLAP_USAGE_USAGE_WEEK_PSSG_IMPCT_SUBR_CELL_SITE_001.sql
-- Project        : BNIC Dashboard – DTAC Passing impact sub
-- Area           :
-- Source table   : ${DB_ODS}.TRU_DIM_PROD_TOL
--                  ${DB_ODS}.TRU_FCT_INVC
--                  ${DB_ODS}.TRU_DIM_PROD_EXT
--                  ${DB_ODS}.TRU_DIM_MOOC_AREA
-- Target table   : ${DB_AGG}.FCT_PERF_DAILY
--
-- VARIABLE ${DB_RUNNING}  -> VERTICA
-- VARIABLE ${DB_STAGE}    -> EDWTMP
-- VARIABLE ${DB_ODS}      -> ${DB_ODS}
-- VARIABLE ${DB_AGG}      -> ${DB_AGG}
--
-- Author         : Naruebej H.
-- Change History :
-- Change Date  Changed By Change Description
-- -----------  ------------------------------------------------------------------------------------------------------
-- 09-04-2025   Naruebej H.   Create Version 1.0 for Prepaid Active Caller 30D Rolling : DTAC
-- =====================================================================================================================

------------------------------------------------------------------------------------------
--
------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.H2V_PSSG_IMPCT_SUBR_CELL_SITE;

CREATE EXTERNAL TABLE ${DB_STAGE}.H2V_PSSG_IMPCT_SUBR_CELL_SITE (
  periodid VARCHAR(50),
  wkid int,
  hr_id VARCHAR(10),
  cell_site_nm VARCHAR(100),
  dLEVEL  VARCHAR(100),
  passing_impact_sub FLOAT
)
AS COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/iusage_pssg_impct_subr_cell_site/*.parq' PARQUET;

CREATE TABLE ${DB_STAGE}.TMP_PSSG_IMPCT_SUBR_CELL_SITE
AS (
SELECT *
FROM ${DB_STAGE}.H2V_PSSG_IMPCT_SUBR_CELL_SITE
);

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
PERIOD_ID,
WEEK_ID,
HOUR_ID,
CELL_SITE_NM,
DATA_LEVEL,
PASSING_IMPACT_SUB,
BUSINESS_DATE
)
SELECT
periodid,
wkid,
hr_id,
cell_site_nm,
dLEVEL,
passing_impact_sub,
'${DATE_DATE}'
FROM ${DB_STAGE}.TMP_PSSG_IMPCT_SUBR_CELL_SITE
;

DROP TABLE ${DB_STAGE}.TMP_PSSG_IMPCT_SUBR_CELL_SITE;
