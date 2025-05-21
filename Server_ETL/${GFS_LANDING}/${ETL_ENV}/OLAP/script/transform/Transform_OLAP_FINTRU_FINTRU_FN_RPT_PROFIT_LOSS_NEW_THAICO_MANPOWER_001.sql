/* #######################################################################
#  Script        :  Transform_OLAP_FINTRU_FINTRU_FN_RPT_PROFIT_LOSS_NEW_THAICO_MANPOWER_001.sql
#  Project       :  Datamart Consolidation
#  Process name  :  
#  Team          :  BI
#  Developer     :  KanjanaD
#  SA            :  KanjanaD
#  Description   :  This table provides data related to manpower expenses, including cost centers, funds, trading partners, and amounts in local currency. It serves as the primary source of financial data in the query.
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Vertica for Preparing T3
#  Target Table  :  DTDVTA_FIN.FN_RPT_PROFIT_LOSS_NEW_THAICO_MANPOWER
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTDVTT
#      ${DB_ODS}      =  DTDVTO
#      ${DB_AGG}      =  DTDVTA_FIN
#      ${DB_TRG}      =  DTDVTA_FIN
#      ${DB_COMMON}   =  DTDVTC
#      ${DB_BASE}     =  DTDVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       KanjanaD     2024-12-17         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */

/* CREATE TABLE IF NOT EXISTS ${DB_STAGE}.FN_RPT_PROFIT_LOSS_NEW_THAICO_MANPOWER (
    COMP_CD VARCHAR(12),
    COMPANY_NAME VARCHAR(300),
    GL VARCHAR(120),
    GL_LEVEL CHAR(18),
    YEAR NUMERIC(4,0),
    PERIOD_MNTH VARCHAR(2),
    MNTH_ABBR VARCHAR(3),
    QUARTER VARCHAR(2),
    COMP_FLG VARCHAR(60),
    COST_CTR_CD VARCHAR(30),
    FUND_CD VARCHAR(30),
    TR_PRT VARCHAR(18),
    AMOUNT_IN_LOCAL_CURRENCY NUMERIC,
    DOC_TYPE VARCHAR(30),
    AS_AT_DTTM TIMESTAMP,
    COMP_GROUP VARCHAR(3)
);

--##### DELETE DATA BEFORE INSERT TO TARGET ####--
DELETE FROM ${DB_STAGE}.FN_RPT_PROFIT_LOSS_NEW_THAICO_MANPOWER; */

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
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
)
SELECT
	COMP_CD,
	NULL AS COMPANY_NAME,
	GL,
	GL_LEVEL,
	YEAR,
	PERIOD_MNTH,
	MNTH_ABBR,
	QUARTER,
	COMP_FLG,
	COST_CTR_CD,
	FUND_CD,
	TR_PRT,
	AMOUNT_IN_LOCAL_CURRENCY,
	DOC_TYPE,
	AS_AT_DTTM,
	COMP_GROUP,
	--DATE '${DATE_DATE}' AS BUSINESS_DATE
	LAST_DAY(DATE(YEAR || '-' || LPAD(PERIOD_MNTH, 2, '0') || '-01')) AS BUSINESS_DATE 
FROM
	${DB_TRG}.FN_RPT_PROFIT_LOSS_NEW_THAICO
	WHERE YEAR || PERIOD_MNTH BETWEEN TO_CHAR(ADD_MONTHS(TO_DATE('${MONTH_ID}' || '01', 'YYYYMMDD'),-2),'YYYYMM') AND '${MONTH_ID}'
	;

-- FULL DUMP: No need to run delete--	
/* --##### UPSERT:DELETE DATA IF EXIST BEFORE INSERT TO TARGET ####--
DELETE FROM ${DB_TRG}.FN_RPT_PROFIT_LOSS_NEW_THAICO_MANPOWER
WHERE (YEAR < TO_CHAR(TIMESTAMPADD(YEAR, -1,TO_DATE('${MONTH_ID}' || '01', 'YYYYMMDD')),'YYYY'))
OR (BUSINESS_DATE BETWEEN ADD_MONTHS(TO_DATE('${MONTH_ID}'||'01','YYYYMMDD'),-2)
AND LAST_DAY(TO_DATE('${MONTH_ID}'||'01','YYYYMMDD'))) ; */