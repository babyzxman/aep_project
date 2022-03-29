/***************************************************************************************
########################################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_OPR_HSCH_CARD_001.sql
#  Team            :  BI
#  -------------------------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table HSCH_CARD
#  -------------------------------------------------------------------------------------
#  VARIABLE     : ${BUSINESSDATE} Date Of Source Data
#  SOURCE TABLE : DTPVTO.DWO_CCB_RD_TELP          40,501,760   | DTPVTB.DWR_CCB_RD_TELP       0  
#               : DTPVTO.DIM_CCB_RD_IMSI_GRUP     9,213      
#               : DTPVTO.DWO_CCB_RD_CARD          19,739,185   | DTPVTB.DWR_CCB_RD_CARD       351602930
#               : DTPVTO.DIM_CCB_RD_TAC_BRNC      504          | DTPVTB.DWR_CCB_RD_TAC_BRNC   1560
#               : DTPVTO.DIM_CCB_PY_LOCN_TYPE     1560         | DTPVTB.DWR_CCB_PY_LOCN_TYPE  15
#               : DTPVTO.DIM_CCB_SC_USER          5843219      | DTPVTB.DWR_CCB_SC_USER       0 
#               : DTPVTA.ODS_CCB_CS_CUST          306767817
#               : DTPVTA.SNP_SBSCRPN_POP          92344003
#               : DTPVTA.SNP_SBSCRPN_PRP          508533472
#               : DTPVTA.SBSCRPN_LOGIC            308972845
#               : DTPVTA_OPR.AH_HIST              123195
#               : DTPVTA_OPR.HSCH_CARD            23060821
#               : DTPVTA.ODS_CCB_PY_LOCN          1886
#  -------------------------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.HSCH_CARD
#  -------------------------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	  ** TO READ FROM T2 TABLE           **
#      ${DB_BASE}  =  DTPVTB        ** TO READ FROM T2 TABLE           **
#      ${DB_ODS}   =  DTPVTO    	  ** FROM ODS WORK DB                **
#      ${DB_STAGE}   =  DTPVTT    	  ** TO CREATE TEMP TABLE            **
#      ${DB_OPR}   =  DTPVTA_OPR    ** TO INSERT LOG TABLE T3          **
#      ${DB_AGG}   =  DTPVTA    	  **                                 **
#  -------------------------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  -------------------------------------------------------------------------------------
#  1.0       Ploykwan N.          29-09-2020       Initial Version
#  1.1       Suebsakul A.         02-10-2020       Review & Revise
# 
########################################################################################
****************************************************************************************/

CREATE LOCAL TEMPORARY TABLE VOL_AH_HIST ON COMMIT PRESERVE ROWS AS
  SELECT
      HIST.CUST_NUMB  ,
      HIST.SUBR_NUMB  ,
      HIST.ACTY_CODE  ,
      HIST.CRTD_DTTM  ,
      HIST.CRTD_BY    ,
      HIST.HIST_DESC1 ,
      HIST.HIST_DESC2 ,
      HIST.ANLS_CODE1 ,
      HIST.ANLS_CODE2 ,
      HIST.ANLS_CODE3 ,
      CASE
          WHEN SL.SUBR_TYPE_NM = 'PREPAID'
              THEN 'P'
          WHEN SL.SUBR_TYPE_NM = 'POSTPAID'
              THEN 'T'
              ELSE NULL
      END                    TELP_TYPE,
      UPPER(HIST.CRTD_BY) AS USER_CODE,
      SL.CURR_SBSCRPN_ID  AS SBSCRPN_ID
  FROM
      ${DB_OPR}.AH_HIST AS HIST
      JOIN
          ${DB_AGG}.SBSCRPN_LOGIC AS SL
          ON
              SL.ACCT_ID    = HIST.CUST_NUMB
              AND SL.MSISDN = HIST.SUBR_NUMB
  WHERE
      CRTD_DTTM                    = '${DATE_DATE}'
      AND ACTY_CODE                = 'SBSIM'
      AND HIST.SUBR_NUMB IS NOT NULL;


-- CREATE LOCAL TEMPORARY TABLE VOL_RD_TELP ON COMMIT PRESERVE ROWS AS 
DROP TABLE IF EXISTS ${DB_STAGE}.VOL_RD_TELP CASCADE;
CREATE TABLE ${DB_STAGE}.VOL_RD_TELP AS
  SELECT   *
  FROM
      (
        SELECT
            A.TELP_NUMB,
            A.IMSI_GRUP,
            B.HLR ,
            ROW_NUMBER() OVER(PARTITION BY A.TELP_NUMB
        ORDER BY
            A.LAST_CHNG_DTTM DESC) AS ROW_NUMB
        FROM
            ${DB_BASE}.DWR_CCB_RD_TELP AS A
        INNER JOIN ${DB_ODS}.DIM_CCB_RD_IMSI_GRUP AS B ON
            A.IMSI_GRUP = B.IMSI_GROUP
            AND A.FILE_DATE = B.FILE_DATE
            AND A.LIVE_FLAG <> 'X'
        WHERE
            A.FILE_DATE = '${DATE_DATE}'
      )
      T
  WHERE
      T.ROW_NUMB = 1;

CREATE LOCAL TEMPORARY TABLE VOL_SNP_SBSCRPN ON COMMIT PRESERVE ROWS AS
  SELECT
      HIST.CUST_NUMB      ,
      HIST.SUBR_NUMB      ,
      PRP.IMEI  AS IMEI_NUM,
      PRP.BRAND AS DVC_BRND,
      PRP.MODEL AS DVC_MODL
  FROM
      VOL_AH_HIST HIST
      INNER JOIN
          ${DB_AGG}.SNP_SBSCRPN_PRP PRP
          ON
              HIST.SBSCRPN_ID = PRP.SBSCRPN_ID
              AND PRP.DAY_ID  = '${DATE_DATE}'
  UNION ALL
  SELECT
      HIST.CUST_NUMB      ,
      HIST.SUBR_NUMB      ,
      POP.IMEI  AS IMEI_NUM,
      POP.BRAND AS DVC_BRND,
      POP.MODEL AS DVC_MODL
  FROM
      VOL_AH_HIST HIST
      INNER JOIN
          ${DB_AGG}.SNP_SBSCRPN_POP POP
          ON
              HIST.SBSCRPN_ID = POP.SBSCRPN_ID
              AND POP.DAY_ID  = '${DATE_DATE}';


CREATE LOCAL TEMPORARY TABLE VOL_HSCH_CARD ON COMMIT PRESERVE ROWS AS
  SELECT 
      DISTINCT
        HIST.CUST_NUMB ,
        HIST.SUBR_NUMB ,
        CASE
            WHEN CUST.CUST_NUMB IS NULL
                THEN '99'
                ELSE CUST.BLPD_CODE
        END                           AS BLPD_CODE     ,
        CAST(HIST.CRTD_DTTM AS DATE)  AS CHNG_DATE     ,
        TRIM(HIST.CRTD_BY)            AS CHNG_BY       ,
        SUBSTR(HIST.HIST_DESC1,18,19)    OLD_CARD_NUMB ,
        OLD_CARD.CARD_STYL            AS OLD_CARD_STYL ,
        SUBSTR(HIST.HIST_DESC1,41,19)    NEW_CARD_NUMB ,
        NEW_CARD.CARD_STYL            AS NEW_CARD_STYL ,
        CASE
            WHEN CUST.CUST_NUMB IS NULL
                THEN '99'
                ELSE CUST.BLPD_CODE
        END                  AS SECR_BLPD_CODE      ,
        xUSER.BRNC_CODE      AS SECR_BRNC_CODE      ,
        xUSER.LOCN_CODE      AS SECR_LOCN_CODE      ,
        xUSER.LOCN_TYPE_CODE AS SECR_LOCN_TYPE_CODE ,
        xUSER.USER_CHNL      AS USER_CHNL           ,
        TELP.IMSI_GRUP                              ,
        HIST.TELP_TYPE                              ,
        TELP.HLR                                    ,
        HIST.ANLS_CODE1 AS CHNG_RESN_CODE           ,
        SNPS.IMEI_NUM                               ,
        SNPS.DVC_BRND                               ,
        SNPS.DVC_MODL
  FROM
      VOL_AH_HIST AS HIST
      LEFT JOIN
          ${DB_AGG}.ODS_CCB_CS_CUST AS CUST
          ON
              HIST.CUST_NUMB = CUST.CUST_NUMB
      LEFT JOIN
          ${DB_STAGE}.VOL_RD_TELP AS TELP
          ON
              HIST.SUBR_NUMB = TELP.TELP_NUMB
      LEFT JOIN
          (
              SELECT
                  A.USER_CODE     ,
                  A.USER_CHNL     ,
                  A.LOCN_CODE     ,
                  B.LOCN_NAME     ,
                  B.LOCN_TYPE_CODE,
                  B.BRNC_CODE
              FROM
                  ${DB_BASE}.DWR_CCB_SC_USER A
                  INNER JOIN
                      ${DB_AGG}.ODS_CCB_PY_LOCN B
                      ON
                          A.LOCN_CODE = B.LOCN_CODE
                  INNER JOIN
                      ${DB_BASE}.DWR_CCB_RD_TAC_BRNC C
                      ON
                          B.BRNC_CODE = C.BRNC_CODE
                  INNER JOIN
                      ${DB_BASE}.DWR_CCB_PY_LOCN_TYPE D
                      ON
                          B.LOCN_TYPE_CODE = D.LOCN_TYPE_CODE
          )
          AS xUSER
          ON
              HIST.USER_CODE = xUSER.USER_CODE
      LEFT JOIN
          ${DB_BASE}.DWR_CCB_RD_CARD OLD_CARD
          ON
              SUBSTR(HIST.HIST_DESC1,18,19) = OLD_CARD.CARD_NUMB
      LEFT JOIN
          ${DB_BASE}.DWR_CCB_RD_CARD NEW_CARD
          ON
              SUBSTR(HIST.HIST_DESC1,41,19) = NEW_CARD.CARD_NUMB
      LEFT JOIN
          VOL_SNP_SBSCRPN SNPS
          ON
              HIST.CUST_NUMB     = SNPS.CUST_NUMB
              AND HIST.SUBR_NUMB = SNPS.SUBR_NUMB;
   
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
    ( CUST_NUMB             ,
        SUBR_NUMB           ,
        BLPD_CODE           ,
        CHNG_DATE           ,
        CHNG_BY             ,
        OLD_CARD_NUMB       ,
        OLD_CARD_STYL       ,
        NEW_CARD_NUMB       ,
        NEW_CARD_STYL       ,
        SECR_BLPD_CODE      ,
        SECR_BRNC_CODE      ,
        SECR_LOCN_CODE      ,
        SECR_LOCN_TYPE_CODE ,
        USER_CHNL           ,
        IMSI_GRUP           ,
        TELP_TYPE           ,
        HLR                 ,
        CHNG_RESN_CODE      ,
        IMEI_NUM            ,
        DVC_BRND            ,
        DVC_MODL            ,
        REC_START_DT        ,
        REC_END_DT          ,
        REC_DELETED_FLAG    ,
        BUSINESS_DATE
    )
SELECT
    CUST_NUMB                                   ,
    SUBR_NUMB                                   ,
    BLPD_CODE                                   ,
    CHNG_DATE                                   ,
    CHNG_BY                                     ,
    OLD_CARD_NUMB                               ,
    OLD_CARD_STYL                               ,
    NEW_CARD_NUMB                               ,
    NEW_CARD_STYL                               ,
    SECR_BLPD_CODE                              ,
    SECR_BRNC_CODE                              ,
    SECR_LOCN_CODE                              ,
    SECR_LOCN_TYPE_CODE                         ,
    USER_CHNL                                   ,
    IMSI_GRUP                                   ,
    TELP_TYPE                                   ,
    HLR                                         ,
    CHNG_RESN_CODE                              ,
    IMEI_NUM                                    ,
    DVC_BRND                                    ,
    DVC_MODL                                    ,
    '${DATE_DATE} 00:00:00' AS REC_START_DT     ,
    '9999-12-31 23:59:59'   AS REC_END_DT       ,
    '0'                     AS REC_DELETED_FLAG ,
    '${DATE_DATE}'             BUSINESS_DATE
FROM
    VOL_HSCH_CARD;
