/*#######################################################################
#  Project       :  BNIC
#  Script        :  Transform_OLAP_VCDMNW_VCDM_NW_AGG_SUBS_REV_CELLSITE_M_010.sql
#  Team          :  BI
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  EDWACS.NW_AGG_SUBS_REV_CELLSITE_M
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
#  Version   Changed By              Date              Descriptions
#  ---------------------------------------------------------------------
#  1.0       Naruebej H.            2024-10-10         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/


DROP TABLE IF EXISTS ${DB_STAGE}.TMP_TRU_AGG_REV_SUBS_CELLSITE_MTH_N;

CREATE TABLE ${DB_STAGE}.TMP_TRU_AGG_REV_SUBS_CELLSITE_MTH_N LIKE ${DB_AGG}.NW_AGG_SUBS_REV_CELLSITE_M INCLUDING PROJECTIONS;

INSERT INTO ${DB_STAGE}.TMP_TRU_AGG_REV_SUBS_CELLSITE_MTH_N
SELECT
 'T' AS CUSTOMER_OWNER
,CDR.CALL_ST_TM_KEY_MTH AS KEY_MTH
,CDR.PROD_KEY
,CDR.IMSI
,CDR.FIRSTCGI AS CELL_ID
,CDR.CELL_NM
,CDR.STD_SITE_NM
,CDR.STD_SITE_REF
,CDR.CCAATT_CD
,CDR.LATITUDE
,CDR.LONGTITUDE
,LOCN.PROVINCE_EN AS PROVINCE_NM
,LOCN.DISTRICT_EN AS AMPHUR_NM
,LOCN.SUB_DISTRICT_EN AS TUMBON_NM
,CASE WHEN upper(CDR.PROD_CTGRY) = 'PREPAY' 
        then 'Prepaid'
      WHEN upper(CDR.PROD_CTGRY) = 'POSTPAY' 
        then 'Postpaid'
END AS PROD_CTGRY
,CASE WHEN upper(PROD_CTGRY) = 'PREPAY'  THEN CDR.ACCT_CLASS_NM
      WHEN upper(PROD_CTGRY) = 'POSTPAY' THEN
           CASE WHEN CDR.ACCT_CLASS_NM = 'I' THEN 'Individual'
                WHEN CDR.ACCT_CLASS_NM = 'B' THEN 'SME'
                WHEN CDR.ACCT_CLASS_NM = 'C' THEN 'Corporate'
           END
      END AS ACCT_CLASS_NM
,CDR.CUSTOMER_GRP
,CDR.TOTAL_REV_AMT AS REV_AMT
,CDR.TOTAL_ALLOC_REV_AMT   AS ALLOC_REV_AMT
,CDR.SUM_VOICE_IN_DUR_MIN  AS VOICE_IN_MIN
,CDR.SUM_VOICE_OUT_DUR_MIN AS VOICE_OUT_MIN
,CDR.SUM_DATA_VOL_MB       AS DATA_MB
,CDR.SITE_RANK
,CDR.ALLOC_TYPE
,CDR.PCT_ALLOC
,CDR.PCT_ACCUM
,CDR.PCT80_FLG
,CDR.HD_LOADDATE AS SRC_LOAD_DT_TM
,'${DATE_DATE}'::TIMESTAMP(0) AS LOAD_DT_TM
,CONCAT('30',CALL_ST_TM_KEY_MTH)::INT AS PAR_KEY_MTH
,'VCDM_NW_AGG_SUBS_REV_CELLSITE_M'  AS PROCESS_NAME
FROM ${DB_ODS}.TRU_AGG_REV_SUBS_CELLSITE_MTH AS CDR
LEFT JOIN ${DB_STAGE}.TMP_TRU_DIM_CELLSITE_LOCATION_NEW AS LOCN
  ON LOCN.SUB_DISTRICT_TH = CDR.SUB_DISTRICT_TH
 AND LOCN.DISTRICT_TH     = CDR.DISTRICT_TH
 AND LOCN.PROVINCE_TH     = CDR.PROVINCE_TH
WHERE VC_PAR_KEY = ${MONTH_ID}
AND CDR.PROD_KEY IS NULL
;

-- Copy data from temp to target table 
SELECT copy_table(
'${DB_STAGE}.TMP_TRU_AGG_REV_SUBS_CELLSITE_MTH_N',
'${DB_AGG}.NW_AGG_SUBS_REV_CELLSITE_M'
);

DROP TABLE IF EXISTS ${DB_STAGE}.TMP_TRU_DIM_CELLSITE_LOCATION_NEW;
DROP TABLE IF EXISTS ${DB_STAGE}.TMP_TRU_AGG_REV_SUBS_CELLSITE_MTH_N;

