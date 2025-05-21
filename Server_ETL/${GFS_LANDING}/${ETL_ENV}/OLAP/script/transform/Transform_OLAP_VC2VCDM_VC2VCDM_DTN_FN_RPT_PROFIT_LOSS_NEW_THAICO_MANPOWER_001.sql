/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_VC2VCDM_DTN_FN_RPT_PROFIT_LOSS_NEW_THAICO_MANPOWER_001.sql
#  Project         :  Datamart Consolidation
#  Process name    :  VC2VCDM_DTN_FN_RPT_PROFIT_LOSS_NEW_THAICO_MANPOWER
#  Team            :  BI
#  Developer       :  Kanjana D.
#  SA              :  Kanjana D.
#  Description     :  Master account NPAE
#  --------------------------------------------------------------------
#  Target Table    :  ${DB_STAGE}.VC2VCDM_DTN_FN_RPT_PROFIT_LOSS_NEW_THAICO_MANPOWER						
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

CREATE TABLE IF NOT EXISTS ${DB_STAGE}.VC2VCDM_DTN_FN_RPT_PROFIT_LOSS_NEW_THAICO_MANPOWER
(	
    COMP_CD VARCHAR(12),
    COMPANY_NAME VARCHAR(300),
    GL VARCHAR(120),
    GL_LEVEL CHAR(18),
    YEAR VARCHAR(4),
    PERIOD_MNTH VARCHAR(2),
    MNTH_ABBR VARCHAR(3),
    QUARTER VARCHAR(2),
    COMP_FLG VARCHAR(60),
    COST_CTR_CD VARCHAR(30),
    FUND_CD VARCHAR(30),
    TR_PRT VARCHAR(18),
    AMOUNT_IN_LOCAL_CURRENCY NUMERIC(13,2),
    DOC_TYPE VARCHAR(30),
    AS_AT_DTTM TIMESTAMP,
    COMP_GROUP VARCHAR(3),
	BUSINESS_DATE DATE NOT NULL,
	PROCESS_NAME VARCHAR(250),
	EXECUTION_ID INT,
	DW_LAST_UPDATE_TIME TIMESTAMP,
	MNTH_ID VARCHAR(6),
	VC_DATA_DT DATE,
	VC_LOAD_DT TIMESTAMP
);

TRUNCATE TABLE ${DB_STAGE}.VC2VCDM_DTN_FN_RPT_PROFIT_LOSS_NEW_THAICO_MANPOWER;

INSERT INTO ${DB_STAGE}.VC2VCDM_DTN_FN_RPT_PROFIT_LOSS_NEW_THAICO_MANPOWER
(
	COMP_CD
    ,COMPANY_NAME
    ,GL
    ,GL_LEVEL
    ,YEAR
    ,PERIOD_MNTH
    ,MNTH_ABBR
    ,QUARTER
    ,COMP_FLG
    ,COST_CTR_CD
    ,FUND_CD
    ,TR_PRT
    ,AMOUNT_IN_LOCAL_CURRENCY
    ,DOC_TYPE
    ,AS_AT_DTTM
    ,COMP_GROUP
	,BUSINESS_DATE
    ,EXECUTION_ID
    ,PROCESS_NAME
    ,DW_LAST_UPDATE_TIME
	,MNTH_ID
	,VC_DATA_DT
	,VC_LOAD_DT
)
SELECT
	COMP_CD
    ,COMPANY_NAME
    ,GL
    ,GL_LEVEL
    ,YEAR
    ,PERIOD_MNTH
    ,MNTH_ABBR
    ,QUARTER
    ,COMP_FLG
    ,COST_CTR_CD
    ,FUND_CD
    ,TR_PRT
    ,AMOUNT_IN_LOCAL_CURRENCY
    ,DOC_TYPE
    ,AS_AT_DTTM
    ,COMP_GROUP
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE
    ,EXECUTION_ID
    ,PROCESS_NAME
    ,DW_LAST_UPDATE_TIME
	--,TO_CHAR('${DATE_DATE}'::DATE,'YYYYMM') AS MNTH_ID
	,TO_CHAR(BUSINESS_DATE,'YYYYMM') AS MNTH_ID
	,'${DATE_DATE}'::DATE AS VC_DATA_DT
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
FROM
    ${DB_AGG_FIN}.FN_RPT_PROFIT_LOSS_NEW_THAICO_MANPOWER
;