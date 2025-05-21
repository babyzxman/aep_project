/* #######################################################################
#  Script        :  Transform_OLAP_FINTRU_FINTRU_FN_DIM_ACCT_LEVEL_NPAE_001.sql
#  Project       :  Datamart Consolidation
#  Process name  :  
#  Team          :  BI
#  Developer     :  KanjanaD
#  SA            :  KanjanaD
#  Description   :  
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Vertica for Preparing T3
#  Target Table  :  DTDVTA_FIN.FN_DIM_ACCT_LEVEL_NPAE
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
#  1.0       KanjanaD     2024-12-03         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */
/* CREATE TABLE IF NOT EXISTS ${DB_STAGE}.FN_DIM_ACCT_LEVEL_NPAE (
GL			VARCHAR(60),
GL_NAME		VARCHAR(300),
GL_GRP_L1	VARCHAR(300),
GL_GRP_L2	VARCHAR(300),
GL_GRP_L3	VARCHAR(300),
GL_GRP_L4	VARCHAR(300),
GL_GRP_L5	VARCHAR(300),
GL_GRP_L6	VARCHAR(300),
GL_GRP_L7	VARCHAR(300),
GL_GRP_L8	VARCHAR(300),
GL_GRP_L9	VARCHAR(300),
GL_GRP_L10	VARCHAR(300),
GL_GRP_L11	VARCHAR(300),
LOADATETIME	TIMESTAMP,
GL_FLG		VARCHAR(30)
);
--##### DELETE DATA BEFORE INSERT TO TARGET ####--
DELETE FROM ${DB_STAGE}.FN_DIM_ACCT_LEVEL_NPAE; */

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	GL			
	,GL_NAME		
    ,GL_GRP_L1	
	,GL_GRP_L2	
    ,GL_GRP_L3	
	,GL_GRP_L4	
    ,GL_GRP_L5	
    ,GL_GRP_L6	
    ,GL_GRP_L7	
	,GL_GRP_L8	
    ,GL_GRP_L9	
    ,GL_GRP_L10	
	,GL_GRP_L11	
    ,LOADATETIME	
    ,GL_FLG	
	,BUSINESS_DATE
)

SELECT
        GL                          ,
        GL_NAME                     ,
        GL_GRP_L1                   ,
        GL_GRP_L2                   ,
        GL_GRP_L3                   ,
        GL_GRP_L4                   ,
        GL_GRP_L5                   ,
        GL_GRP_L6                   ,
        GL_GRP_L7                   ,
        GL_GRP_L8                   ,
        GL_GRP_L9                   ,
        GL_GRP_L10                  ,
        GL_GRP_L11                  ,
        SYSDATE      AS LOADATETIME ,
        'True Group' as GL_FLG		,
		DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM
        ${DB_TRG}.FN_DIM_GL_CITRINE
WHERE
        LENGTH(GL) = 10

UNION ALL

SELECT
        '0594700016'                              AS GL          ,
        'Rental contra ROU - Properties office'   AS GL_NAME     ,
        'Contra rental - new business'            AS GL_GRP_L1   ,
        'Contra rental - new business'            AS GL_GRP_L2   ,
        'Contra rental - new business'            AS GL_GRP_L3   ,
        'Contra rental - new business'            AS GL_GRP_L4   ,
        'TDPK'                                    AS GL_GRP_L5   ,
        'Cost of Service Direct - New Businesses' AS GL_GRP_L6   ,
        'Cost of Service'                         AS GL_GRP_L7   ,
        'Total (Net) Expenses'                    AS GL_GRP_L8   ,
        'EBITDA'                                  AS GL_GRP_L9   ,
        'NIOGO'                                   AS GL_GRP_L10  ,
        'Net Income (Loss)'                       AS GL_GRP_L11  ,
        SYSDATE                                   AS LOADATETIME ,
        'NPAE'                                    AS GL_FLG		 ,
		DATE '${DATE_DATE}' 					  AS BUSINESS_DATE

UNION ALL

SELECT
        '0590400015'                              AS GL          ,
        'Rental contra ROU - Properties office'   AS GL_NAME     ,
        'Contra rental - new business'            AS GL_GRP_L1   ,
        'Contra rental - new business'            AS GL_GRP_L2   ,
        'Contra rental - new business'            AS GL_GRP_L3   ,
        'Contra rental - new business'            AS GL_GRP_L4   ,
        'TDPK'                                    AS GL_GRP_L5   ,
        'Cost of Service Direct - New Businesses' AS GL_GRP_L6   ,
        'Cost of Service'                         AS GL_GRP_L7   ,
        'Total (Net) Expenses'                    AS GL_GRP_L8   ,
        'EBITDA'                                  AS GL_GRP_L9   ,
        'NIOGO'                                   AS GL_GRP_L10  ,
        'Net Income (Loss)'                       AS GL_GRP_L11  ,
        SYSDATE                                   AS LOADATETIME ,
        'NPAE'                                    AS GL_FLG		 ,
		DATE '${DATE_DATE}' 					  AS BUSINESS_DATE

UNION ALL

SELECT
        '0780000025'                      AS GL          ,
        'Corporate tax - deferred - NPAE' AS GL_NAME     ,
        'Deferred Tax'                    AS GL_GRP_L1   ,
        'Deferred Tax'                    AS GL_GRP_L2   ,
        'Deferred Tax'                    AS GL_GRP_L3   ,
        'Deferred Tax'                    AS GL_GRP_L4   ,
        'Deferred Tax'                    AS GL_GRP_L5   ,
        'Deferred Tax'                    AS GL_GRP_L6   ,
        'Deferred Tax'                    AS GL_GRP_L7   ,
        'Deferred Tax'                    AS GL_GRP_L8   ,
        'Tax'                             AS GL_GRP_L9   ,
        'NIOGO'                           AS GL_GRP_L10  ,
        'Net Income (Loss)'               AS GL_GRP_L11  ,
        SYSDATE                           AS LOADATETIME ,
        'NPAE'                            AS GL_FLG		 ,
		DATE '${DATE_DATE}' 			  AS BUSINESS_DATE

UNION ALL

SELECT
        '0518430186'                           AS GL          ,
        'Rental contra ROU - Vehicle Football' AS GL_NAME     ,
        'Football Management cost'             AS GL_GRP_L1   ,
        'Football Management cost'             AS GL_GRP_L2   ,
        'Football Management cost'             AS GL_GRP_L3   ,
        'Football Management cost'             AS GL_GRP_L4   ,
        'Others'                               AS GL_GRP_L5   ,
        'Cost of Service Direct - TV'          AS GL_GRP_L6   ,
        'Cost of Service'                      AS GL_GRP_L7   ,
        'Total (Net) Expenses'                 AS GL_GRP_L8   ,
        'EBITDA'                               AS GL_GRP_L9   ,
        'NIOGO'                                AS GL_GRP_L10  ,
        'Net Income (Loss)'                    AS GL_GRP_L11  ,
        SYSDATE                                AS LOADATETIME ,
        'NPAE'                                 AS GL_FLG	  ,
		DATE '${DATE_DATE}' 				   AS BUSINESS_DATE

UNION ALL

SELECT
        '0630191015'                           AS GL          ,
        'Rental contra Decom.ROU - Properties' AS GL_NAME     ,
        'Contra acct. - Office rental & Shops' AS GL_GRP_L1   ,
        'Contra acct. - Office rental & Shops' AS GL_GRP_L2   ,
        'Contra acct. - Office rental & Shops' AS GL_GRP_L3   ,
        'Contra acct. - Office rental & Shops' AS GL_GRP_L4   ,
        'Contra acct. - Office rental & Shops' AS GL_GRP_L5   ,
        'Office Building Expense'              AS GL_GRP_L6   ,
        'Core OPEX'                            AS GL_GRP_L7   ,
        'Total (Net) Expenses'                 AS GL_GRP_L8   ,
        'EBITDA'                               AS GL_GRP_L9   ,
        'NIOGO'                                AS GL_GRP_L10  ,
        'Net Income (Loss)'                    AS GL_GRP_L11  ,
        SYSDATE                                AS LOADATETIME ,
        'NPAE'                                 AS GL_FLG	  ,
		DATE '${DATE_DATE}' 				   AS BUSINESS_DATE

UNION ALL

SELECT
        '0630191016'                           AS GL          ,
        'Rental contra Decom. - Properties'    AS GL_NAME     ,
        'Contra acct. - Office rental & Shops' AS GL_GRP_L1   ,
        'Contra acct. - Office rental & Shops' AS GL_GRP_L2   ,
        'Contra acct. - Office rental & Shops' AS GL_GRP_L3   ,
        'Contra acct. - Office rental & Shops' AS GL_GRP_L4   ,
        'Contra acct. - Office rental & Shops' AS GL_GRP_L5   ,
        'Office Building Expense'              AS GL_GRP_L6   ,
        'Core OPEX'                            AS GL_GRP_L7   ,
        'Total (Net) Expenses'                 AS GL_GRP_L8   ,
        'EBITDA'                               AS GL_GRP_L9   ,
        'NIOGO'                                AS GL_GRP_L10  ,
        'Net Income (Loss)'                    AS GL_GRP_L11  ,
        SYSDATE                                AS LOADATETIME ,
        'NPAE'                                 AS GL_FLG	  ,
		DATE '${DATE_DATE}' 				   AS BUSINESS_DATE

UNION ALL

SELECT
        '0630190086'                             AS GL          ,
        'Rental contra ROU - Vehicles - NPAE'    AS GL_NAME     ,
        'Contra acct. - transportation expenses' AS GL_GRP_L1   ,
        'Contra acct. - transportation expenses' AS GL_GRP_L2   ,
        'Contra acct. - transportation expenses' AS GL_GRP_L3   ,
        'Contra acct. - transportation expenses' AS GL_GRP_L4   ,
        'Contra acct. - transportation expenses' AS GL_GRP_L5   ,
        'Transportation Expense'                 AS GL_GRP_L6   ,
        'Core OPEX'                              AS GL_GRP_L7   ,
        'Total (Net) Expenses'                   AS GL_GRP_L8   ,
        'EBITDA'                                 AS GL_GRP_L9   ,
        'NIOGO'                                  AS GL_GRP_L10  ,
        'Net Income (Loss)'                      AS GL_GRP_L11  ,
        SYSDATE                                  AS LOADATETIME ,
        'NPAE'                                   AS GL_FLG		,
		DATE '${DATE_DATE}' 					 AS BUSINESS_DATE

UNION ALL

SELECT
        '0610050055'                      AS GL          ,
        'Post retirement benefits - NPAE' AS GL_NAME     ,
        'Post retirement benefit'         AS GL_GRP_L1   ,
        'Post retirement benefit'         AS GL_GRP_L2   ,
        'Post retirement benefit'         AS GL_GRP_L3   ,
        'Post retirement benefit'         AS GL_GRP_L4   ,
        'Post retirement benefit'         AS GL_GRP_L5   ,
        'Personnel Expense'               AS GL_GRP_L6   ,
        'Core OPEX'                       AS GL_GRP_L7   ,
        'Total (Net) Expenses'            AS GL_GRP_L8   ,
        'EBITDA'                          AS GL_GRP_L9   ,
        'NIOGO'                           AS GL_GRP_L10  ,
        'Net Income (Loss)'               AS GL_GRP_L11  ,
        SYSDATE                           AS LOADATETIME ,
        'NPAE'                            AS GL_FLG		 ,
		DATE '${DATE_DATE}' 			  AS BUSINESS_DATE

UNION ALL

SELECT
        '0670031075'                             AS GL          ,
        'Amor. exp.-intangible assets-trademark' AS GL_NAME     ,
        'Intangible assets'                      AS GL_GRP_L1   ,
        'Intangible assets'                      AS GL_GRP_L2   ,
        'Intangible assets'                      AS GL_GRP_L3   ,
        'Intangible assets'                      AS GL_GRP_L4   ,
        'Intangible assets'                      AS GL_GRP_L5   ,
        'Intangible assets'                      AS GL_GRP_L6   ,
        'Intangible assets'                      AS GL_GRP_L7   ,
        'Amortization'                           AS GL_GRP_L8   ,
        'Depreciation & Amortization'            AS GL_GRP_L9   ,
        'NIOGO'                                  AS GL_GRP_L10  ,
        'Net Income (Loss)'                      AS GL_GRP_L11  ,
        SYSDATE                                  AS LOADATETIME ,
        'NPAE'                                   AS GL_FLG		,
		DATE '${DATE_DATE}' 					 AS BUSINESS_DATE

UNION ALL

SELECT
        '0670039085'                      AS GL          ,
        'Amor.exp. ROU - Vehicles - NPAE' AS GL_NAME     ,
        'Other assets'                    AS GL_GRP_L1   ,
        'Other assets'                    AS GL_GRP_L2   ,
        'Other assets'                    AS GL_GRP_L3   ,
        'Other assets'                    AS GL_GRP_L4   ,
        'Other assets'                    AS GL_GRP_L5   ,
        'Other assets'                    AS GL_GRP_L6   ,
        'Other assets'                    AS GL_GRP_L7   ,
        'Amortization'                    AS GL_GRP_L8   ,
        'Depreciation & Amortization'     AS GL_GRP_L9   ,
        'NIOGO'                           AS GL_GRP_L10  ,
        'Net Income (Loss)'               AS GL_GRP_L11  ,
        SYSDATE                           AS LOADATETIME ,
        'NPAE'                            AS GL_FLG		 ,
		DATE '${DATE_DATE}' 			  AS BUSINESS_DATE

UNION ALL

SELECT
        '0670037015'                                     AS GL          ,
        'Amor.exp.decom. ROU - Properties office - NPAE' AS GL_NAME     ,
        'Other assets'                                   AS GL_GRP_L1   ,
        'Other assets'                                   AS GL_GRP_L2   ,
        'Other assets'                                   AS GL_GRP_L3   ,
        'Other assets'                                   AS GL_GRP_L4   ,
        'Other assets'                                   AS GL_GRP_L5   ,
        'Other assets'                                   AS GL_GRP_L6   ,
        'Other assets'                                   AS GL_GRP_L7   ,
        'Amortization'                                   AS GL_GRP_L8   ,
        'Depreciation & Amortization'                    AS GL_GRP_L9   ,
        'NIOGO'                                          AS GL_GRP_L10  ,
        'Net Income (Loss)'                              AS GL_GRP_L11  ,
        SYSDATE                                          AS LOADATETIME ,
        'NPAE'                                           AS GL_FLG		,
		DATE '${DATE_DATE}' 							 AS BUSINESS_DATE

UNION ALL

SELECT
        '0670037016'                                 AS GL          ,
        'Amor.exp.decom. - Properties office - NPAE' AS GL_NAME     ,
        'Other assets'                               AS GL_GRP_L1   ,
        'Other assets'                               AS GL_GRP_L2   ,
        'Other assets'                               AS GL_GRP_L3   ,
        'Other assets'                               AS GL_GRP_L4   ,
        'Other assets'                               AS GL_GRP_L5   ,
        'Other assets'                               AS GL_GRP_L6   ,
        'Other assets'                               AS GL_GRP_L7   ,
        'Amortization'                               AS GL_GRP_L8   ,
        'Depreciation & Amortization'                AS GL_GRP_L9   ,
        'NIOGO'                                      AS GL_GRP_L10  ,
        'Net Income (Loss)'                          AS GL_GRP_L11  ,
        SYSDATE                                      AS LOADATETIME ,
        'NPAE'                                       AS GL_FLG      ,
		DATE '${DATE_DATE}' 						 AS BUSINESS_DATE

UNION ALL

SELECT
        '0670039015'                               AS GL          ,
        'Amor.exp. ROU - Properties office - NPAE' AS GL_NAME     ,
        'Other assets'                             AS GL_GRP_L1   ,
        'Other assets'                             AS GL_GRP_L2   ,
        'Other assets'                             AS GL_GRP_L3   ,
        'Other assets'                             AS GL_GRP_L4   ,
        'Other assets'                             AS GL_GRP_L5   ,
        'Other assets'                             AS GL_GRP_L6   ,
        'Other assets'                             AS GL_GRP_L7   ,
        'Amortization'                             AS GL_GRP_L8   ,
        'Depreciation & Amortization'              AS GL_GRP_L9   ,
        'NIOGO'                                    AS GL_GRP_L10  ,
        'Net Income (Loss)'                        AS GL_GRP_L11  ,
        SYSDATE                                    AS LOADATETIME ,
        'NPAE'                                     AS GL_FLG	  ,
		DATE '${DATE_DATE}' 					   AS BUSINESS_DATE

UNION ALL

SELECT
        '0710150085'                              AS GL          ,
        'Interest expenses ROU - Vehicles - NPAE' AS GL_NAME     ,
        'Interest expense from lease liabilities' AS GL_GRP_L1   ,
        'Interest expense from lease liabilities' AS GL_GRP_L2   ,
        'Interest expense from lease liabilities' AS GL_GRP_L3   ,
        'Interest expense from lease liabilities' AS GL_GRP_L4   ,
        'Interest expense from lease liabilities' AS GL_GRP_L5   ,
        'Interest expense from lease liabilities' AS GL_GRP_L6   ,
        'Interest expense from lease liabilities' AS GL_GRP_L7   ,
        'Interest expense from lease liabilities' AS GL_GRP_L8   ,
        'Interest Expense'                        AS GL_GRP_L9   ,
        'NIOGO'                                   AS GL_GRP_L10  ,
        'Net Income (Loss)'                       AS GL_GRP_L11  ,
        SYSDATE                                   AS LOADATETIME ,
        'NPAE'                                    AS GL_FLG		 ,
		DATE '${DATE_DATE}' 					  AS BUSINESS_DATE

UNION ALL

SELECT
        '0710150015'                                       AS GL          ,
        'Interest expenses ROU - Properties office - NPAE' AS GL_NAME     ,
        'Interest expense from lease liabilities'          AS GL_GRP_L1   ,
        'Interest expense from lease liabilities'          AS GL_GRP_L2   ,
        'Interest expense from lease liabilities'          AS GL_GRP_L3   ,
        'Interest expense from lease liabilities'          AS GL_GRP_L4   ,
        'Interest expense from lease liabilities'          AS GL_GRP_L5   ,
        'Interest expense from lease liabilities'          AS GL_GRP_L6   ,
        'Interest expense from lease liabilities'          AS GL_GRP_L7   ,
        'Interest expense from lease liabilities'          AS GL_GRP_L8   ,
        'Interest Expense'                                 AS GL_GRP_L9   ,
        'NIOGO'                                            AS GL_GRP_L10  ,
        'Net Income (Loss)'                                AS GL_GRP_L11  ,
        SYSDATE                                            AS LOADATETIME ,
        'NPAE'                                             AS GL_FLG	  ,
		DATE '${DATE_DATE}' 							   AS BUSINESS_DATE

UNION ALL

SELECT
        '0710151015'                                         AS GL          ,
        'Interest expenses Decom.ROU-Porperties office-NPAE' AS GL_NAME     ,
        'Interest expense from lease liabilities'            AS GL_GRP_L1   ,
        'Interest expense from lease liabilities'            AS GL_GRP_L2   ,
        'Interest expense from lease liabilities'            AS GL_GRP_L3   ,
        'Interest expense from lease liabilities'            AS GL_GRP_L4   ,
        'Interest expense from lease liabilities'            AS GL_GRP_L5   ,
        'Interest expense from lease liabilities'            AS GL_GRP_L6   ,
        'Interest expense from lease liabilities'            AS GL_GRP_L7   ,
        'Interest expense from lease liabilities'            AS GL_GRP_L8   ,
        'Interest Expense'                                   AS GL_GRP_L9   ,
        'NIOGO'                                              AS GL_GRP_L10  ,
        'Net Income (Loss)'                                  AS GL_GRP_L11  ,
        SYSDATE                                              AS LOADATETIME ,
        'NPAE'                                               AS GL_FLG		,
		DATE '${DATE_DATE}' 								 AS BUSINESS_DATE

UNION ALL

SELECT
        '0710151016'                                         AS GL          ,
        'Interest expenses Decom.- Porperties office - NPAE' AS GL_NAME     ,
        'Interest expense from lease liabilities'            AS GL_GRP_L1   ,
        'Interest expense from lease liabilities'            AS GL_GRP_L2   ,
        'Interest expense from lease liabilities'            AS GL_GRP_L3   ,
        'Interest expense from lease liabilities'            AS GL_GRP_L4   ,
        'Interest expense from lease liabilities'            AS GL_GRP_L5   ,
        'Interest expense from lease liabilities'            AS GL_GRP_L6   ,
        'Interest expense from lease liabilities'            AS GL_GRP_L7   ,
        'Interest expense from lease liabilities'            AS GL_GRP_L8   ,
        'Interest Expense'                                   AS GL_GRP_L9   ,
        'NIOGO'                                              AS GL_GRP_L10  ,
        'Net Income (Loss)'                                  AS GL_GRP_L11  ,
        SYSDATE                                              AS LOADATETIME ,
        'NPAE'                                               AS GL_FLG		,
		DATE '${DATE_DATE}' 								 AS BUSINESS_DATE

UNION ALL

SELECT
        '0750000035'                                AS GL          ,
        'G/L on disposal - ROU - NPAE'              AS GL_NAME     ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L1   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L2   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L3   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L4   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L5   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L6   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L7   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L8   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L9   ,
        'Other Income (Expense)'                    AS GL_GRP_L10  ,
        'Net Income (Loss)'                         AS GL_GRP_L11  ,
        SYSDATE                                     AS LOADATETIME ,
        'NPAE'                                      AS GL_FLG 	   ,
		DATE '${DATE_DATE}' 					    AS BUSINESS_DATE

UNION ALL

SELECT
        '0750000036'                                AS GL          ,
        'G/L on disposal - decommissioning - NPA'   AS GL_NAME     ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L1   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L2   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L3   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L4   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L5   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L6   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L7   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L8   ,
        'Gain (Loss) on asset disposal / Write off' AS GL_GRP_L9   ,
        'Other Income (Expense)'                    AS GL_GRP_L10  ,
        'Net Income (Loss)'                         AS GL_GRP_L11  ,
        SYSDATE                                     AS LOADATETIME ,
        'NPAE'                                      AS GL_FLG	   ,
		DATE '${DATE_DATE}' 						AS BUSINESS_DATE;
