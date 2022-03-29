/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_SNP_DAIL_SUBR_LOCN_002.sql
#  Project              :  DTAC - AEP
#  Process name         :  SNP_DAIL_SUBR_LOCN
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_SNP_DAIL_SUBR_LOCN
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTC.SNP_DAIL_SUBR_LOCN
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VAETICA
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
#  1.0     Gun T.           2021-02-22               Get information about First Use.
#                                                    Most 1,4 weeks location tumbol,amphur,province.
#                                                    Get default location by Numbering Plan.
#  ---------------------------------------------------------------------
########################################################################*/
-- ---------------------------------------------------------------------
-- 2. Get First use loaction (tumbol,amphur,province)
-- ---------------------------------------------------------------------
-- VOL_NO_FRST_USG 310
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_T12;

CREATE TABLE ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_T12
AS(
SELECT 
      SBSL.CURR_SBSCRPN_ID
     ,SBSL.SUBR_ID
     ,SBSL.ACCT_TYPE_CD
FROM ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_PROFILE AS SBSL
LEFT JOIN DTPVTA.SNP_DAIL_SUBR_LOCN               AS SDSL
  ON  SBSL.SUBR_ID = SDSL.SUBR_ID
  AND SDSL.DT      = '${PREV_DATE_DATE}'::DATE
WHERE SBSL.SWTCH_ON_DT::DATE BETWEEN '${PREV_DATE_DATE[30]}'::DATE AND '${DATE_DATE}'::DATE
  AND SDSL.FRST_USG_DT IS NULL
 )
 SEGMENTED BY HASH(CURR_SBSCRPN_ID) ALL NODES;

-- DTPVTC.USG_T_FRST_USE_LOCATION_DAILY
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_FUSG; -- T14

CREATE TABLE ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_FUSG
AS (
 SELECT 
     FUS.SBSCRPN_ID
    ,NSB.SUBR_ID
    ,FUS.FRST_USG_DTTM
    ,FUS.FRST_USG_TMBN_CD
    ,FUS.FRST_USG_AMPHUR_CD
    ,FUS.FRST_USG_PROVNC_CD
    ,FUS.FRST_USG_CELL_SITE_ID
    ,NSB.ACCT_TYPE_CD
 FROM  ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_T12    AS NSB
 INNER JOIN DTPVTC.USG_T_FRST_USE_LOCATION_DAILY   AS FUS
  ON   NSB.CURR_SBSCRPN_ID = FUS.SBSCRPN_ID
 WHERE FUS.BUSINESS_DATE = '${DATE_DATE}'::DATE 
)
SEGMENTED BY HASH(SUBR_ID) ALL NODES;

-- ---------------------------------------------------------------------
-- 3. Get 1,4 Weeks most use location.
-- ---------------------------------------------------------------------
-- VOL_L4W_BUCW 353
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_T15;

CREATE TABLE ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_T15
AS (
SELECT  MAX(WEEK_DT) AS WEEK_DT
   FROM DTPVTA.SNP_LOCTR_SUBR
   WHERE WEEK_DT <= DATE '${DATE_DATE}'
);

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_CLSM;

CREATE TABLE ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_CLSM
AS (
 SELECT 
    CLSTR_CD
   ,PROVINCE_CD
   ,AMPHUR_CD
   ,TUMBON_CD
   ,ACCT_TYPE_CD
 FROM  DTPVTA.ODS_DEF_CLSTR_MAST_POPP
 WHERE '${DATE_DATE}'::DATE BETWEEN REC_START_DT AND REC_END_DT
)
SEGMENTED BY HASH(PROVINCE_CD,AMPHUR_CD,TUMBON_CD,ACCT_TYPE_CD) ALL NODES;

	
-- VOL_LOCTR_SUBR 361
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_LOCTR; -- T16

CREATE TABLE ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_LOCTR
AS (
SELECT
      SDSP.SUBR_ID          AS SUBR_ID
     ,SDSP.CURR_SBSCRPN_ID
	 ,SDSP.ACCT_TYPE_CD
     ,(CASE WHEN SDSP.ACCT_TYPE_CD = 0 THEN 'Prepaid'
            WHEN SDSP.ACCT_TYPE_CD = 1 THEN 'Postpaid'
       END)                 AS ACCT_TYPE
     ,BUCW.WEEK_DT          AS DATA_DT
     ,BUCW.L1W_CELL_SITE_ID
     ,BUCW.L1W_TMBN_CD
     ,BUCW.L1W_AMPHUR_CD
     ,BUCW.L1W_PROVNC_CD
     ,CLSM_L1W.CLSTR_CD     AS L1W_CLSTR_CD
     ,BUCW.L4W_CELL_SITE_ID
     ,BUCW.L4W_TMBN_CD
     ,BUCW.L4W_AMPHUR_CD
     ,BUCW.L4W_PROVNC_CD
     ,CLSM_L4W.CLSTR_CD     AS L4W_CLSTR_CD
FROM ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_PROFILE  AS SDSP  -- VOL_SBSCRPN_LOGIC --
LEFT JOIN
 (
   SELECT * FROM DTPVTA.SNP_LOCTR_SUBR
   WHERE WEEK_DT = (SELECT MAX(WEEK_DT) FROM DTPVTT.USAGE_SNP_DAIL_SUBR_LOCN_T15)
 )                                                  AS BUCW
    ON SDSP.SUBR_ID = BUCW.SUBR_ID
-- Most use 1 weeks
LEFT JOIN ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_CLSM AS CLSM_L1W
    ON  CLSM_L1W.PROVINCE_CD  = BUCW.L1W_PROVNC_CD
    AND CLSM_L1W.AMPHUR_CD    = BUCW.L1W_AMPHUR_CD
    AND CLSM_L1W.TUMBON_CD    = BUCW.L1W_TMBN_CD
    AND CLSM_L1W.ACCT_TYPE_CD = SDSP.ACCT_TYPE_CD
-- Most use 4 weeks
LEFT JOIN ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_CLSM AS CLSM_L4W
    ON  CLSM_L4W.PROVINCE_CD  = BUCW.L4W_PROVNC_CD
    AND CLSM_L4W.AMPHUR_CD    = BUCW.L4W_AMPHUR_CD
    AND CLSM_L4W.TUMBON_CD    = BUCW.L4W_TMBN_CD
    AND CLSM_L4W.ACCT_TYPE_CD = SDSP.ACCT_TYPE_CD
)
SEGMENTED BY HASH(SUBR_ID) ALL NODES;

-- ---------------------------------------------------------------------
-- 4. Get default location by Numbering Plan.
-- ---------------------------------------------------------------------
-- VOL_NUM_PLAN 442 : Get Dimension Numbering Plan location.

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_PLAN; -- T18

CREATE TABLE ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_PLAN
AS(
SELECT
    S.CURR_SBSCRPN_ID             AS CURR_SBSCRPN_ID
   ,R.REGN_CD                     AS REG_CD
FROM ${DB_STAGE}.USAGE_SNP_DAIL_SUBR_LOCN_PROFILE AS S,
     DTPVTB.DEF_MAP_AREA_REGN    AS R
WHERE S.SWON_AREA_CODE = R.AREA_CD
 and '${DATE_DATE}'::DATE BETWEEN R.START_DATE AND R.END_DATE
GROUP BY 1,2
)
SEGMENTED BY HASH(CURR_SBSCRPN_ID) ALL NODES;
