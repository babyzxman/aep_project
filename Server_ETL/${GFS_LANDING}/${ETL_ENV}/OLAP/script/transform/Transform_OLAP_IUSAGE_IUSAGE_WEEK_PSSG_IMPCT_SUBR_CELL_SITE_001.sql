-- ======================================================================================================================
-- Script Name    : Transform_OLAP_IUSAGE_IUSAGE_WEEK_PSSG_IMPCT_SUBR_CELL_SITE_001.sql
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
-- Change Date  Changed By                  Change Description
-- -----------  ------------------------------------------------------------------------------------------------------
-- 09-04-2025   Naruebej H.   Create Version 1.0 for Prepaid Active Caller 30D Rolling : DTAC
-- =====================================================================================================================

REFRESH ${DB_COMMON}.usg_a_non_chrg_usage_daily_pre;
REFRESH ${DB_COMMON}.USG_A_NON_CHRG_USAGE_DAILY_POS;
REFRESH ${DB_COMMON}.USG_A_USAGE_DAILY;

---------------------------------------------
-- 2025-06-04
---------------------------------------------
drop table if exists ${DB_STAGE}.TMP_USAGE_SUBR_WKHR_BY_CELL;

create table ${DB_STAGE}.TMP_USAGE_SUBR_WKHR_BY_CELL
as
SELECT 
cast(ntwk_acty_start_dttm as date) DT,   -- WW = week of year
cast(ntwk_acty_start_dttm as char(2) format'HH24') HR_ID,
MCS.PCN_CODE AS CELL_NM,
origng_srvc_num_val
FROM  ${DB_COMMON}.USG_A_USAGE_DAILY AS NARU
JOIN ${DB_AGG}.MAST_CELL_SITE AS MCS
  ON NARU.ORIGNG_CELL_SITE_ID = MCS.cell_id
WHERE 1=1
AND NARU.CALL_NATION = 'Domestic' -- IN ('Domestic', 'International')
AND NARU.CALL_TYPE_GRP IN ('Voice', 'DATA') -- 'SMS' removed on 2025-05-22
AND NARU.NTWK_ACTY_START_DT BETWEEN CAST(ADDDATE('${DATE_DATE}', -6) AS VARCHAR(10)) AND '${DATE_DATE}'
AND NARU.DATA_DT            BETWEEN CAST(ADDDATE('${DATE_DATE}', -6) AS VARCHAR(10)) AND CAST(ADDDATE('${DATE_DATE}' ,5 ) AS VARCHAR(10)) /*record delay*/
AND  MCS.cell_id  is not null ---- add this filter on 2025-05-22
group by 1,2,3,4
having sum(case when NARU.CALL_TYPE_GRP='DATA' then NARU.TTL_DATA_VOL_NUM/1024 else 31 end)>30
;

insert into ${DB_STAGE}.TMP_USAGE_SUBR_WKHR_BY_CELL
select 
    cast(ntwk_acty_start_dttm as date) dt,
    cast(ntwk_acty_start_dttm as char(2) format'HH24') HR_ID,
    MCS.PCN_CODE AS CELL_NM,
    cast(origng_srvc_num_val as varchar(50))
from ${DB_COMMON}.usg_a_non_chrg_usage_daily_pre NARU
JOIN ${DB_AGG}.MAST_CELL_SITE AS MCS
  ON NARU.ORIGNG_CELL_SITE_ID = MCS.cell_id
WHERE 1=1
AND NARU.CALL_NATION = 'Domestic' -- IN ('Domestic', 'International')
AND NARU.CALL_TYPE_GRP IN ('Voice', 'DATA') -- 'SMS' removed on 2025-05-22
--AND NARU.data_dt BETWEEN CAST(ADDDATE('${DATE_DATE}', -6) AS VARCHAR(10)) AND '${DATE_DATE}'
AND cast(ntwk_acty_start_dttm as date) BETWEEN ADDDATE('${DATE_DATE}', -6) AND '${DATE_DATE}'
AND  MCS.cell_id  is not null ---- add this filter on 2025-05-22
group by 1,2,3,4
having sum(case when NARU.CALL_TYPE_GRP='DATA' then NARU.TTL_DATA_VOL_NUM/1024 else 31 end)>30
;


insert into ${DB_STAGE}.TMP_USAGE_SUBR_WKHR_BY_CELL
select 
    cast(ntwk_acty_start_dttm as date) dt,
    cast(ntwk_acty_start_dttm as char(2) format'HH24') HR_ID,
    MCS.PCN_CODE AS CELL_NM,
    cast(origng_srvc_num_val as varchar(50))
from ${DB_COMMON}.usg_a_non_chrg_usage_daily_pos NARU
JOIN ${DB_AGG}.MAST_CELL_SITE AS MCS
  ON NARU.ORIGNG_CELL_SITE_ID = MCS.cell_id
WHERE 1=1
AND NARU.CALL_NATION = 'Domestic' -- IN ('Domestic', 'International')
AND NARU.CALL_TYPE_GRP IN ('Voice', 'DATA') -- 'SMS' removed on 2025-05-22
--AND NARU.data_dt BETWEEN CAST(ADDDATE('${DATE_DATE}', -6) AS VARCHAR(10)) AND '${DATE_DATE}'
AND cast(ntwk_acty_start_dttm as date) BETWEEN ADDDATE('${DATE_DATE}', -6) AND '${DATE_DATE}'
AND  MCS.cell_id  is not null ---- add this filter on 2025-05-22
group by 1,2,3,4
having sum(case when NARU.CALL_TYPE_GRP='DATA' then NARU.TTL_DATA_VOL_NUM/1024 else 31 end)>30
;

drop table if exists ${DB_STAGE}.IUSAGE_PSSG_IMPCT_SUBR_CELL_SITE;

create table ${DB_STAGE}.IUSAGE_PSSG_IMPCT_SUBR_CELL_SITE
as
SELECT 
CASE WHEN DAYOFWEEK(DT) IN (1,7) THEN 'WEEKEND' ELSE 'WEEKDAY' END PERIODID,
--WEEKOFYEAR(DT) wkid,
--(YEAR(DT)*1000) + WEEKOFYEAR(DT) wkid,
(YEAR('${DATE_DATE}')*1000) + WEEKOFYEAR('${DATE_DATE}') wkid,
HR_ID,
cast(CELL_NM as varchar(100)) AS CELL_SITE_NM,
cast('CELL' as VARCHAR(10)) AS dLEVEL,
ceiling(AVG(sub_cnt)) passing_impact_sub
FROM (
    SELECT 
        DT,   -- WW = week of year
        HR_ID,
        CELL_NM,
        count(distinct origng_srvc_num_val) sub_cnt
    from ${DB_STAGE}.TMP_USAGE_SUBR_WKHR_BY_CELL X
    group by 1,2,3
) y
group by 1,2,3,4,5;
