/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_FCT_MAU_DTAC_CHNL_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_FCT_MAU_DTAC_CHNL
#  Team                 :  BI
#  Developer            :  Suebsakul.A
#  SA                   :  Suebsakul.A
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary semantic FCT_MAU_DTAC_CHNL
#                          Usage Application dtac i.e. View, subscriber, register package.
#  Target Table         :  DTPVTA.FCT_MAU_DTAC_CHNL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Suebsakul A.              2025-01-27              Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} /* DTPVTT.FCT_MAU_DTAC_CHNL */
(
	 DT
	,ID
	,IDNT
	,PROD_KEY
	,CUST_KEY
	,CUST_BAGG_KEY
	,CUST_ACCNT_KEY
	,REF_RESRE_NBR
	,PROD_TYP_NM
	,PROD_CTGRY
	,SRC
	,SUB_CHNL
	,CHNL_NM
	,SRVC
	,CNT_DAU
	,CNT_MAU
	,BUSINESS_DATE
	,EXECUTION_ID
	,PROCESS_NAME
	,DW_LAST_UPDATE_TIME
)
SELECT
	 DAY_ID                     AS DT
	,SUBR_NUMB                  AS ID
	,'N/A'                      AS IDNT
	,CURR_SBSCRPN_ID            AS PROD_KEY
	,CUST_NUMB                  AS CUST_KEY
	,'N/A'                      AS CUST_BAGG_KEY
	,'N/A'                      AS CUST_ACCNT_KEY
	,NVL(SUBR_NUMB,'N/A')       AS REF_RESRE_NBR
	,CASE
        WHEN ACCT_TYPE_CD = 0 THEN 'Prepaid'
        WHEN ACCT_TYPE_CD = 1 THEN 'Postpaid'
        ELSE 'N/A'
     END                      AS PROD_TYP_NM
	,CASE
        WHEN ACCT_TYPE_CD = 0 THEN 'Prepaid'
        WHEN ACCT_TYPE_CD = 1 THEN 'Postpaid'
        ELSE 'N/A'
     END                      AS PROD_CTGRY
	,'DTAC'                     AS SRC
	,MAX_APP_ID                 AS SUB_CHNL
	,'FB_AUTO_FLEX'             AS CHNL_NM
	,'N/A'                      AS SRVC
	,SUM_NTRNS                  AS CNT_DAU
	,0                          AS CNT_MAU
    ,'${DATE_DATE}'::DATE 		AS BUSINESS_DATE
    ,${EXECUTION_ID}			AS EXECUTION_ID
    ,'${PROCESS_NAME}'			AS PROCESS_NAME
    ,CURRENT_TIMESTAMP	        AS DW_LAST_UPDATE_TIME
FROM (
		SELECT
			 DAY_ID
			,CURR_SBSCRPN_ID
			,CUST_NUMB
			,SUBR_NUMB
			,ACCT_TYPE_CD
			,MAX(APP_ID) AS MAX_APP_ID
			,SUM(NTRNS) AS SUM_NTRNS
		FROM ${DB_AGG}.DAIL_MDD_OFFER_LOG
		WHERE DAY_ID = '${DATE_DATE}'::DATE AND SUBR_NUMB IS NOT NULL
		GROUP BY
			 DAY_ID
			,CURR_SBSCRPN_ID
			,CUST_NUMB
			,SUBR_NUMB
			,ACCT_TYPE_CD
		) agg
WHERE DAY_ID = '${DATE_DATE}'::DATE
UNION
SELECT
	 DAY_ID                      AS DT
	,SUBR_NUMB                   AS ID
	,'N/A'                       AS IDNT
	,CURR_SBSCRPN_ID             AS PROD_KEY
	,CUST_NUMB                   AS CUST_KEY
	,'N/A'                      AS CUST_BAGG_KEY
	,'N/A'                      AS CUST_ACCNT_KEY
	,NVL(SUBR_NUMB,'N/A')        AS REF_RESRE_NBR
	,CASE
        WHEN ACCT_TYPE_CD = 0 THEN 'Prepaid'
        WHEN ACCT_TYPE_CD = 1 THEN 'Postpaid'
        ELSE 'N/A'
     END                        AS PROD_TYP_NM
	,CASE
        WHEN ACCT_TYPE_CD = 0 THEN 'Prepaid'
        WHEN ACCT_TYPE_CD = 1 THEN 'Postpaid'
        ELSE 'N/A'
     END                        AS PROD_CTGRY
	,'DTAC'                       AS SRC
	,'N/A'                        AS SUB_CHNL
	,'DTAC_APP'                   AS CHNL_NM
	,'N/A'                        AS SRVC
	,NTRNS                        AS CNT_DAU
	,0                            AS CNT_MAU
    ,'${DATE_DATE}'::DATE 			AS BUSINESS_DATE
    ,${EXECUTION_ID}				    AS EXECUTION_ID
    ,'${PROCESS_NAME}'				  AS PROCESS_NAME
    ,CURRENT_TIMESTAMP	        AS DW_LAST_UPDATE_TIME
FROM ${DB_AGG}.DAIL_DTAC_APP_ACCS_LOG
WHERE DAY_ID = '${DATE_DATE}'::DATE;
