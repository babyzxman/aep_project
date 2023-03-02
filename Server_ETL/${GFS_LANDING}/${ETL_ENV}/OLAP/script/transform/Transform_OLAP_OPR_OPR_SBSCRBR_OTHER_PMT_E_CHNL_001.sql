/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_SBSCRBR_OTHER_PMT_E_CHNL
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table SBSCRBR_OTHER_PMT_E_CHNL
#
#  VARIABLE     : ${BUSINESSDATE} Date Of Source Data
#  SOURCE TABLE : DTPVTB.DWR_AR_CFG_PARAM_COMP_CODE_HIST
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_DIC_CHANNEL
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_DIC_PAYMENT_METHOD
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_DIC_TRX_TYPE
#  SOURCE TABLE : DTPVTB.DWR_CBS_BLL_TS_AUTHFIELD
#  SOURCE TABLE : DTPVTB.DEF_BMAP_STANDARD_MAP
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_LOG_REQUEST
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_DIC_BANK_INFO
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_TS_I18N_RESOURCE
#  SOURCE TABLE : DTPVTB.DWR_CBS_BLL_T_BME_ORGANIZATION
#  SOURCE TABLE : DTPVTA.DIM_CO_TYPE
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_CUST_EXT_PRINT_SRC
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.SBSCRBR_OTHER_PMT_E_CHNL
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT        ** TO READ FROM T2 TABLE         **
#      ${DB_ODS}   =  DTPVTO        ** FROM ODS WORK DB              **
#      ${DB_TMP}   =  DTPVTT        ** TO CREATE TEMP TABLE          **
#      ${DB_BASE}  =  DTPVTB        ** BAST TABLE                    **
#      ${DB_OPR}   =  DTPVTA_OPR    ** TO INSERT LOG TABLE T3        **
#      ${DB_OPR}   =  DTPVTC        ** TO DEV T3                     **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Chusakulchat R.       01-10-2020      Initial Version
#  1.1       Watcharin KO.         03-01-2023      IM244209 - Change condition column RCPT_VAT
#  2.0       Watcharin KO.         02-03-2023      modify temp VOL_MAPP_CO_POP supprot Eagle PJ
########################################################################
***********************************************************************/

 DELETE FROM ${DB_OPR}.SBSCRBR_OTHER_PMT_E_CHNL
 WHERE CAST(CREATE_DATE AS DATE) = DATE '${DATE_DATE}';


CREATE LOCAL TEMPORARY TABLE VOL_DWR_CBS_AR_CUST_EXT_PRINT_SRC ON COMMIT PRESERVE ROWS AS
(
         SELECT *,
            CASE WHEN TRANS_TYPE IN ('RCG','VPO','CPV','DRT','CPA') THEN 7 ELSE 0 END TAX_RATE,
            CASE WHEN TAX_AMT > 0 THEN 1 ELSE 0 END VAT_FLAG,
            CASE WHEN CAST(CREATE_DATE AS DATE) >= DATE '2019-06-01' AND SUBSTR(RECEIPT_NO,3,2) = '12'
                 THEN  '01' ELSE SUBSTR(RECEIPT_NO,3,2)
            END AS COMP_CODE,
            CASE  WHEN  TRANS_TYPE =  'CPV' THEN (TRX_AMT / 10000.0000) * -1
                  ELSE   (TRX_AMT / 10000.0000)
            END  RCPT_VLUE,
        CASE  WHEN EXT_ATTR IS NULL THEN '0'
                  WHEN  INSTR(EXT_ATTR, CHR(34) || 'WHT_AMT' || CHR(34),1, 1) > 0
                  THEN  SUBSTR(EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 'WHT_AMT' || CHR(34),1, 1) + 11,
                        (INSTR(EXT_ATTR, ',', INSTR(EXT_ATTR, CHR(34) || 'WHT_AMT' || CHR(34),
                        1, 1), 1)-1)  - (INSTR(EXT_ATTR,CHR(34) || 'WHT_AMT' || CHR(34),
                        1, 1) + 11))
                  ELSE '0'
        END WHT_AMT,
        CASE  WHEN  (INSTR(EXT_ATTR, CHR(34) || 'LOCATIONID' || CHR(34),1, 1)) > 0
              THEN  SUBSTR( EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 'LOCATIONID' || CHR(34),
                        1, 1) + 14, INSTR(EXT_ATTR,
                        '","', INSTR(EXT_ATTR, CHR(34) || 'LOCATIONID' || CHR(34),
                        1, 1), 1) - INSTR(EXT_ATTR, CHR(34) || 'LOCATIONID' || CHR(34),
                        1, 1) - 14)
            ELSE NULL
        END  LOCATIONID,
            CASE  WHEN (CASE  WHEN  (INSTR(EXT_ATTR, CHR(34) || 'LOCATION_CODE' || CHR(34),1, 1)) > 0
                              THEN  SUBSTR(EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 'LOCATION_CODE' || CHR(34),
                                    1, 1) + 17, INSTR(EXT_ATTR,
                                    '","', INSTR(EXT_ATTR, CHR(34) || 'LOCATION_CODE' || CHR(34),
                                    1, 1), 1) - INSTR(EXT_ATTR, CHR(34) || 'LOCATION_CODE' || CHR(34),
                                    1, 1) - 17)
                              ELSE NULL
                        END) LIKE '0%'
                  THEN SUBSTR((CASE WHEN  (INSTR(EXT_ATTR, CHR(34) || 'LOCATION_CODE' || CHR(34),1, 1)) > 0
                                    THEN  SUBSTR(EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 'LOCATION_CODE' || CHR(34),
                                          1, 1) + 17, INSTR(EXT_ATTR,
                                          '","', INSTR(EXT_ATTR, CHR(34) || 'LOCATION_CODE' || CHR(34),
                                          1, 1), 1) - INSTR(EXT_ATTR, CHR(34) || 'LOCATION_CODE' || CHR(34),
                                          1, 1) - 17)
                                    ELSE NULL
                                END  ) ,7,100)
                  ELSE (CASE  WHEN  (INSTR(EXT_ATTR, CHR(34) || 'LOCATION_CODE' || CHR(34),1, 1)) > 0
                              THEN  SUBSTR(EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 'LOCATION_CODE' || CHR(34),
                                    1, 1) + 17, INSTR(EXT_ATTR,
                                    '","', INSTR(EXT_ATTR, CHR(34) || 'LOCATION_CODE' || CHR(34),
                                    1, 1), 1) - INSTR(EXT_ATTR, CHR(34) || 'LOCATION_CODE' || CHR(34),
                                    1, 1) - 17)
                              ELSE NULL
                        END  )
            END   LOCATION_CODE,
        CASE WHEN (INSTR(EXT_ATTR, CHR(34) || 'BANK_CODE' || CHR(34),1, 1)) > 0
                 THEN SUBSTR( EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 'BANK_CODE' || CHR(34),1, 1) + 13,
                                  (INSTR(EXT_ATTR, ',', INSTR(EXT_ATTR, CHR(34) || 'BANK_CODE' || CHR(34),
                                  1, 1), 1)-1)  - (INSTR(EXT_ATTR,CHR(34) || 'BANK_CODE' || CHR(34),
                                  1, 1) + 13))
                 ELSE NULL
            END  BANK_CODE,
        CASE  WHEN  (INSTR(EXT_ATTR, CHR(34) || 'ACCT_CODE' || CHR(34),1, 1)) > 0
            THEN  SUBSTR( EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 'ACCT_CODE' || CHR(34),
                        1, 1) + 13, INSTR(EXT_ATTR,
                        '","', INSTR(EXT_ATTR, CHR(34) || 'ACCT_CODE' || CHR(34),
                        1, 1), 1) - INSTR(EXT_ATTR, CHR(34) || 'ACCT_CODE' || CHR(34),
                        1, 1) - 13)
            ELSE NULL
        END ACCT_CODE
         FROM ${DB_BASE}.DWR_CBS_AR_CUST_EXT_PRINT_SRC
       WHERE CHANNEL_ID  NOT IN ('4296', '4347')
         AND PAYMENT_METHOD NOT IN ( '1002', '7502', '7501', '6401' )
         AND TRANS_TYPE IN ('RCG','CPV', 'PRD')
         AND RECEIPT_NO LIKE 'PR%'
         AND CAST(CREATE_DATE AS DATE) = DATE '${DATE_DATE}'
) SEGMENTED BY HASH (RECEIPT_NO,SRC_TRANS_DEPT_ID) ALL NODES;



CREATE LOCAL TEMPORARY TABLE VOL_DWR_CBS_AR_LOG_REQUEST ON COMMIT PRESERVE ROWS AS
(
            SELECT DISTINCT
               CASE  WHEN  (INSTR(EXT_PROPERTY, CHR(34) || 'RECEIPT_NO' || CHR(34),1, 1)) > 0
                         THEN  SUBSTR(EXT_PROPERTY, INSTR(EXT_PROPERTY,CHR(34) || 'RECEIPT_NO' || CHR(34),1, 1) + 14,
                               INSTR(EXT_PROPERTY, ',', INSTR(EXT_PROPERTY, CHR(34) || 'RECEIPT_NO' || CHR(34),
                               1, 1), 1) - INSTR(EXT_PROPERTY, CHR(34) || 'RECEIPT_NO' || CHR(34),1, 1) - 15)
                         ELSE NULL
                   END RECEIPT_NO,
                   'Y' VOID_FLAG,
               COMP_CD
            FROM ${DB_BASE}.DWR_CBS_AR_LOG_REQUEST
            WHERE TRANS_TYPE = 'VPO' 
) SEGMENTED BY HASH (RECEIPT_NO) ALL NODES;



CREATE LOCAL TEMPORARY TABLE VOL_DWR_CBS_AR_DIC_BANK_INFO ON COMMIT PRESERVE ROWS AS
(
SELECT BANK_CODE,  MAX(BANK_NAME)  AS BANK_ENG_NM
    FROM ${DB_BASE}.DWR_CBS_AR_DIC_BANK_INFO  AR_DIC_BANK_INFO
    LEFT JOIN ${DB_BASE}.DWR_CBS_AR_TS_I18N_RESOURCE TS_I18N_RESOURCE
    ON AR_DIC_BANK_INFO.BANK_CODE = TS_I18N_RESOURCE.RESOURCEKEY
    AND TS_I18N_RESOURCE.TABLENAME = 'DIC_BANK_INFO'
    AND TS_I18N_RESOURCE.NAME_LANG = '4'
    WHERE PARENT_BANK_CODE  IS  NULL
    GROUP BY BANK_CODE
) SEGMENTED BY HASH (BANK_CODE) ALL NODES;

--CREATE LOCAL TEMPORARY TABLE VOL_MAPP_CO_POP ON COMMIT PRESERVE ROWS AS
--(
--      SELECT MAPP_CO_POP.CMNY_CODE, MAPP_CO_POP.COMP_NAME_THA
--      FROM (
--            SELECT
--                CMNY_CODE,
--                COMP_NAME_THA,
--                ROW_NUMBER() OVER (PARTITION BY CMNY_CODE ORDER BY CMNY_CODE ) RN
--            FROM ${DB_AGG}.MAPP_CO_POP
--            WHERE CMNY_CODE IN ('01','02','12')
--           ) MAPP_CO_POP
--      WHERE MAPP_CO_POP.RN = 1  -- 3
--) SEGMENTED BY HASH (CMNY_CODE) ALL NODES;

CREATE LOCAL TEMPORARY TABLE VOL_MAPP_CO_POP ON COMMIT PRESERVE ROWS AS
(
SELECT MAPP_CO_POP.CMNY_CODE, MAPP_CO_POP.COMP_NAME_THA
FROM (
SELECT CMNY_CODE,ADDR_1_THA AS COMP_NAME_THA,RCRD_STRT_DT,RCRD_END_DT
FROM ${DB_BASE}.DWR_AR_CFG_PARAM_COMP_CODE_HIST
WHERE CMNY_CODE IN ('01','02','12') 
AND DATE'${DATE_DATE}' BETWEEN CAST(RCRD_STRT_DT AS DATE) AND CAST(RCRD_END_DT AS DATE)
LIMIT 1 OVER (PARTITION BY CMNY_CODE ORDER BY RCRD_END_DT DESC , RCRD_STRT_DT DESC)
) AS MAPP_CO_POP
) SEGMENTED BY HASH (CMNY_CODE) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_DWR_CBS_BLL_T_BME_ORGANIZATION ON COMMIT PRESERVE ROWS AS
(
            SELECT DISTINCT
                  BME_ORG.COMP_CD
                 ,ORGID
                 ,FIELDVALUE AS BRNC_CD
                 ,CASE  WHEN FIELDVALUE = '000A' THEN 'Bangkok'
                          WHEN FIELDVALUE = '000B' THEN 'South'
                          WHEN FIELDVALUE = '000C' THEN 'North'
                        WHEN FIELDVALUE = '000D' THEN 'East'
                          WHEN FIELDVALUE = '000E' THEN 'North East'
                  END    BRNC_NM
                 ,orgName    LOCN_CD
                 ,orgDesc  LOCN_NM
                 ,CO_TYPE_SRC_CD
            FROM ${DB_BASE}.DWR_CBS_BLL_T_BME_ORGANIZATION BME_ORG
            LEFT JOIN  ${DB_BASE}.DWR_CBS_BLL_TS_AUTHFIELD  AUTHF
            ON AUTHF.TABLEKEY =   BME_ORG.ORGID
            AND AUTHF.COMP_CD = BME_ORG.COMP_CD
            AND FIELDNAME = 'GL_REGION_CODE'
            LEFT JOIN ${DB_AGG}.DIM_CO_TYPE CO_TYPE
            ON BME_ORG.COMP_CD = CO_TYPE.CO_TYPE_CD
) SEGMENTED BY HASH (LOCN_CD) ALL NODES;


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
      CREATE_DATE
    ,PAYMENT_DATE
    ,ACCT_ID
    ,RCPT_NUMB
    ,RCPT_STTS
    ,DCMNT_TYPE_CD
    ,DOCM_TYPE_DESC
    ,REFN_NUMB
    ,CHNL_SRC_KEY
    ,PMT_CHNL_NM
    ,TRNS_TYPE_CODE_HEADER
    ,TRNS_TYPE_DESC_HEADER
    ,TRNS_TYPE_CODE_DETL
    ,TRNS_TYPE_DESC_DETL
    ,LOCN_CODE_PARTY_ID
    ,RCPT_VLUE
    ,RCPT_VAT
    ,RCPT_WHTX
    ,TAX_RATE
    ,VAT_FLAG
    ,RCPT_QTY
    ,PRDT_CD
    ,PRDT_NAME
    ,BANK_CODE
    ,BANK_NAME
    ,COMP_CODE
    ,COMP_NAME_THA
    ,BRNC_NAME
    ,LOCN_CODE
    ,LOCN_NAME
    ,BRNC_CODE
    ,CRTD_BY
      ,BUSINESS_DATE
)
SELECT
  E.CREATE_DATE  AS CREATE_DATE,
  E.SRC_TRANS_DATE AS PAYMENT_DATE,
  E.ACCT_CODE AS ACCT_ID,
  E.RECEIPT_NO AS RCPT_NUMB,
  CASE WHEN V.VOID_FLAG = 'Y' THEN  7 ELSE CASE WHEN E.TRANS_TYPE = 'CPV' THEN 0 ELSE  8 END END  RCPT_STTS ,
  E.DOCUMENT_TYPE  AS DCMNT_TYPE_CD,
  M.DESCRIPTION  AS DOCM_TYPE_DESC,
  --${DB_BASE}.SECUREACCESS('AlphaNumeric', E.MSISDN)  AS REFN_NUMB,
  PUBLIC.VoltageSecureAccess(E.MSISDN USING PARAMETERS config_dfs_path='/voltagesecure/conf'::VARCHAR(1024),format='AlphaNumeric'::VARCHAR(1024)) AS REFN_NUMB,
  DC.CHANNEL_ID  AS CHNL_SRC_KEY,
  DC.CHANNEL_NAME  AS PMT_CHNL_NM,
  CAST(DIC_TRX.TRANS_TYPE AS VARCHAR(28)) AS TRNS_TYPE_CODE_HEADER,
  DIC_TRX.DESCRIPTION  AS TRNS_TYPE_DESC_HEADER,
  E.PAYMENT_METHOD  AS TRNS_TYPE_CODE_DETL,
  PAYMENT_METH.DESCRIPTION  AS TRNS_TYPE_DESC_DETL,
  E.SRC_TRANS_DEPT_ID  AS LOCN_CODE_PARTY_ID,
  E.RCPT_VLUE,
  CASE WHEN E.TRANS_TYPE =  'CPV' THEN (E.TAX_AMT / 10000.0000) * -1
       ELSE (E.TAX_AMT / 10000.0000)
  END AS RCPT_VAT,
--E.TAX_AMT / 10000.0000  AS RCPT_VAT,
  E.WHT_AMT / 10000.0000  AS RCPT_WHTX,
  E.TAX_RATE ,
  E.VAT_FLAG,
  1 RCPT_QTY,
  '29-PCN' PRDT_CD,
  '29-PCN' PRDT_NAME,
  E.BANK_CODE,
  BANK.BANK_ENG_NM  AS BANK_NAME,
  E.COMP_CODE,
  COMP_INFO.COMP_NAME_THA,
  LOCN.BRNC_NM AS BRNC_NAME,
  E.LOCATIONID  AS LOCN_CODE,
  E.LOCATION_CODE  AS LOCN_NAME,
  LOCN.BRNC_CD AS BRNC_CODE,
  E.SRC_TRANS_OPER_ID  AS CRTD_BY,
  '${DATE_DATE}'  AS BUSINESS_DATE
FROM  VOL_DWR_CBS_AR_CUST_EXT_PRINT_SRC  E  
INNER JOIN ${DB_BASE}.DEF_BMAP_STANDARD_MAP M
ON  CODE_SET_ID =  109
AND DOMAIN_ID = 1
AND M.SOURCE_CODE = E.DOCUMENT_TYPE  

INNER JOIN  ${DB_BASE}.DWR_CBS_AR_DIC_CHANNEL  DC
ON  DC.CHANNEL_ID = E.CHANNEL_ID
AND DC.COMP_CD  = E.COMP_CD 

LEFT JOIN  VOL_DWR_CBS_AR_LOG_REQUEST  V
ON  V.RECEIPT_NO = E.RECEIPT_NO
AND V.COMP_CD = E.COMP_CD  

LEFT JOIN ${DB_BASE}.DWR_CBS_AR_DIC_TRX_TYPE DIC_TRX
ON   DIC_TRX.TRANS_TYPE = E.TRANS_TYPE
AND  DIC_TRX.COMP_CD  = E.COMP_CD

LEFT JOIN ${DB_BASE}.DWR_CBS_AR_DIC_PAYMENT_METHOD PAYMENT_METH
ON    E.PAYMENT_METHOD = PAYMENT_METH.PAYMENT_METHOD_ID
AND  E.COMP_CD = PAYMENT_METH.COMP_CD 

LEFT JOIN  VOL_DWR_CBS_AR_DIC_BANK_INFO  BANK
ON  BANK.BANK_CODE = E.BANK_CODE

LEFT JOIN VOL_MAPP_CO_POP  COMP_INFO
ON COMP_CODE = COMP_INFO.CMNY_CODE

LEFT JOIN VOL_DWR_CBS_BLL_T_BME_ORGANIZATION  LOCN
 ON E.SRC_TRANS_DEPT_ID  = LOCN.LOCN_CD
 AND E.COMP_CD  = LOCN.COMP_CD
;
