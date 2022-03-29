------------------------------------------------------------------------------
-- Script Name    : Export_CORP_USG_REVN_CUST.sql
-- Description    : Q102578 TOT2300MHZ
-- Script Author  : Khachornpop W.
-- Created Date   : 2017-08-08
-- Change Log     :
-- 2020-09-08     : Nattapon B. On Header remove system table migration to Vertica
------------------------------------------------------------------------------

--Header
SELECT
    'ID_NUMB'           ,
    'CUST_NUMB'         ,
    'CUST_TITL'         ,
    'CUST_FRST_NAME'    ,
    'CUST_LAST_NAME'    ,
    'INVC_TYPE_CODE'    ,
    'INVC_TYPE_DESC'    ,
    'GRUP_CODE'         ,
    'GRUP_NAME'         ,
    'SEGM_CODE'         ,
    'SEGM_NAME'         ,
    'BUSS_TYPE_CODE'    ,
    'BUSS_TYPE_NAME'    ,
    'PACK_TYPE_GRUP'    ,
    'PACK_TYPE_DESC'    ,
    'PACK_MAIN_CODE'    ,
    'PACK_DESC'         ,
    'COMPANY_CODE'      ,
    'NCALL_4G_2300'     ,
    'AMNT_4G_2300'      ,
    'KBY_4G_2300'       ,
    'MOU_4G_2300'
;

--Data
SELECT TRIM(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',ID_NUMB) AS VARCHAR(255)))
    ,TRIM(CAST(CUST_NUMB AS VARCHAR(255)))
    ,TRIM(CAST(CUST_TITL AS VARCHAR(255)))
    ,TRIM(CAST(DTPVTB.SECUREACCESS('Unicode',CUST_FRST_NAME) AS VARCHAR(255)))
    ,TRIM(CAST(DTPVTB.SECUREACCESS('Unicode',CUST_LAST_NAME) AS VARCHAR(255)))
    ,TRIM(CAST(INVC_TYPE_CODE AS VARCHAR(255)))
    ,TRIM(CAST(INVC_TYPE_DESC AS VARCHAR(255)))
    ,TRIM(CAST(GRUP_CODE AS VARCHAR(255)))
    ,TRIM(CAST(GRUP_NAME AS VARCHAR(255)))
    ,TRIM(CAST(SEGM_CODE AS VARCHAR(255)))
    ,TRIM(CAST(SEGM_NAME AS VARCHAR(255)))
    ,TRIM(CAST(BUSS_TYPE_CODE AS VARCHAR(255)))
    ,TRIM(CAST(BUSS_TYPE_NAME AS VARCHAR(255)))
    ,TRIM(CAST(PACK_TYPE_GRUP AS VARCHAR(255)))
    ,TRIM(CAST(PACK_TYPE_DESC AS VARCHAR(255)))
    ,TRIM(CAST(PACK_MAIN_CODE AS VARCHAR(255)))
    ,TRIM(CAST(PACK_DESC AS VARCHAR(255)))
    -- ,CASE WHEN ISSU_ORG_PARTY_ID = 421856739 THEN 'dtac'
    --       WHEN ISSU_ORG_PARTY_ID = 422455383 THEN 'dtn' ELSE '' END
    ,CASE WHEN ISSU_ORG_PARTY_ID = '10' THEN 'dtac'
          WHEN ISSU_ORG_PARTY_ID = '20' THEN 'dtn' ELSE '' END    
    ,TRIM(CAST(NCALL_4G_2300 AS VARCHAR(255)))
    ,to_char(AMNT_4G_2300,'FM99999999990.9990')
    ,to_char(KBY_4G_2300,'FM99999999990.9990')
    ,to_char(MOU_4G_2300,'FM99999999990.90')
FROM ${TGTVDB}.OB_CORP_USG_REVN
WHERE MNTH_ID = ${G_MNTH}
AND (AMNT_4G_2100 > 0 OR KBY_4G_2100 > 0 OR MOU_4G_2100 > 0)

;
