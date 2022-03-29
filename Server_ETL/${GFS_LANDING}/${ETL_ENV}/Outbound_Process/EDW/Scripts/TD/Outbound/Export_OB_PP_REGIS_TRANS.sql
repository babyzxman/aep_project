/*------------------------------------------------------------------------------
-- Script Name    : Export_OB_PP_REGIS_TRANS.sql
-- Description    : export file to landing zone for commission
-- Script Author  : Phornlaphatsiri Viriyakaowna
-- Created Date   : 2016-05-25
-- Change Log :
-- 2020-09-08 : Nattapon B. On Header remove system table migration to Vertica
------------------------------------------------------------------------------*/

--Header
SELECT
    'MSISDN'  ,
    'ID_NUM'  ,
    'LOCATION',
    'REGISTER_DATE'
;

--Data
SELECT
    COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SUB.MSISDN) AS                                                                        VARCHAR(20)),''),
    COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',CUST.CUST_IDFCN_NUM) AS                                                               VARCHAR(20)),''),
--     COALESCE(CAST(TRIM(COALESCE(RI.RTR_PROVNC_NM,SWON_LOCN.PROVINCE_TH,MOST_USG.PROVINCE_TH,'��ا෾��ҹ��')) AS VARCHAR(50)),''),
    COALESCE(CAST(TRIM(COALESCE(RI.RTR_PROVNC_NM,SWON_LOCN.PROVINCE_TH,MOST_USG.PROVINCE_TH,'กรุงเทพมหานคร')) AS VARCHAR(50)),''),
    -- COALESCE(CAST(TO_CHAR(CAST( COALESCE(NBTC.NBTC_REG_DT,CHNL1.REC_START_DT,CHNL2.REC_START_DT) AS DATE ),'YYYY-MM-DD')AS VARCHAR(10)),'')
    COALESCE(CAST(TO_CHAR(CAST( COALESCE(NBTC.NBTC_REG_DT,CHNL2.REC_START_DT) AS DATE ),'YYYY-MM-DD')AS VARCHAR(10)),'')
FROM
    ${TODSDB}.SNP_CUSTOMER AS CUST
    INNER JOIN
        ${TODSDB}.SNP_SBSCRPN_PRP AS SUB
        ON
            CUST.PARTY_ID = SUB.PARTY_ID

    --G-Able migration to Vertica
    --2021-01-22
    --LEFT JOIN ${TXVDB}.INDIV_NM_HIST AS CHNL1
    --ON CUST.PARTY_ID = CHNL1.INDIV_PARTY_ID
    --AND ( CHNL1.FMLY_NM = 'NBTC' OR CHNL1.GIVEN_NM LIKE '%Prepaid SIM%')
    --AND CAST ( CHNL1.REC_START_DT AS DATE)  =DATE'${BUSINESSDATE}'

    LEFT JOIN
        ${TXVDB}.PARTY_IDFCN_TYPE AS CHNL2
        -- ON CUST.PARTY_ID=CHNL2.PARTY_ID
        ON
            CUST.CUST_IDFCN_SRC_TYPE_CD               =CHNL2.PARTY_IDFCN_TYPE_CD
            AND CAST ( CHNL2.REC_START_DT AS DATE)    =DATE'${BUSINESSDATE}'
            AND CUST.CUST_IDFCN_SRC_TYPE_CD IS NOT NULL
            AND CUST.CUST_FIRST_NM          IS NOT NULL
            AND CUST.CUST_LAST_NM           IS NOT NULL
            AND COALESCE(CUST.CUST_IDFCN_NUM,'-')    <>'-'
    LEFT JOIN
        (
            SELECT
                REG.CUST_NUMB               ,
                REG.SUBR_NUMB               ,
                REG.STRT_DTTM AS NBTC_REG_DT,
                F.RETL_CODE                 ,
                REGS_FLAG
            FROM
                (
                    SELECT *
                    FROM
                        (
                            SELECT
                                SEQN      ,
                                CUST_NUMB ,
                                SUBR_NUMB ,
                                STRT_DTTM ,
                                REGS_FLAG ,
                                ROW_NUMBER() OVER (PARTITION BY CUST_NUMB, SUBR_NUMB ORDER BY
                                                   LAST_CHNG_DTTM DESC, COALESCE(END_DTTM,TIMESTAMP'9999-12-31 23:59:59') DESC) As ROW_NUMB
                            FROM
                                ${TGTVDB}.ODS_CCB_CS_PMPT_REGN
                                -- QUALIFY ROW_NUMBER() OVER (PARTITION BY CUST_NUMB, SUBR_NUMB ORDER BY LAST_CHNG_DTTM DESC, COALESCE(END_DTTM,TIMESTAMP'9999-12-31 23:59:59') DESC) = 1
                            WHERE
                                CAST(STRT_DTTM AS DATE)<='${BUSINESSDATE}'
                        )
                        T
                    WHERE
                        T.ROW_NUMB =1
                )
                AS REG
                JOIN
                    (
                        SELECT
                            REFN_SEQN,
                            RETL_CODE
                        FROM
                            -- ${TGTVDB}.ODS_CCB_CS_PTRG_TRNS
                            ${DB_ODS}.DWO_CCB_CS_PTRG_TRNS
                        WHERE
                            TRNS_TYPE = 'R'
                            AND FILE_DATE = (SELECT MAX(FILE_DATE) FROM DTPVTO.DWO_CCB_CS_PTRG_TRNS)
                    )
                    AS F
                    ON
                        REG.SEQN = F.REFN_SEQN
        )
        AS NBTC
        ON
            SUB.ACCT_ID    = NBTC.CUST_NUMB
            AND SUB.MSISDN = NBTC.SUBR_NUMB
    LEFT JOIN
        ${TGTVDB}.RTR_INFO AS RI
        ON
            TRIM(NBTC.RETL_CODE) = RI.RTR_CD
    LEFT JOIN
        ${OLPDB}.SBSCRPN_LOGIC AS SL
        ON
            SUB.SBSCRPN_Id      =SL.CURR_SBSCRPN_ID
            AND RI.RTR_CD IS NULL
    LEFT JOIN
        ${OLPDB}.SNP_DAIL_SUBR_LOCN AS SUB_LOCN
        ON
            SL.SUBR_ID     =SUB_LOCN.SUBR_ID
            AND SUB_LOCN.DT=DATE'${BUSINESSDATE}'
    LEFT JOIN
        ${TGTVDB}.ODS_DEF_CLSTR_MAST_POPP AS SWON_LOCN
        ON
            SWON_LOCN.PROVINCE_CD     =SUB_LOCN.SWON_PROVNC_CD
            AND SWON_LOCN.AMPHUR_CD   =SUB_LOCN.SWON_AMPHUR_CD
            AND SWON_LOCN.TUMBON_CD   =SUB_LOCN.SWON_TMBN_CD
            AND SWON_LOCN.ACCT_TYPE_CD=SUB_LOCN.ACCT_TYPE_CD
            AND SWON_LOCN.CLSTR_NM   <>'unknown'
            AND TIMESTAMP'${BUSINESSDATE} 00:00:00.000000' BETWEEN SWON_LOCN.REC_START_DT AND SWON_LOCN.REC_END_DT
    LEFT JOIN
        ${TGTVDB}.ODS_DEF_CLSTR_MAST_POPP AS MOST_USG
        ON
            MOST_USG.PROVINCE_CD     =SUB_LOCN.L4W_PROVNC_CD
            AND MOST_USG.AMPHUR_CD   =SUB_LOCN.L4W_AMPHUR_CD
            AND MOST_USG.TUMBON_CD   =SUB_LOCN.L4W_TMBN_CD
            AND MOST_USG.ACCT_TYPE_CD=SUB_LOCN.ACCT_TYPE_CD
            AND MOST_USG.CLSTR_NM   <>'unknown'
            AND TIMESTAMP'${BUSINESSDATE} 00:00:00.000000' BETWEEN MOST_USG.REC_START_DT AND MOST_USG.REC_END_DT
WHERE
    SUB.SBSCRPN_STAT_CD IN ('A','S')
    AND SUB.DAY_ID=DATE'${BUSINESSDATE}'
    --G-Able migration to Vertica
    --2021-01-22
    --AND CAST( COALESCE( NBTC.NBTC_REG_DT,CHNL1.REC_START_DT,CHNL2.REC_START_DT) AS DATE)=DATE'${BUSINESSDATE}'
    AND CAST( COALESCE( NBTC.NBTC_REG_DT,CHNL2.REC_START_DT) AS DATE) = DATE'${BUSINESSDATE}'

    --G-Able migration to Vertica
    --2021-01-22
    --AND (  NBTC.CUST_NUMB IS NOT NULL
    --         OR (            CUST.CUST_IDFCN_SRC_TYPE_CD IS NOT NULL
    --                 AND  CUST.CUST_FIRST_NM IS NOT NULL
    --                 AND  CUST.CUST_LAST_NM IS NOT NULL
    --                 AND CUST.CUST_IDFCN_NUM <>'-'
    --               )
    --         OR ( CHNL1.FMLY_NM = 'NBTC' OR CHNL1.GIVEN_NM LIKE '%Prepaid SIM%')
    --         )
    AND CUST.DAY_ID    = DATE'${BUSINESSDATE}'
    AND NBTC.REGS_FLAG ='Y'
;
