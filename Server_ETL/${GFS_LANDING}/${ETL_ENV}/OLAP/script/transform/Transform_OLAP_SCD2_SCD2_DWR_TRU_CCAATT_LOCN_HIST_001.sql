/*#######################################################################
#  Project       :  DTAC - AEP
#  Script        :  Transform_OLAP_SCD2_SCD2_DWR_TRU_CCAATT_LOCN_HIST_001.sql
#  Team          :  BI
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTB.DWR_TRU_CCAATT_LOCN_HIST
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
#  1.0       Kanokwan R.           2023-05-22         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

CREATE LOCAL TEMPORARY TABLE TEMP_CLSTR_MAST ON COMMIT PRESERVE ROWS AS (
SELECT TRIM(PROVINCE_TH)||'-'||TRIM(AMPHUR_TH)||'-'||TRIM(TUMBON_TH) AS D_KEY_COL
      ,A.*
FROM  (SELECT PROVINCE_TH
             ,CASE WHEN AMPHUR_TH LIKE 'อำเภอ%' THEN REPLACE(AMPHUR_TH,'อำเภอ','')
                   WHEN AMPHUR_TH LIKE 'เขต%' THEN REPLACE(AMPHUR_TH,'เขต','')
                   ELSE AMPHUR_TH END AS AMPHUR_TH
             ,CASE WHEN TUMBON_TH LIKE 'แขวง%' THEN REPLACE(TUMBON_TH,'แขวง','') ELSE TUMBON_TH END AS TUMBON_TH
             ,PP_ZONE_EN AS ZONE_EN
             ,PROVINCE_CD
             ,PROVINCE_EN
             ,AMPHUR_CD
             ,AMPHUR_EN
             ,TUMBON_CD
             ,TUMBON_EN
       FROM  ${DB_AGG}.ODS_DEF_CLSTR_MAST
       WHERE REC_END_DT  = '9999-12-31 23:59:59'
       AND   UPPER(PROVINCE_EN) <> 'UNKNOWN'
      )A
)
SEGMENTED BY HASH(D_KEY_COL) ALL NODES KSAFE 1;

CREATE LOCAL TEMPORARY TABLE TEMP_T_LOCN_MAST ON COMMIT PRESERVE ROWS AS (
SELECT A.*
      ,CASE WHEN T_KEY_COL = 'ชลบุรี-พนัสนิคม-กุฏโง้ง' THEN 'ชลบุรี-พนัสนิคม-กุฎโง้ง'
            WHEN T_KEY_COL = 'อุบลราชธานี-วารินชำราบ-ห้วยขะยุง' THEN 'อุบลราชธานี-วารินชำราบ-ห้วยขะยูง'
            WHEN T_KEY_COL = 'อ่างทอง-วิเศษชัยชาญ-ไผ่จำศีล' THEN 'อ่างทอง-วิเศษชัยชาญ-ไผ่จำศิล'
            WHEN T_KEY_COL = 'เชียงใหม่-แม่วาง-ทุ่งปี๊' THEN 'เชียงใหม่-แม่วาง-ทุ่งปี้'
            WHEN T_KEY_COL = 'อุตรดิตถ์-ท่าปลา-ท่าแฝก' THEN 'อุตรดิตถ์-น้ำปาด-ท่าแฝก'
            /*WHEN T_KEY_COL = 'กรุงเทพมหานคร-บางบอน-คลองบางบอน' THEN 'กรุงเทพมหานคร-บางบอน-บางบอน'*/
            /*WHEN T_KEY_COL = 'นครสวรรค์-เมืองนครสวรรค์-วัดไทรย์' THEN 'นครสวรรค์-เมืองนครสวรรค์-วัดไทร'*/
            /*WHEN T_KEY_COL = 'มหาสารคาม-ยางสีสุราช-สร้างแซ่ง' THEN 'มหาสารคาม-ยางสีสุราช-ขามเรียน'*/
            ELSE T_KEY_COL END AS T_KEY_COL_MAP
FROM  (SELECT CCAATT_CD
             ,RGM
             ,SGMD
             ,SB_DSTRCT_TH
             ,SB_DSTRCT_EN
             ,DSTRCT_TH
             ,DSTRCT_EN
             ,PRVNC_TH
             ,PRVNC_EN
             ,GRP_OF_AMPHUR_CD
             ,GRP_OF_AMPHUR_NM
             ,TRIM(COALESCE(PRVNC_TH,''))||'-'||TRIM(COALESCE(DSTRCT_TH,''))||'-'||TRIM(COALESCE(SB_DSTRCT_TH,'')) AS T_KEY_COL
             ,FILE_NAME
             ,FILE_DATE
       FROM  ${DB_ODS}.DIM_TRU_CCAATT
       WHERE FILE_DATE = '${DATE_DATE}'
      ) A
)
SEGMENTED BY HASH(T_KEY_COL) ALL NODES KSAFE 1;

CREATE LOCAL TEMPORARY TABLE TEMP_LOCN_MAST_MERGE ON COMMIT PRESERVE ROWS AS (
SELECT T.*
      ,COALESCE(D.ZONE_EN, D2.ZONE_EN) AS D_ZONE_EN
      ,COALESCE(D.PROVINCE_CD, D2.PROVINCE_CD) AS D_PROVINCE_CD
      ,COALESCE(D.PROVINCE_EN, D2.PROVINCE_EN) AS D_PROVINCE_EN
      ,COALESCE(D.AMPHUR_CD, D2.AMPHUR_CD) AS D_AMPHUR_CD
      ,COALESCE(D.AMPHUR_EN, D2.AMPHUR_EN) AS D_AMPHUR_EN
      ,COALESCE(D.TUMBON_CD, D2.TUMBON_CD) AS D_TUMBON_CD
      ,COALESCE(D.TUMBON_EN, D2.TUMBON_EN) AS D_TUMBON_EN
      ,CASE WHEN D.PROVINCE_EN IS NULL THEN 'Y' ELSE 'N' END AS MISMATCH_FLAG
FROM  TEMP_T_LOCN_MAST AS T
LEFT  JOIN TEMP_CLSTR_MAST AS D
ON    T.T_KEY_COL = D.D_KEY_COL
LEFT  JOIN TEMP_CLSTR_MAST AS D2
ON    T.T_KEY_COL_MAP = D2.D_KEY_COL
AND   D.PROVINCE_EN IS NULL
);

UPDATE TEMP_LOCN_MAST_MERGE AS T
SET    D_PROVINCE_CD = M.PROVINCE_CD
      ,D_PROVINCE_EN = M.PROVINCE_EN
      ,D_AMPHUR_CD = M.AMPHUR_CD
      ,D_AMPHUR_EN = M.AMPHUR_EN
FROM  (SELECT DISTINCT PROVINCE_CD, PROVINCE_EN, AMPHUR_CD, AMPHUR_EN, PROVINCE_TH, AMPHUR_TH FROM TEMP_CLSTR_MAST) AS M
WHERE T.PRVNC_TH = M.PROVINCE_TH
AND   T.DSTRCT_TH = M.AMPHUR_TH
AND   (UPPER(T.SB_DSTRCT_TH) LIKE 'DUMMY%' OR T.SB_DSTRCT_TH = 'ไม่ระบุ')
AND   T.MISMATCH_FLAG = 'Y'
AND   T.D_PROVINCE_EN IS NULL
;

UPDATE TEMP_LOCN_MAST_MERGE AS T
SET    D_PROVINCE_CD = M.PROVINCE_CD
      ,D_PROVINCE_EN = M.PROVINCE_EN
FROM  (SELECT DISTINCT PROVINCE_CD, PROVINCE_EN, PROVINCE_TH FROM TEMP_CLSTR_MAST) AS M
WHERE T.PRVNC_TH = M.PROVINCE_TH
AND   T.MISMATCH_FLAG = 'Y'
AND   T.D_PROVINCE_EN IS NULL
;

/* -------------------------------------------------------------
 INSERT TO TARGET TABLE > DWR_TRU_CCAATT_LOCN_HIST
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(      CCAATT_CD
      ,RGM
      ,SGMD
      ,SB_DSTRCT_TH
      ,SB_DSTRCT_EN
      ,DSTRCT_TH
      ,DSTRCT_EN
      ,PRVNC_TH
      ,PRVNC_EN
      ,GRP_OF_AMPHUR_CD
      ,GRP_OF_AMPHUR_NM
      ,T_KEY_COL
      ,T_KEY_COL_MAP
      ,D_PROVINCE_CD
      ,D_PROVINCE_EN
      ,D_AMPHUR_CD
      ,D_AMPHUR_EN
      ,D_TUMBON_CD
      ,D_TUMBON_EN
      ,MISMATCH_FLAG
      ,FILE_NAME
      ,FILE_DATE
      ,RCRD_STRT_DT
)
SELECT CCAATT_CD
      ,RGM
      ,SGMD
      ,SB_DSTRCT_TH
      ,SB_DSTRCT_EN
      ,DSTRCT_TH
      ,DSTRCT_EN
      ,PRVNC_TH
      ,PRVNC_EN
      ,GRP_OF_AMPHUR_CD
      ,GRP_OF_AMPHUR_NM
      ,T_KEY_COL
      ,T_KEY_COL_MAP
      ,UPPER(COALESCE(D_PROVINCE_CD,'-1')) AS D_PROVINCE_CD
      ,UPPER(COALESCE(D_PROVINCE_EN,'UNKNOWN')) AS D_PROVINCE_EN
      ,UPPER(COALESCE(D_AMPHUR_CD,'-1')) AS D_AMPHUR_CD
      ,UPPER(COALESCE(D_AMPHUR_EN,'UNKNOWN')) AS D_AMPHUR_EN
      ,UPPER(COALESCE(D_TUMBON_CD,'-1')) AS D_TUMBON_CD
      ,UPPER(COALESCE(D_TUMBON_EN,'UNKNOWN')) AS D_TUMBON_EN
      ,MISMATCH_FLAG
      ,FILE_NAME AS FILE_NAME
      ,FILE_DATE AS FILE_DATE	  	  
      ,'${DATE_DATE}'::DATE AS RCRD_STRT_DT
FROM  TEMP_LOCN_MAST_MERGE
;
