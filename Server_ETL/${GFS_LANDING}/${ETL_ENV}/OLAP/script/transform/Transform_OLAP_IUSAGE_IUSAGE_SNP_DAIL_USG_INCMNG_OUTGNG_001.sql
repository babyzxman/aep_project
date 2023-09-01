/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_SNP_DAIL_USG_INCMNG_OUTGNG_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  SNP_DAIL_USG_INCMNG_OUTGNG
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  IUSAGE_SNP_DAIL_USG_INCMNG_OUTGNG
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.SNP_DAIL_USG_INCMNG_OUTGNG
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Thanyalak S.            2020-11-04              Initial Version
#  2.0     Nathawut K.          2023-08-24                 Add condition step Incoming On-Net CBS >> COALESCE(A.TRMNG_HM_NTWK_OPR_ID,'-1') <> '1007'
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_SNP_DAIL_USG_INCMNG_OUTGNG_T01;

CREATE TABLE ${DB_STAGE}.IUSAGE_SNP_DAIL_USG_INCMNG_OUTGNG_T01 AS (
select NTWK_CD as NTWK_CD
FROM ${DB_AGG}.NTWK
WHERE NTWK_NM IN ('DTAC','DTN(Domestic)','DTNFIXED','DTN-FIXED')
group by 1
);

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_SNP_DAIL_USG_INCMNG_OUTGNG_T02;

CREATE TABLE ${DB_STAGE}.IUSAGE_SNP_DAIL_USG_INCMNG_OUTGNG_T02 AS (
SELECT CAST(A.NTWK_ACTY_START_DT AS VARCHAR(10)) AS DT,
       CHRGD_SBSCRPN_ID AS SBSCRPN_ID,
       USG_SRVC_PROD_ID,
       CAST('Outgoing' AS VARCHAR(20)) AS USG_TYPE
FROM   ${DB_COMMON}.USG_A_USAGE_DAILY A
WHERE  DATA_DT = '${DATE_DATE}'
AND    PRE_PST_NOW_PMT_CD IN ('0', '1') --Prepaid = 0 Add new Postpaid = 1
AND    CHRGD_SBSCRPN_ID IS NOT NULL
);

-- Incoming On-Net CBS
-- VOL_CDR
INSERT INTO ${DB_STAGE}.IUSAGE_SNP_DAIL_USG_INCMNG_OUTGNG_T02
SELECT CAST(A.NTWK_ACTY_START_DT AS VARCHAR(10)) AS DT,
       A.TRMNG_SBSCRPN_ID AS SBSCRPN_ID, -->> A.TRMNG_SBSCRPN_ID AS SBSCRPN_ID,
       A.USG_SRVC_PROD_ID,
       CAST('Incoming' AS VARCHAR(20)) AS USG_TYPE
FROM   ${DB_COMMON}.USG_A_USAGE_DAILY A
JOIN   ${DB_AGG}.DIM_CALL_TYPE C
ON     A.USG_SRVC_PROD_ID = C.USG_SRVC_PROD_ID
WHERE  DATA_DT = '${DATE_DATE}'
AND    PRE_PST_NOW_PMT_CD IN ('0', '1') --Prepaid = 0 Add new Postpaid = 1
AND    TRMNG_SBSCRPN_ID IS NOT NULL
AND    A.NTWK_ACTY_PATH_TYPE_CD = 0 -- On-Net
AND    C.CALL_TYPE_GRP in ('SMS','MMS','Voice')
AND    COALESCE(A.TRMNG_HM_NTWK_OPR_ID,'-1') <> '1007'
GROUP BY 1, 2, 3;

-- Incoming Off-Net
-- VOL_CDR

INSERT INTO ${DB_STAGE}.IUSAGE_SNP_DAIL_USG_INCMNG_OUTGNG_T02
SELECT CAST(A.NTWK_ACTY_START_DT AS VARCHAR(10)) AS DT,
       A.SBSCRPN_ID,
       CAST(COALESCE(A.AIRTM_TYPE_CD, -1) AS VARCHAR(50)) AS USG_SRVC_PROD_ID,
       CAST('Incoming' AS VARCHAR(20)) AS USG_TYPE
FROM   ${DB_COMMON}.IC_USAGE_DAILY AS A -- DTPHTC.IC_USAGE_DAILY
WHERE  A.NTWK_ACTY_DIRCTN_CD = 1 -- Incoming
AND   CAST(A.ORIGNG_NTWK_CD AS VARCHAR) NOT IN (SELECT NTWK_CD FROM ${DB_STAGE}.IUSAGE_SNP_DAIL_USG_INCMNG_OUTGNG_T01)
AND    A.DATA_DATE = '${DATE_DATE}'
AND    A.SBSCRPN_ID IS NOT NULL
GROUP BY DT,SBSCRPN_ID,USG_SRVC_PROD_ID;

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_SNP_DAIL_USG_INCMNG_OUTGNG_T03;

CREATE TABLE ${DB_STAGE}.IUSAGE_SNP_DAIL_USG_INCMNG_OUTGNG_T03 AS (
SELECT
    A.DT,
    COALESCE(B.SUBR_ID, A.SBSCRPN_ID) AS SUBR_ID, ---COALESCE(ROOT_SUB,NEW_SUB)
    A.USG_SRVC_PROD_ID,
    A.USG_TYPE AS INCMNG_OUTGNG_IND
FROM ${DB_STAGE}.IUSAGE_SNP_DAIL_USG_INCMNG_OUTGNG_T02 A
LEFT JOIN ${DB_COMMON}.SBSCRPN_LOGIC B
ON A.SBSCRPN_ID = B.CURR_SBSCRPN_ID
AND A.SBSCRPN_ID IS NOT NULL
GROUP BY 1, 2, 3, 4
);

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};
/* Insert into ready to target */
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
    dt,
	SUBR_ID,
	usg_srvc_prod_id,
	INCMNG_OUTGNG_IND,
    EXECUTION_ID,
    PROCESS_NAME,
    DW_LAST_UPDATE_TIME,
    BUSINESS_DATE
)SELECT
    dt,
	SUBR_ID,
	usg_srvc_prod_id,
	INCMNG_OUTGNG_IND,
    CAST('${EXECUTION_ID}' AS DECIMAL(38,0))    AS EXECUTION_ID,
    CAST('${PROCESS_NAME}'AS VARCHAR(300))      AS PROCESS_NAME,
    CAST(current_timestamp() AS TIMESTAMP)      AS DW_LAST_UPDATE_TIME,
    CAST('${DATE_DATE}' AS VARCHAR(10))         AS BUSINESS_DATE
FROM ${DB_STAGE}.IUSAGE_SNP_DAIL_USG_INCMNG_OUTGNG_T03;

