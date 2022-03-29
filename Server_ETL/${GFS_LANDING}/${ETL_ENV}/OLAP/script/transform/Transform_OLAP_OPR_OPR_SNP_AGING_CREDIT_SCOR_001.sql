/*#######################################################################
#  Script          :  Transform_OLAP_OPR_OPR_SNP_AGING_CREDIT_SCOR_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  OPR_SNP_AGING_CREDIT_SCOR
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose      : SQL Script for load semantic table SNP_AGING_CREDIT_SCOR
#  --------------------------------------------------------------------
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#               : ${MONTH_ID} Month Of Source Data
#  SOURCE TABLE : ${DB_STAGE}.BACKUP_AGING
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.SNP_AGING_CREDIT_SCOR
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT
#      ${DB_ODS}   =  DTPVTO
#      ${DB_TMP}   =  DTPVTT
#      ${DB_BASE}  =  DTPVTB
#      ${DB_OPR}   =  DTPVTA_OPR
#      ${DB_OPR}   =  DTPVTC
#      ${DB_AGG}   =  DTPVTA
#      ${DB_MN}    =  DTPVTA_MN
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Watcharin KO.         2021-03-15      Initial Version
#  1.1       Kosin Y.         	   2022-01-24      Add where Condition : SCRIPT_GROUP = 'ALL'
#
########################################################################*/

CREATE LOCAL TEMPORARY TABLE VOL_BUSINESSDATE ON COMMIT PRESERVE ROWS AS
(
SELECT A.*
     ,EXTRACT(YEAR FROM ADD_MONTHS(A.BUSINESSDATE,-1))*100 + EXTRACT(MONTH FROM ADD_MONTHS(A.BUSINESSDATE,-1)) AS PO_CREDIT_SCOR_KEY_MNTH
FROM (

SELECT 
 1 AS X_ID
,ADD_MONTHS(CAST(MNTH_ID||'01' AS DATE),+1)-1 AS BUSINESSDATE 
,MNTH_ID
FROM ${DB_OPR}.BACKUP_AGING
WHERE SCRIPT_GROUP = 'ALL'
GROUP BY 1,2,3

) A
) SEGMENTED BY HASH(X_ID) ALL NODES;

CREATE LOCAL TEMPORARY TABLE VOL_SNP_AGING_CREDIT_SCOR ON COMMIT PRESERVE ROWS AS
(
SELECT
     MNTH_ID
    ,CUST_NUMB
    ,COMP_CD
    ,PROD_ID
    ,TRANS_TYPE
    ,CUST_GRP
    ,VAT_TYPE
    ,MAX(RISK_SCORE) AS MAX_RISK_SCORE
    --,CASE WHEN CUST_GRP='COP' THEN NULL
    --      WHEN MAX(RISK_SCORE) > 0.86 THEN 'HIGH RISK'
    --      ELSE 'LOW RISK' END AS RISK_CLASS
	,NULL AS RISK_CLASS
    ,SUM(TOTAL_OPEN_AMT ::DEC(38,2)) AS TOTAL_OPEN_AMT
    ,SUM(IN_DUE         ::DEC(38,2)) AS IN_DUE
    ,SUM(OVERDUE_1      ::DEC(38,2)) AS OVERDUE_1
    ,SUM(OVERDUE_31     ::DEC(38,2)) AS OVERDUE_31
    ,SUM(OVERDUE_61     ::DEC(38,2)) AS OVERDUE_61
    ,SUM(OVERDUE_91     ::DEC(38,2)) AS OVERDUE_91
    ,SUM(OVERDUE_121    ::DEC(38,2)) AS OVERDUE_121
    ,SUM(OVERDUE_151    ::DEC(38,2)) AS OVERDUE_151
    ,SUM(OVERDUE_181    ::DEC(38,2)) AS OVERDUE_181
    ,SUM(OVERDUE_211    ::DEC(38,2)) AS OVERDUE_211
    ,SUM(OVERDUE_241    ::DEC(38,2)) AS OVERDUE_241
    ,SUM(OVERDUE_271    ::DEC(38,2)) AS OVERDUE_271
    ,SUM(OVERDUE_301    ::DEC(38,2)) AS OVERDUE_301
    ,SUM(OVERDUE_331    ::DEC(38,2)) AS OVERDUE_331
    ,SUM(OVERDUE_365    ::DEC(38,2)) AS OVERDUE_365
    ,'CAGIV004_02.sql' AS SCRIPT_NAME
FROM ${DB_OPR}.BACKUP_AGING
WHERE SCRIPT_GROUP = 'ALL'
GROUP BY 1,2,3,4,5,6,7
) SEGMENTED BY HASH(MNTH_ID ,CUST_NUMB,COMP_CD,PROD_ID,TRANS_TYPE,CUST_GRP,VAT_TYPE ) ALL NODES;

-----------------------------------------------------------------------------------------------------------------------------

------------------------------------------------------------------------------------------------------------------------------
-- INSERT TO TARGET TABLE
DELETE FROM ${DB_OPR}.SNP_AGING_CREDIT_SCOR
WHERE MNTH_ID IN (SELECT MNTH_ID FROM VOL_BUSINESSDATE );

INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}  (
     MNTH_ID
    ,COMP_CD
    ,PROD_ID
    ,TRANS_TYPE
    ,CUST_GRP
    ,VAT_TYPE
    ,RISK_CLASS
    ,TOTAL_OPEN_AMT
    ,IN_DUE
    ,OVERDUE_1
    ,OVERDUE_31
    ,OVERDUE_61
    ,OVERDUE_91
    ,OVERDUE_121
    ,OVERDUE_151
    ,OVERDUE_181
    ,OVERDUE_211
    ,OVERDUE_241
    ,OVERDUE_271
    ,OVERDUE_301
    ,OVERDUE_331
    ,OVERDUE_365
    ,SCRIPT_NAME
    ,BUSINESS_DATE
)
SELECT
     MNTH_ID
    ,COMP_CD
    ,PROD_ID
    ,TRANS_TYPE
    ,CUST_GRP
    ,VAT_TYPE
    ,RISK_CLASS
    ,SUM(TOTAL_OPEN_AMT ::DEC(38,2)) AS TOTAL_OPEN_AMT
    ,SUM(IN_DUE         ::DEC(38,2)) AS IN_DUE
    ,SUM(OVERDUE_1      ::DEC(38,2)) AS OVERDUE_1
    ,SUM(OVERDUE_31     ::DEC(38,2)) AS OVERDUE_31
    ,SUM(OVERDUE_61     ::DEC(38,2)) AS OVERDUE_61
    ,SUM(OVERDUE_91     ::DEC(38,2)) AS OVERDUE_91
    ,SUM(OVERDUE_121    ::DEC(38,2)) AS OVERDUE_121
    ,SUM(OVERDUE_151    ::DEC(38,2)) AS OVERDUE_151
    ,SUM(OVERDUE_181    ::DEC(38,2)) AS OVERDUE_181
    ,SUM(OVERDUE_211    ::DEC(38,2)) AS OVERDUE_211
    ,SUM(OVERDUE_241    ::DEC(38,2)) AS OVERDUE_241
    ,SUM(OVERDUE_271    ::DEC(38,2)) AS OVERDUE_271
    ,SUM(OVERDUE_301    ::DEC(38,2)) AS OVERDUE_301
    ,SUM(OVERDUE_331    ::DEC(38,2)) AS OVERDUE_331
    ,SUM(OVERDUE_365    ::DEC(38,2)) AS OVERDUE_365
    ,'CAGIV004_02.sql' AS SCRIPT_NAME
    ,'${DATE_DATE}'     ::DATE AS BUSINESS_DATE
FROM VOL_SNP_AGING_CREDIT_SCOR
GROUP BY 1,2,3,4,5,6,7;
