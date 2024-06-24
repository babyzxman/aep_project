-- ======================================================================================================================
-- Script Name    : Transform_OLAP_FIN_FIN_DAIL_OB_TRGT_DATA_KPI_001.sql
-- Project        :
-- Area           : Campaign
-- Source table   : ${DB_ODS}.DIM_TARGET_DATA
-- Target table   : ${DB_AGG}.DAIL_OB_TRGT_DATA_KPI
--
-- VARIABLE ${DB_RUNNING}  -> VERTICA
-- VARIABLE ${DB_STAGE}    -> DTPVTT
-- VARIABLE ${DB_ODS}      -> DTPVTO
-- VARIABLE ${DB_AGG}      -> DTPVTA
-- VARIABLE ${DB_TRG}      -> DTPVTC
-- VARIABLE ${DB_COMMON}   -> DTPVTC
-- VARIABLE ${DB_BASE}     -> DTPVTB
-- VARIABLE ${DB_AGG_DASH} -> DTPVTA_DASH
--  
-- Author         : Watcharin KO.
-- Change History :
-- Change Date  Changed By                  Change Description
-- -----------  ------------------------------------------------------------------------------------------------------
-- 12-06-2024   Krailas S.               Create Version 1.0 for TARGET_KPI
-- =====================================================================================================================

CREATE LOCAL TEMP TABLE TEMP_TARGET_DATA_65 ON COMMIT PRESERVE ROWS AS (
select  DATA_DATE
,A.DATA_MONTH
,A.DATA_YEAR
,METRIC_CD
,METRIC_NAME
,(METRIC_VALUES / B.DATA_DAY) AS  METRIC_VALUES
,COMP_CD
,VERSION
,t_hop_cd as AREA_CD
,t_hop_nm as AREA_DESC
,AREA_TYPE
from ${DB_ODS}.DAIL_TARGET_DATA A
left join ${DB_ODS}.dim_def_clstr_mast C
on C.t_clstr_cd = AREA_CD
and C.pp_clstr_nm = AREA_DESC
LEFT JOIN (select MAX(DAY_OF_MNTH) AS DATA_DAY
            ,UPPER(MNTH_ABBR_ENG) AS DATA_MONTH
            ,KEY_YEAR AS DATA_YEAR
            from  DTPVTB.DEF_MAST_DATE group by 2,3) B
ON A.DATA_MONTH = B.DATA_MONTH
AND A.DATA_YEAR = B.DATA_YEAR
where A.file_date = DATE '${DATE_DATE}'
group by 1,2,3,4,5,6,7,8,9,10,11 );

SELECT DROP_PARTITIONS('${DB_AGG}.DAIL_TARGET_DATA_65', DATE '${DATE_DATE}', DATE '${DATE_DATE}', 'true');

insert into ${DB_AGG}.DAIL_TARGET_DATA_65 (
DATA_DATE
    ,DATA_MONTH
    ,DATA_YEAR
   ,METRIC_CD
   ,METRIC_NAME
   ,METRIC_VALUE
   ,COMP_CD
   ,VERSION
   ,AREA_CD
   ,AREA_DESC
   ,AREA_TYPE
   ,LOAD_DATE
   ,REMARK
   ,REC_START_DT
   ,REC_END_DT
   ,REC_DELETED_FLAG
   ,CTL_ID
   ,INS_PROC_NAME
   ,INS_TXF_BATCHID
   ,UPD_PROC_NAME
   ,UPD_TXF_BATCHID
   ,BUSINESS_DATE
)
select DATA_DATE
,A.DATA_MONTH
,A.DATA_YEAR
,METRIC_CD
,METRIC_NAME
,SUM(METRIC_VALUES)
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
   ,'${DATE_DATE}'::TIMESTAMP AS LOAD_DATE
   ,NULL AS REMARK
   ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
   ,'9999-12-31 23:59:59'::TIMESTAMP(0) AS REC_END_DT
   ,'0' AS REC_DELETED_FLAG
   ,'0' AS CTL_ID
   ,null AS INS_PROC_NAME
   ,null AS INS_TXF_BATCHID
   ,null AS UPD_PROC_NAME
   ,null AS UPD_TXF_BATCHID
   ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
from TEMP_TARGET_DATA_65 A
group by 1,2,3,4,5,7,8,9,10,11
order by metric_cd ,area_cd
;


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
DATA_DATE
    ,DATA_MONTH
    ,DATA_YEAR
   ,METRIC_CD
   ,METRIC_NAME
   ,METRIC_VALUE
   ,COMP_CD
   ,VERSION
   ,AREA_CD
   ,AREA_DESC
   ,AREA_TYPE
   ,LOAD_DATE
   ,REMARK
   ,REC_START_DT
   ,REC_END_DT
   ,REC_DELETED_FLAG
   ,CTL_ID
   ,INS_PROC_NAME
   ,INS_TXF_BATCHID
   ,UPD_PROC_NAME
   ,UPD_TXF_BATCHID
   ,BUSINESS_DATE
)
select DATA_DATE
,A.DATA_MONTH
,A.DATA_YEAR
,METRIC_CD
,METRIC_NAME
,(METRIC_VALUES / B.DATA_DAY) AS  METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
   ,'${DATE_DATE}'::TIMESTAMP AS LOAD_DATE
   ,NULL AS REMARK
   ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
   ,'9999-12-31 23:59:59'::TIMESTAMP(0) AS REC_END_DT
   ,'0' AS REC_DELETED_FLAG
   ,'0' AS CTL_ID
   ,null AS INS_PROC_NAME
   ,null AS INS_TXF_BATCHID
   ,null AS UPD_PROC_NAME
   ,null AS UPD_TXF_BATCHID
   ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
from ${DB_ODS}.DAIL_TARGET_DATA A
LEFT JOIN ${DB_STAGE}.DATA_DATE_CAL B
ON A.DATA_MONTH = B.DATA_MONTH
AND A.DATA_YEAR = B.DATA_YEAR
where A.file_date = DATE '${DATE_DATE}'
;