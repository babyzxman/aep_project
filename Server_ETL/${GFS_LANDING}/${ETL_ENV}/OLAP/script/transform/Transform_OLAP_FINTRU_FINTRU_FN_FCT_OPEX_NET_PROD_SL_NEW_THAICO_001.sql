/* #######################################################################
#  Script        :  Transform_OLAP_FINTRU_FINTRU_FN_FCT_OPEX_NET_PROD_SL_NEW_THAICO_001.sql
#  Project       :  Datamart Consolidation
#  Process name  :  
#  Team          :  BI
#  Developer     :  KanjanaD
#  SA            :  KanjanaD
#  Description   :  
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Vertica for Preparing T3
#  Target Table  :  DTDVTA_FIN.FN_FCT_OPEX_NET_PROD_SL_NEW_THAICO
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
#  1.0       KanjanaD     2024-12-13         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    COMP_GROUP
    ,COMP_CD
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
    ,ASSIGNMENT
    ,LINE_ITEM_TEXT
	,BUSINESS_DATE
)
SELECT
    'T' AS COMP_GROUP,
    SAP_GL.COMPANY_CODE AS COMP_CD,
    SAP_GL.GL,
    'GL' AS GL_LEVEL,
    TO_CHAR(SAP_GL.FISCAL_YEAR) AS YEAR,
/*     CASE 
        WHEN SAP_GL.FISCAL_PERIOD::INTEGER >= 12 THEN '12' 
        ELSE LPAD(SAP_GL.FISCAL_PERIOD,2,'0') 
    END AS PERIOD_MNTH, */
	TO_CHAR(SAP_GL.POSTING_DATE_IN_THE_DOCUMENT, 'MM') AS PERIOD_MNTH,
    TO_CHAR(SAP_GL.POSTING_DATE_IN_THE_DOCUMENT, 'Mon') AS MNTH_ABBR,
    'Q' || TO_CHAR(SAP_GL.POSTING_DATE_IN_THE_DOCUMENT, 'Q') AS QUARTER,
    CASE 
        WHEN UPPER(COM_SEG.TRADING_PARTNER_GROUP) IN ('WIRELINE', 'TVG', 'MOBILE') 
        THEN 'True Group' 
        ELSE 'Non True Group' 
    END AS COMP_FLG,
    SAP_GL.COST_CENTER AS COST_CTR_CD,
    SAP_GL.FUND AS FUND_CD,
    SAP_GL.TRADING_PARTNER AS TR_PRT,
    SUM(
        CASE 
            WHEN (UPPER(GL_CITR.GL_GRP_L8) = 'TOTAL (NET) EXPENSES' AND SAP_GL.DR_CR_INDICATOR = 'H') 
                OR (UPPER(GL_CITR.GL_GRP_L8) <> 'TOTAL (NET) EXPENSES' AND SAP_GL.DR_CR_INDICATOR = 'S')
            THEN SAP_GL.AMOUNT_IN_LOCAL_CURRENCY * (-1)
            ELSE SAP_GL.AMOUNT_IN_LOCAL_CURRENCY
        END
    ) AS AMOUNT_IN_LOCAL_CURRENCY,
    SAP_GL.DOCUMENT_TYPE,
    SYSDATE AS AS_AT_DTTM,
    SAP_GL.ASSIGNMENT,
    SAP_GL.LINE_ITEM_TEXT,
	LAST_DAY(DATE(TO_CHAR(SAP_GL.POSTING_DATE_IN_THE_DOCUMENT, 'YYYY-MM') || '-01')) AS BUSINESS_DATE 
FROM ${DB_BASE}.DWR_SAP_GL_LINE_ITEM SAP_GL --A 
INNER JOIN ${DB_TRG}.FN_DIM_GL_CITRINE GL_CITR ON SAP_GL.GL = GL_CITR.GL
LEFT JOIN ${DB_TRG}.FN_MANUAL_SAP_COMP_SEG COM_SEG ON SAP_GL.TRADING_PARTNER = COM_SEG.TRADING_PARTNER
WHERE 
--- Retrieve the previous 3 months.
	TO_CHAR(SAP_GL.POSTING_DATE_IN_THE_DOCUMENT, 'YYYYMM') 
	BETWEEN TO_CHAR(ADD_MONTHS(TO_DATE('${MONTH_ID}'||'01','YYYYMMDD'),-2),'YYYYMM')
    AND '${MONTH_ID}'
AND SAP_GL.COMPANY_CODE IN (
    SELECT DISTINCT LTRIM(TRADING_PARTNER, '0')
    FROM ${DB_TRG}.FN_MANUAL_SAP_COMP_SEG
    WHERE UPPER(TRADING_PARTNER_GROUP) IN ('WIRELINE', 'TVG', 'MOBILE')
    AND SUBSTR(TRADING_PARTNER, 1, 4) = '0010'
)
GROUP BY SAP_GL.COMPANY_CODE,
    SAP_GL.GL,
    SAP_GL.FISCAL_YEAR,
    TO_CHAR(SAP_GL.POSTING_DATE_IN_THE_DOCUMENT, 'MM'),
    TO_CHAR(SAP_GL.POSTING_DATE_IN_THE_DOCUMENT, 'Mon'),
    'Q' || TO_CHAR(SAP_GL.POSTING_DATE_IN_THE_DOCUMENT, 'Q'),
    CASE 
        WHEN UPPER(COM_SEG.TRADING_PARTNER_GROUP) IN ('WIRELINE', 'TVG', 'MOBILE') 
        THEN 'True Group' 
        ELSE 'Non True Group' 
    END,
    SAP_GL.COST_CENTER,
    SAP_GL.FUND,
    SAP_GL.TRADING_PARTNER,
    SAP_GL.DOCUMENT_TYPE,
    SYSDATE,
    SAP_GL.ASSIGNMENT,
    SAP_GL.LINE_ITEM_TEXT,
	LAST_DAY(DATE(TO_CHAR(SAP_GL.POSTING_DATE_IN_THE_DOCUMENT, 'YYYY-MM') || '-01'));


--##### UPSERT:DELETE DATA IF EXIST BEFORE INSERT TO TARGET ####--
DELETE FROM ${DB_TRG}.FN_FCT_OPEX_NET_PROD_SL_NEW_THAICO
WHERE BUSINESS_DATE BETWEEN ADD_MONTHS(TO_DATE('${MONTH_ID}'||'01','YYYYMMDD'),-2)
AND LAST_DAY(TO_DATE('${MONTH_ID}'||'01','YYYYMMDD'))  ;