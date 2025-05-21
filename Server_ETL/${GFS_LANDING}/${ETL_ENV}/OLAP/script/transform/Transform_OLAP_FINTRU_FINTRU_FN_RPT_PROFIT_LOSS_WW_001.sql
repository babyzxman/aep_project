/* #######################################################################
#  Script        :  Transform_OLAP_FINTRU_FINTRU_FN_RPT_PROFIT_LOSS_WW_001.sql
#  Project       :  Datamart Consolidation
#  Process name  :  
#  Team          :  BI
#  Developer     :  KanjanaD
#  SA            :  KanjanaD
#  Description   :  
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Vertica for Preparing T3
#  Target Table  :  DTDVTA_FIN.FN_RPT_PROFIT_LOSS_WW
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

/* CREATE TABLE IF NOT EXISTS ${DB_STAGE}.FN_RPT_PROFIT_LOSS_WW (
    "YEAR" NUMERIC(4,0),
    PERIOD_MNTH VARCHAR(2),
    PSTNG_DT DATE,
    ENTER_DATE DATE,
    DOC_DT DATE,
    COMP_CD VARCHAR(12),
    TRADING_PARTNER VARCHAR(18),
    COST_CTR_CD VARCHAR(30),
    FUND_CTR_CD VARCHAR(48),
    FUND_CD VARCHAR(30),
    GL_ACCT_CD VARCHAR(30),
    DOC_TYPE_GRP VARCHAR(6),
    DOC_TYPE VARCHAR(6),
    DOC_NO VARCHAR(30),
    PAYMENT_METHOD CHAR(3),
    PAYMENT_TERM VARCHAR(12),
    BLOCK_FOR_PAYMENT CHAR(3),
    DR_CR_INDICATOR CHAR(3),
    AMOUNT_IN_LOCAL_CURR NUMERIC,
    CONV1_AMT_IN_LOCAL_CURR NUMERIC,
    AMOUNT_IN_DOCUMENT_CURR NUMERIC,
    DOCUMENT_CURRENCY VARCHAR(15),
    VENDOR_CD VARCHAR(30),
    AS_OF_DATE DATE
);

--##### DELETE DATA BEFORE INSERT TO TARGET ####--
DELETE FROM ${DB_STAGE}.FN_RPT_PROFIT_LOSS_WW; */

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    YEAR
    ,PERIOD_MNTH
    ,PSTNG_DT
    ,ENTER_DATE
    ,DOC_DT
    ,COMP_CD
    ,TRADING_PARTNER
    ,COST_CTR_CD
    ,FUND_CTR_CD
    ,FUND_CD
    ,GL_ACCT_CD
    ,DOC_TYPE_GRP
    ,DOC_TYPE
    ,DOC_NO
    ,PAYMENT_METHOD
    ,PAYMENT_TERM
    ,BLOCK_FOR_PAYMENT
    ,DR_CR_INDICATOR
    ,AMOUNT_IN_LOCAL_CURR
    ,CONV1_AMT_IN_LOCAL_CURR
    ,AMOUNT_IN_DOCUMENT_CURR
    ,DOCUMENT_CURRENCY
    ,VENDOR_CD
    ,AS_OF_DATE
	,BUSINESS_DATE
)
SELECT
	YEAR,
	PERIOD_MNTH,
	PSTNG_DT,
	ENTER_DATE,
	DOC_DT,
	COMP_CD,
	TRADING_PARTNER,
	COST_CTR_CD,
	FUND_CTR_CD,
	FUND_CD,
	GL_ACCT_CD,
	DOC_TYPE_GRP,
	DOC_TYPE,
	DOC_NO,
	PAYMENT_METHOD,
	PAYMENT_TERM,
	BLOCK_FOR_PAYMENT,
	DR_CR_INDICATOR,
	SUM(AMOUNT_IN_LOCAL_CURR) AS AMOUNT_IN_LOCAL_CURR,
	SUM(CONV1_AMT_IN_LOCAL_CURR) AS CONV1_AMT_IN_LOCAL_CURR ,
	SUM(AMOUNT_IN_DOCUMENT_CURR) AS AMOUNT_IN_DOCUMENT_CURR,
	DOCUMENT_CURRENCY,
	VENDOR_CD,
	AS_OF_DATE,
	--DATE '${DATE_DATE}' AS BUSINESS_DATE
	LAST_DAY(DATE(YEAR || '-' || LPAD(PERIOD_MNTH, 2, '0') || '-01')) AS BUSINESS_DATE 
FROM
	${DB_TRG}.FN_FCT_PROFIT_LOSS_WW
WHERE
	YEAR || LPAD(PERIOD_MNTH, 2, '0') BETWEEN TO_CHAR(ADD_MONTHS(TO_DATE('${MONTH_ID}' || '01', 'YYYYMMDD'),-2),'YYYYMM') AND '${MONTH_ID}'
--	>= TO_CHAR(EXTRACT(YEAR FROM DATE '${DATE_DATE}') -2)
	/* (
			SELECT
				MAX(YEAR)-2
			FROM
				${DB_TRG}.FN_FCT_PROFIT_LOSS_WW) */
GROUP BY
	YEAR,
	PERIOD_MNTH,
	PSTNG_DT,
	ENTER_DATE,
	DOC_DT,
	COMP_CD,
	TRADING_PARTNER,
	COST_CTR_CD,
	FUND_CTR_CD,
	FUND_CD,
	GL_ACCT_CD,
	DOC_TYPE_GRP,
	DOC_TYPE,
	DOC_NO,
	PAYMENT_METHOD,
	PAYMENT_TERM,
	BLOCK_FOR_PAYMENT,
	DR_CR_INDICATOR,
	DOCUMENT_CURRENCY,
	VENDOR_CD,
	AS_OF_DATE,
	LAST_DAY(DATE(YEAR || '-' || LPAD(PERIOD_MNTH, 2, '0') || '-01'))
	;

-- FULL DUMP: No need to run delete--
--##### UPSERT:DELETE DATA IF EXIST BEFORE INSERT TO TARGET ####--
/* DELETE FROM ${DB_TRG}.FN_RPT_PROFIT_LOSS_WW
WHERE (YEAR < TO_CHAR(TIMESTAMPADD(YEAR, -2,TO_DATE('${MONTH_ID}' || '01', 'YYYYMMDD')),'YYYY'))
OR (BUSINESS_DATE BETWEEN ADD_MONTHS(TO_DATE('${MONTH_ID}'||'01','YYYYMMDD'),-2)
AND LAST_DAY(TO_DATE('${MONTH_ID}'||'01','YYYYMMDD'))) ; */