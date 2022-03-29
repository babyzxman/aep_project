/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_CARD_ALTX
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table CARD_ALTX
#  --------------------------------------------------------------------
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_CARD_ALTX   5614417913
#  SOURCE TABLE : DTPVTB.DWR_CCB_SC_USER        62299
#  SOURCE TABLE : DTPVTA.ODS_CCB_PY_LOCN        1886
#  SOURCE TABLE : DTPVTA_OPR.CARD               347092812
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DEAL_DETL   1419374
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DEAL        590752
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DEAL_TYPE   850
#  SOURCE TABLE : DTPVTB.DEF_MAST_DATE          13149
#  SOURCE TABLE : DTPVTB.DWR_CCB_RD_TAC_BRNC    6
#  SOURCE TABLE : DTPVTB.DWR_CCB_PY_LOCN_TYPE   15
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.CARD_ALTX
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT            ** TO READ FROM T2 TABLE         **
#      ${DB_ODS}   =  DTPVTO            ** FROM ODS WORK DB              **
#      ${DB_TMP}   =  DTPVTT            ** TO CREATE TEMP TABLE          **
#      ${DB_BASE}  =  DTPVTB        ** BAST TABLE                    **
#      ${DB_OPR}   =  DTPVTA_OPR    ** TO INSERT LOG TABLE T3        **
#      ${DB_TRG}   =  DTPVTC            ** TO DEV T3                     **
#      ${DB_AGG}   =  DTPVTA
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Suebsakul.A         25-09-2020      Initial Version
#
########################################################################
***********************************************************************/

CREATE LOCAL TEMPORARY TABLE V_RD_CARD_ALTX ON COMMIT PRESERVE ROWS AS
    SELECT        *
    FROM
        ${DB_ODS}.DIM_CCB_RD_CARD_ALTX A
    WHERE
        CAST(CRTD_DTTM AS DATE) = '${DATE_DATE}'
        AND
            A.FILE_DATE = '${DATE_DATE}'
    ;

CREATE LOCAL TEMPORARY TABLE V_CARD_ALTX ON COMMIT PRESERVE ROWS AS
    WITH WITH_USER_LOCN AS
        (
            SELECT
                A.USER_CODE     ,
                A.LOCN_CODE,
                B.LOCN_NAME     ,
                B.LOCN_TYPE_CODE,
                B.BRNC_CODE
            FROM
                ${DB_BASE}.DWR_CCB_SC_USER A
                JOIN
                    ${DB_AGG}.ODS_CCB_PY_LOCN B
                    ON
                        A.LOCN_CODE = B.LOCN_CODE
                JOIN
                    ${DB_BASE}.DWR_CCB_RD_TAC_BRNC C
                    ON
                        B.BRNC_CODE = C.BRNC_CODE
                JOIN
                    ${DB_BASE}.DWR_CCB_PY_LOCN_TYPE D
                    ON
                        B.LOCN_TYPE_CODE = D.LOCN_TYPE_CODE
        ),
        WITH_D_TYPE AS (
                        SELECT
                                DEAL_TYPE, LONG_DESC
                        FROM
                                (
                                SELECT
                                        DEAL_TYPE, LONG_DESC, ROW_NUMBER () OVER (PARTITION BY DEAL_TYPE
                                ORDER BY
                                        FILE_ID DESC) AS RN
                                FROM
                                        ${DB_ODS}.DIM_CCB_RD_DEAL_TYPE
                                WHERE
                                        FILE_DATE = '${DATE_DATE}'
                                ) T
                        WHERE
                                T.RN = 1
        ),
        WITH_DEAL_NUMB AS (
                        SELECT
                                DISTINCT
                                                DEAL_NUMB,
                                                DEAL_MAST,
                                                DEAL_TYPE
                        FROM
                                ${DB_ODS}.DIM_CCB_RD_DEAL_DETL
                        WHERE
                                FILE_DATE = '${DATE_DATE}'
        ),
        WITH_FROM_DEAL AS (
                        SELECT
                                DEAL_MAST,
                                DEAL_NAME
                        FROM
                                (
                                SELECT
                                        DEAL_MAST,
                                        DEAL_NAME,
                                        ROW_NUMBER () OVER (PARTITION BY DEAL_MAST
                                                                                ORDER BY
                                                                                        FILE_ID DESC) AS RN
                                FROM
                                        ${DB_ODS}.DIM_CCB_RD_DEAL
                                WHERE
                                        FILE_DATE = '${DATE_DATE}'
                                ) T
                        WHERE
                                RN = 1
        )
    SELECT
        RD_CARD_ALTX.CARD_NUMB               AS CARD_NUMB           ,
        RD_CARD_ALTX.ACTN_TYPE               AS ACTN_TYPE           ,
        RD_CARD_ALTX.FROM_DEAL               AS FROM_DEAL           ,
        FROM_DEAL.DEAL_MAST                  AS FROM_DEAL_MAST      ,
        FROM_DEAL.DEAL_NAME                  AS FROM_DEAL_NAME      ,
        FROM_DEAL_DETL.DEAL_TYPE             AS FROM_DEAL_TYPE      ,
        F_D_TYPE.LONG_DESC                   AS FROM_DEAL_TYPE_DESC ,
        RD_CARD_ALTX.TO_DEAL                 AS TO_DEAL             ,
        TO_DEAL_DETL.DEAL_MAST               AS TO_DEAL_MAST        ,
        TO_DEAL.DEAL_NAME                    AS TO_DEAL_NAME        ,
        TO_DEAL_DETL.DEAL_TYPE               AS TO_DEAL_TYPE        ,
        T_D_TYPE.LONG_DESC                   AS TO_DEAL_TYPE_DESC   ,
        RD_CARD_ALTX.CRTD_DTTM               AS CRTD_DTTM           ,
        cast(RD_CARD_ALTX.CRTD_DTTM as date) AS TRNS_DATE           ,
        M_DT.KEY_DATE                        AS DATE_KEY            ,
        case
            when RD_CARD_ALTX.ACTN_TYPE= 'A'
                THEN RD_CARD_ALTX.TO_DEAL
                ELSE
                case
                    when RD_CARD_ALTX.ACTN_TYPE= 'D'
                        THEN RD_CARD_ALTX.FROM_DEAL
                        ELSE ''
                end
        end                  AS DEAL_NUMB      ,
        CARD.IMSI_NUMB       AS IMSI_NUMB      ,
        CARD.IMSI_PRFX       AS IMSI_PRFX      ,
        CARD.LIVE_FLAG       AS LIVE_FLAG      ,
        CARD.ALLC_TYPE       AS ALLC_TYPE      ,
        CARD.CARD_TYPE       AS CARD_TYPE      ,
        CARD.CARD_TYPE_DESC  AS CARD_TYPE_DESC ,
        CARD.CARD_DEMG_KEY   AS CARD_DEMG_KEY  ,
        RD_CARD_ALTX.CRTD_BY AS CRTD_BY        ,
        case
            when RD_CARD_ALTX.ACTN_TYPE = 'A'
                THEN RD_CARD_ALTX.TO_DEAL
                ELSE
                case
                    when RD_CARD_ALTX.ACTN_TYPE = 'D'
                        THEN RD_CARD_ALTX.FROM_DEAL
                        ELSE '99999999'
                END
        END                      AS SECR_DEAL_NUMB      ,
        USER_LOCN.BRNC_CODE      AS SECR_BRNC_CRTD      ,
        USER_LOCN.LOCN_CODE      AS SECR_LOCN_CRTD      ,
        USER_LOCN.LOCN_TYPE_CODE AS SECR_LOCN_TYPE_CRTD ,
        CARD.DMMY_FLAG           AS DMMY_FLAG
    FROM
        V_RD_CARD_ALTX AS RD_CARD_ALTX
        LEFT JOIN
            ${DB_OPR}.CARD AS CARD
            ON
                RD_CARD_ALTX.CARD_NUMB = CARD.CARD_NUMB
        LEFT JOIN
            WITH_DEAL_NUMB AS FROM_DEAL_DETL
            ON
                RD_CARD_ALTX.FROM_DEAL = FROM_DEAL_DETL.DEAL_NUMB
        LEFT JOIN
            WITH_FROM_DEAL AS FROM_DEAL
            ON
                FROM_DEAL_DETL.DEAL_MAST = FROM_DEAL.DEAL_MAST
        LEFT JOIN
            WITH_D_TYPE AS F_D_TYPE
            ON
                FROM_DEAL_DETL.DEAL_TYPE = F_D_TYPE.DEAL_TYPE
        LEFT JOIN
                WITH_DEAL_NUMB AS TO_DEAL_DETL
            ON
                RD_CARD_ALTX.TO_DEAL = TO_DEAL_DETL.DEAL_NUMB
        LEFT JOIN
                WITH_FROM_DEAL AS TO_DEAL
            ON
                TO_DEAL_DETL.DEAL_MAST = TO_DEAL.DEAL_MAST
        LEFT JOIN
            WITH_D_TYPE AS T_D_TYPE
            ON
                TO_DEAL_DETL.DEAL_TYPE = T_D_TYPE.DEAL_TYPE
        LEFT JOIN
            ${DB_BASE}.DEF_MAST_DATE AS M_DT
            ON
                CAST(RD_CARD_ALTX.CRTD_DTTM AS DATE) = M_DT.CAL_DATE
        LEFT JOIN
            WITH_USER_LOCN AS USER_LOCN
            ON
                TRIM(UPPER(RD_CARD_ALTX.CRTD_BY)) = USER_LOCN.USER_CODE
    WHERE
        TRUNC(CARD.REC_START_DT) = '${DATE_DATE}';




CREATE LOCAL TEMPORARY TABLE V_CARD_ALTX_RTG ON COMMIT PRESERVE ROWS AS
(
SELECT DISTINCT
    CARD_NUMB                                 ,
    ACTN_TYPE                                 ,
    FROM_DEAL                                 ,
    FROM_DEAL_MAST                            ,
    FROM_DEAL_NAME			      ,
    FROM_DEAL_TYPE                            ,
    FROM_DEAL_TYPE_DESC                       ,
    TO_DEAL                                   ,
    TO_DEAL_MAST                              ,
    TO_DEAL_NAME			      ,
    TO_DEAL_TYPE                              ,
    TO_DEAL_TYPE_DESC                         ,
    CRTD_DTTM                                 ,
    TRNS_DATE                                 ,
    DATE_KEY                                  ,
    DEAL_NUMB                                 ,
    IMSI_NUMB                                 ,
    IMSI_PRFX                                 ,
    LIVE_FLAG                                 ,
    ALLC_TYPE                                 ,
    CARD_TYPE                                 ,
    CARD_TYPE_DESC                            ,
    CARD_DEMG_KEY                             ,
    CRTD_BY                                   ,
    SECR_DEAL_NUMB                            ,
    SECR_BRNC_CRTD                            ,
    SECR_LOCN_CRTD                            ,
    SECR_LOCN_TYPE_CRTD                       ,
    DMMY_FLAG                                 
FROM
    V_CARD_ALTX
);



INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
    ( CARD_NUMB             ,
        ACTN_TYPE           ,
        FROM_DEAL           ,
        FROM_DEAL_MAST      ,
        FROM_DEAL_NAME      ,
        FROM_DEAL_TYPE      ,
        FROM_DEAL_TYPE_DESC ,
        TO_DEAL             ,
        TO_DEAL_MAST        ,
        TO_DEAL_NAME        ,
        TO_DEAL_TYPE        ,
        TO_DEAL_TYPE_DESC   ,
        CRTD_DTTM           ,
        TRNS_DATE           ,
        DATE_KEY            ,
        DEAL_NUMB           ,
        IMSI_NUMB           ,
        IMSI_PRFX           ,
        LIVE_FLAG           ,
        ALLC_TYPE           ,
        CARD_TYPE           ,
        CARD_TYPE_DESC      ,
        CARD_DEMG_KEY       ,
        CRTD_BY             ,
        SECR_DEAL_NUMB      ,
        SECR_BRNC_CRTD      ,
        SECR_LOCN_CRTD      ,
        SECR_LOCN_TYPE_CRTD ,
        DMMY_FLAG           ,
        REC_START_DT        ,
        REC_END_DT          ,
        BUSINESS_DATE
    )
SELECT
    CARD_NUMB                                 ,
    ACTN_TYPE                                 ,
    FROM_DEAL                                 ,
    FROM_DEAL_MAST                            ,
    FROM_DEAL_NAME                            ,
    FROM_DEAL_TYPE                            ,
    FROM_DEAL_TYPE_DESC                       ,
    TO_DEAL                                   ,
    TO_DEAL_MAST                              ,
    TO_DEAL_NAME                              ,
    TO_DEAL_TYPE                              ,
    TO_DEAL_TYPE_DESC                         ,
    CRTD_DTTM                                 ,
    TRNS_DATE                                 ,
    DATE_KEY                                  ,
    DEAL_NUMB                                 ,
    IMSI_NUMB                                 ,
    IMSI_PRFX                                 ,
    LIVE_FLAG                                 ,
    ALLC_TYPE                                 ,
    CARD_TYPE                                 ,
    CARD_TYPE_DESC                            ,
    CARD_DEMG_KEY                             ,
    CRTD_BY                                   ,
    SECR_DEAL_NUMB                            ,
    SECR_BRNC_CRTD                            ,
    SECR_LOCN_CRTD                            ,
    SECR_LOCN_TYPE_CRTD                       ,
    DMMY_FLAG                                 ,
    '${DATE_DATE} 00:00:00' AS REC_START_DT   ,
    '9999-12-31 23:59:59'   AS REC_END_DT     ,
    '${DATE_DATE}'          AS BUSINESS_DATE
FROM
    V_CARD_ALTX_RTG;

