/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_VC2VCDM_DTN_FN_RPT_PERF_BY_PROJECT_001.sql
#  Project         :  Datamart Consolidation
#  Process name    :  VC2VCDM_DTN_FN_RPT_PERF_BY_PROJECT
#  Team            :  BI
#  Developer       :  Kanjana D.
#  SA              :  Kanjana D.
#  Description     :  Master account NPAE
#  --------------------------------------------------------------------
#  Target Table    :  ${DB_STAGE}.VC2VCDM_DTN_FN_RPT_PERF_BY_PROJECT						
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_FIN}  =  DTPVTA_FIN
#
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Kanjana D.	           2025-04-01	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

CREATE TABLE IF NOT EXISTS ${DB_STAGE}.VC2VCDM_DTN_FN_RPT_PERF_BY_PROJECT
(	
    BU VARCHAR(60),
    GL VARCHAR(120),
    YEAR VARCHAR(4),
    PERIOD_MNTH VARCHAR(2),
    MNTH_ABBR VARCHAR(3),
    QUARTER VARCHAR(2),
    COMP_FLG VARCHAR(60),
    COST_CTR_CD VARCHAR(30),
    FUND_CD VARCHAR(45),
    AMT NUMERIC(13,2),
    AMT_FLG CHAR(18),
    DESCRIPTION VARCHAR(120),
	BUSINESS_DATE DATE NOT NULL,
	PROCESS_NAME VARCHAR(250),
	EXECUTION_ID INT,
	DW_LAST_UPDATE_TIME TIMESTAMP,
	MNTH_ID VARCHAR(6),
	VC_DATA_DT DATE,
	VC_LOAD_DT TIMESTAMP
);

TRUNCATE TABLE ${DB_STAGE}.VC2VCDM_DTN_FN_RPT_PERF_BY_PROJECT;

INSERT INTO ${DB_STAGE}.VC2VCDM_DTN_FN_RPT_PERF_BY_PROJECT
(
	BU
	,GL
	,YEAR
	,PERIOD_MNTH
	,MNTH_ABBR
	,QUARTER
	,COMP_FLG
	,COST_CTR_CD
	,FUND_CD
	,AMT
	,AMT_FLG
	,DESCRIPTION
	,BUSINESS_DATE
    ,EXECUTION_ID
    ,PROCESS_NAME
    ,DW_LAST_UPDATE_TIME
	,MNTH_ID
	,VC_DATA_DT
	,VC_LOAD_DT
)
SELECT
	BU
	,GL
	,YEAR
	,PERIOD_MNTH
	,MNTH_ABBR
	,QUARTER
	,COMP_FLG
	,COST_CTR_CD
	,FUND_CD
	,AMT
	,AMT_FLG
	,DESCRIPTION
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE
    ,EXECUTION_ID
    ,PROCESS_NAME
    ,DW_LAST_UPDATE_TIME
	--,TO_CHAR('${DATE_DATE}'::DATE,'YYYYMM') AS MNTH_ID
	,TO_CHAR(BUSINESS_DATE,'YYYYMM') AS MNTH_ID
	,'${DATE_DATE}'::DATE AS VC_DATA_DT
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
FROM
    ${DB_AGG_FIN}.FN_RPT_PERF_BY_PROJECT
;