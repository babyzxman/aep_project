/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_DEAL_DETL
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table DEAL_DETL
#
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_BILL_PRDT    364    => 204
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DEAL         569,393  => 364,844
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DEAL_DETL    13,48,390  => 908,545
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DEAL_TYPE    810  => 510
#  SOURCE TABLE : DTPVTฺB.DWR_CCB_RD_TAC_BRNC     6
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.DEAL_DETL
#  --------------------------------------------------------------------
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT     ** TO READ FROM T2 TABLE              **
#      ${DB_ODS}   =  DTPVTO     ** FROM ODS WORK DB                   **
#      ${DB_TMP}   =  DTPVTT     ** TO CREATE TEMP TABLE               **
#      ${DB_OPR}   =  DTPVTA_OPR ** TO INSERT LOG TABLE                **
#      ${DB_TRG}   =  DTPVTC    	** TO DEV T3                     **
#      ${DB_AGG}   =  DTPVTA
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Chusakulchat R.       18-09-2020      Initial Version
#  1.1       Suebsakul A.          25-09-2020      Revise to Standard AEP Framework 3.0
#
########################################################################
***********************************************************************/

CREATE LOCAL TEMPORARY TABLE CCB_RD_DEAL_DETL ON COMMIT PRESERVE ROWS AS 
      SELECT
            IM_CCB_RD_DEAL_DETL.DEAL_NUMB      AS DEAL_NUMB      ,
            IM_CCB_RD_DEAL_DETL.DEAL_MAST      AS DEAL_MAST      ,
            IM_CCB_RD_DEAL_DETL.PRET_DEAL_NUMB AS PRET_DEAL_NUMB ,
            IM_CCB_RD_DEAL_DETL.BLPD_CODE      AS BLPD_CODE      ,
            IM_CCB_RD_DEAL_DETL.DEAL_TYPE      AS DEAL_TYPE      ,
            IM_CCB_RD_DEAL_DETL.BRNC_CODE      AS BRNC_CODE      ,
            IM_CCB_RD_DEAL_DETL.PRNT_CONX      AS PRNT_CONX      ,
            IM_CCB_RD_DEAL_DETL.PRNT_DPST      AS PRNT_DPST      ,
            IM_CCB_RD_DEAL_DETL.AE_CODE        AS AE_CODE        ,
            IM_CCB_RD_DEAL_DETL.EFFC_DATE      AS EFFC_DATE      ,
            IM_CCB_RD_DEAL_DETL.EXPR_DATE      AS EXPR_DATE      ,
            IM_CCB_RD_DEAL_DETL.REMK           AS REMK           ,
            IM_CCB_RD_DEAL_DETL.BLPD_CODE      AS SECR_BLPD_CODE ,
            IM_CCB_RD_DEAL_DETL.DEAL_NUMB      AS SECR_DEAL_NUMB ,
            IM_CCB_RD_DEAL_DETL.BRNC_CODE      AS SECR_BRNC_CODE
      FROM
            ${DB_ODS}.DIM_CCB_RD_DEAL_DETL IM_CCB_RD_DEAL_DETL
      WHERE
            IM_CCB_RD_DEAL_DETL.FILE_DATE = '${DATE_DATE}'
      GROUP BY
            IM_CCB_RD_DEAL_DETL.DEAL_NUMB      ,
            IM_CCB_RD_DEAL_DETL.DEAL_MAST      ,
            IM_CCB_RD_DEAL_DETL.PRET_DEAL_NUMB ,
            IM_CCB_RD_DEAL_DETL.BLPD_CODE      ,
            IM_CCB_RD_DEAL_DETL.DEAL_TYPE      ,
            IM_CCB_RD_DEAL_DETL.BRNC_CODE      ,
            IM_CCB_RD_DEAL_DETL.PRNT_CONX      ,
            IM_CCB_RD_DEAL_DETL.PRNT_DPST      ,
            IM_CCB_RD_DEAL_DETL.AE_CODE        ,
            IM_CCB_RD_DEAL_DETL.EFFC_DATE      ,
            IM_CCB_RD_DEAL_DETL.EXPR_DATE      ,
            IM_CCB_RD_DEAL_DETL.REMK           ,
            IM_CCB_RD_DEAL_DETL.BLPD_CODE      ,
            IM_CCB_RD_DEAL_DETL.DEAL_NUMB      ,
            IM_CCB_RD_DEAL_DETL.BRNC_CODE;   -- 17,815


CREATE LOCAL TEMPORARY TABLE VOL_DEAL_DETL ON COMMIT PRESERVE ROWS AS 
    WITH IM_CCB_RD_DEAL AS
        (
            SELECT T.*
            FROM
                (
                    SELECT
                        DEAL_MAST,
                        DEAL_NAME,
                        ROW_NUMBER() OVER (PARTITION BY DEAL_MAST order by file_date desc) AS RNT
                    FROM
                        ${DB_ODS}.DIM_CCB_RD_DEAL
                    WHERE
                        FILE_DATE = '${DATE_DATE}'
                )
                T
            WHERE
                T.RNT = 1
        )
        ,
        IM_CCB_RD_BILL_PRDT AS
        (
            SELECT
                BLPD_CODE,
                LONG_DESC
            FROM
                ${DB_ODS}.DIM_CCB_RD_BILL_PRDT
            WHERE
                FILE_DATE = '${DATE_DATE}'
            GROUP BY
                BLPD_CODE,
                LONG_DESC
        )
        ,
        IM_CCB_RD_DEAL_TYPE AS
        (
            SELECT
                DEAL_TYPE,
                LONG_DESC
            FROM
                ${DB_ODS}.DIM_CCB_RD_DEAL_TYPE
            WHERE
                FILE_DATE = '${DATE_DATE}'
            GROUP BY
                DEAL_TYPE,
                LONG_DESC
        )
        ,
        IM_CCB_RD_TAC_BRNC AS
        (
            SELECT
                BRNC_CODE,
                LONG_DESC
            FROM
                ${DB_BASE}.DWR_CCB_RD_TAC_BRNC
            GROUP BY
                BRNC_CODE,
                LONG_DESC
        )
      SELECT
          IM_CCB_RD_DEAL_DETL.DEAL_NUMB      AS DEAL_NUMB      ,
          IM_CCB_RD_DEAL_DETL.DEAL_MAST      AS DEAL_MAST      ,
          IM_CCB_RD_DEAL.DEAL_NAME           AS DEAL_NAME      ,
          IM_CCB_RD_DEAL_DETL.PRET_DEAL_NUMB AS PRET_DEAL_NUMB ,
          IM_CCB_RD_DEAL_DETL.BLPD_CODE      AS BLPD_CODE      ,
          IM_CCB_RD_BILL_PRDT.LONG_DESC      AS BLPD_DESC      ,
          IM_CCB_RD_DEAL_DETL.DEAL_TYPE      AS DEAL_TYPE      ,
          IM_CCB_RD_DEAL_TYPE.LONG_DESC      AS DEAL_TYPE_DESC ,
          IM_CCB_RD_DEAL_DETL.BRNC_CODE      AS BRNC_CODE      ,
          IM_CCB_RD_TAC_BRNC.LONG_DESC       AS BRNC_DESC      ,
          IM_CCB_RD_DEAL_DETL.PRNT_CONX      AS PRNT_CONX      ,
          IM_CCB_RD_DEAL_DETL.PRNT_DPST      AS PRNT_DPST      ,
          IM_CCB_RD_DEAL_DETL.AE_CODE        AS AE_CODE        ,
          IM_CCB_RD_DEAL_DETL.EFFC_DATE      AS EFFC_DATE      ,
          IM_CCB_RD_DEAL_DETL.EXPR_DATE      AS EXPR_DATE      ,
          IM_CCB_RD_DEAL_DETL.REMK           AS REMK           ,
          IM_CCB_RD_DEAL_DETL.BLPD_CODE      AS SECR_BLPD_CODE ,
          IM_CCB_RD_DEAL_DETL.DEAL_NUMB      AS SECR_DEAL_NUMB ,
          IM_CCB_RD_DEAL_DETL.BRNC_CODE      AS SECR_BRNC_CODE
      FROM
          CCB_RD_DEAL_DETL IM_CCB_RD_DEAL_DETL
          LEFT JOIN
                IM_CCB_RD_DEAL
              ON
                  IM_CCB_RD_DEAL_DETL.DEAL_MAST = IM_CCB_RD_DEAL.DEAL_MAST
          LEFT JOIN
                IM_CCB_RD_BILL_PRDT
              ON
                  IM_CCB_RD_DEAL_DETL.BLPD_CODE = IM_CCB_RD_BILL_PRDT.BLPD_CODE
          LEFT JOIN 
                IM_CCB_RD_DEAL_TYPE
              ON
                  IM_CCB_RD_DEAL_DETL.DEAL_TYPE = IM_CCB_RD_DEAL_TYPE.DEAL_TYPE
          LEFT JOIN
                IM_CCB_RD_TAC_BRNC
              ON
                  IM_CCB_RD_DEAL_DETL.BRNC_CODE = IM_CCB_RD_TAC_BRNC.BRNC_CODE
      WHERE
          IM_CCB_RD_DEAL.DEAL_NAME         IS NOT NULL
          OR IM_CCB_RD_BILL_PRDT.LONG_DESC IS NOT NULL
          OR IM_CCB_RD_DEAL_TYPE.LONG_DESC IS NOT NULL
          OR IM_CCB_RD_TAC_BRNC.LONG_DESC  IS NOT NULL
      UNION ALL
      SELECT
          IM_CCB_RD_DEAL_DETL.DEAL_NUMB      AS DEAL_NUMB      ,
          IM_CCB_RD_DEAL_DETL.DEAL_MAST      AS DEAL_MAST      ,
          IM_CCB_RD_DEAL.DEAL_NAME           AS DEAL_NAME      ,
          IM_CCB_RD_DEAL_DETL.PRET_DEAL_NUMB AS PRET_DEAL_NUMB ,
          IM_CCB_RD_DEAL_DETL.BLPD_CODE      AS BLPD_CODE      ,
          IM_CCB_RD_BILL_PRDT.LONG_DESC      AS BLPD_DESC      ,
          IM_CCB_RD_DEAL_DETL.DEAL_TYPE      AS DEAL_TYPE      ,
          IM_CCB_RD_DEAL_TYPE.LONG_DESC      AS DEAL_TYPE_DESC ,
          IM_CCB_RD_DEAL_DETL.BRNC_CODE      AS BRNC_CODE      ,
          IM_CCB_RD_TAC_BRNC.LONG_DESC       AS BRNC_DESC      ,
          IM_CCB_RD_DEAL_DETL.PRNT_CONX      AS PRNT_CONX      ,
          IM_CCB_RD_DEAL_DETL.PRNT_DPST      AS PRNT_DPST      ,
          IM_CCB_RD_DEAL_DETL.AE_CODE        AS AE_CODE        ,
          IM_CCB_RD_DEAL_DETL.EFFC_DATE      AS EFFC_DATE      ,
          IM_CCB_RD_DEAL_DETL.EXPR_DATE      AS EXPR_DATE      ,
          IM_CCB_RD_DEAL_DETL.REMK           AS REMK           ,
          IM_CCB_RD_DEAL_DETL.BLPD_CODE      AS SECR_BLPD_CODE ,
          IM_CCB_RD_DEAL_DETL.DEAL_NUMB      AS SECR_DEAL_NUMB ,
          IM_CCB_RD_DEAL_DETL.BRNC_CODE      AS SECR_BRNC_CODE
      FROM
          CCB_RD_DEAL_DETL IM_CCB_RD_DEAL_DETL
          LEFT JOIN
                IM_CCB_RD_DEAL
              ON
                  IM_CCB_RD_DEAL_DETL.DEAL_MAST = IM_CCB_RD_DEAL.DEAL_MAST
          LEFT JOIN
                IM_CCB_RD_BILL_PRDT
              ON
                  IM_CCB_RD_DEAL_DETL.BLPD_CODE = IM_CCB_RD_BILL_PRDT.BLPD_CODE
          LEFT JOIN 
                IM_CCB_RD_DEAL_TYPE
              ON
                  IM_CCB_RD_DEAL_DETL.DEAL_TYPE = IM_CCB_RD_DEAL_TYPE.DEAL_TYPE
          LEFT JOIN
                IM_CCB_RD_TAC_BRNC
              ON
                  IM_CCB_RD_DEAL_DETL.BRNC_CODE = IM_CCB_RD_TAC_BRNC.BRNC_CODE
      WHERE
          IM_CCB_RD_DEAL.DEAL_NAME IS NULL
      UNION ALL
      SELECT
          IM_CCB_RD_DEAL_DETL.DEAL_NUMB      AS DEAL_NUMB      ,
          IM_CCB_RD_DEAL_DETL.DEAL_MAST      AS DEAL_MAST      ,
          IM_CCB_RD_DEAL.DEAL_NAME           AS DEAL_NAME      ,
          IM_CCB_RD_DEAL_DETL.PRET_DEAL_NUMB AS PRET_DEAL_NUMB ,
          IM_CCB_RD_DEAL_DETL.BLPD_CODE      AS BLPD_CODE      ,
          IM_CCB_RD_BILL_PRDT.LONG_DESC      AS BLPD_DESC      ,
          IM_CCB_RD_DEAL_DETL.DEAL_TYPE      AS DEAL_TYPE      ,
          IM_CCB_RD_DEAL_TYPE.LONG_DESC      AS DEAL_TYPE_DESC ,
          IM_CCB_RD_DEAL_DETL.BRNC_CODE      AS BRNC_CODE      ,
          IM_CCB_RD_TAC_BRNC.LONG_DESC       AS BRNC_DESC      ,
          IM_CCB_RD_DEAL_DETL.PRNT_CONX      AS PRNT_CONX      ,
          IM_CCB_RD_DEAL_DETL.PRNT_DPST      AS PRNT_DPST      ,
          IM_CCB_RD_DEAL_DETL.AE_CODE        AS AE_CODE        ,
          IM_CCB_RD_DEAL_DETL.EFFC_DATE      AS EFFC_DATE      ,
          IM_CCB_RD_DEAL_DETL.EXPR_DATE      AS EXPR_DATE      ,
          IM_CCB_RD_DEAL_DETL.REMK           AS REMK           ,
          IM_CCB_RD_DEAL_DETL.BLPD_CODE      AS SECR_BLPD_CODE ,
          IM_CCB_RD_DEAL_DETL.DEAL_NUMB      AS SECR_DEAL_NUMB ,
          IM_CCB_RD_DEAL_DETL.BRNC_CODE      AS SECR_BRNC_CODE
      FROM
          CCB_RD_DEAL_DETL IM_CCB_RD_DEAL_DETL
          LEFT JOIN
                IM_CCB_RD_DEAL
              ON
                  IM_CCB_RD_DEAL_DETL.DEAL_MAST = IM_CCB_RD_DEAL.DEAL_MAST
          LEFT JOIN
                IM_CCB_RD_BILL_PRDT
              ON
                  IM_CCB_RD_DEAL_DETL.BLPD_CODE = IM_CCB_RD_BILL_PRDT.BLPD_CODE
          LEFT JOIN 
                IM_CCB_RD_DEAL_TYPE
              ON
                  IM_CCB_RD_DEAL_DETL.DEAL_TYPE = IM_CCB_RD_DEAL_TYPE.DEAL_TYPE
          LEFT JOIN
                IM_CCB_RD_TAC_BRNC
              ON
                  IM_CCB_RD_DEAL_DETL.BRNC_CODE = IM_CCB_RD_TAC_BRNC.BRNC_CODE
      WHERE
          IM_CCB_RD_BILL_PRDT.LONG_DESC IS NULL
      UNION ALL
      SELECT
          IM_CCB_RD_DEAL_DETL.DEAL_NUMB      AS DEAL_NUMB      ,
          IM_CCB_RD_DEAL_DETL.DEAL_MAST      AS DEAL_MAST      ,
          IM_CCB_RD_DEAL.DEAL_NAME           AS DEAL_NAME      ,
          IM_CCB_RD_DEAL_DETL.PRET_DEAL_NUMB AS PRET_DEAL_NUMB ,
          IM_CCB_RD_DEAL_DETL.BLPD_CODE      AS BLPD_CODE      ,
          IM_CCB_RD_BILL_PRDT.LONG_DESC      AS BLPD_DESC      ,
          IM_CCB_RD_DEAL_DETL.DEAL_TYPE      AS DEAL_TYPE      ,
          IM_CCB_RD_DEAL_TYPE.LONG_DESC      AS DEAL_TYPE_DESC ,
          IM_CCB_RD_DEAL_DETL.BRNC_CODE      AS BRNC_CODE      ,
          IM_CCB_RD_TAC_BRNC.LONG_DESC       AS BRNC_DESC      ,
          IM_CCB_RD_DEAL_DETL.PRNT_CONX      AS PRNT_CONX      ,
          IM_CCB_RD_DEAL_DETL.PRNT_DPST      AS PRNT_DPST      ,
          IM_CCB_RD_DEAL_DETL.AE_CODE        AS AE_CODE        ,
          IM_CCB_RD_DEAL_DETL.EFFC_DATE      AS EFFC_DATE      ,
          IM_CCB_RD_DEAL_DETL.EXPR_DATE      AS EXPR_DATE      ,
          IM_CCB_RD_DEAL_DETL.REMK           AS REMK           ,
          IM_CCB_RD_DEAL_DETL.BLPD_CODE      AS SECR_BLPD_CODE ,
          IM_CCB_RD_DEAL_DETL.DEAL_NUMB      AS SECR_DEAL_NUMB ,
          IM_CCB_RD_DEAL_DETL.BRNC_CODE      AS SECR_BRNC_CODE
      FROM
          CCB_RD_DEAL_DETL IM_CCB_RD_DEAL_DETL
          LEFT JOIN
                IM_CCB_RD_DEAL
              ON
                  IM_CCB_RD_DEAL_DETL.DEAL_MAST = IM_CCB_RD_DEAL.DEAL_MAST
          LEFT JOIN
                IM_CCB_RD_BILL_PRDT
              ON
                  IM_CCB_RD_DEAL_DETL.BLPD_CODE = IM_CCB_RD_BILL_PRDT.BLPD_CODE
          LEFT JOIN 
                IM_CCB_RD_DEAL_TYPE
              ON
                  IM_CCB_RD_DEAL_DETL.DEAL_TYPE = IM_CCB_RD_DEAL_TYPE.DEAL_TYPE
          LEFT JOIN
                IM_CCB_RD_TAC_BRNC
              ON
                  IM_CCB_RD_DEAL_DETL.BRNC_CODE = IM_CCB_RD_TAC_BRNC.BRNC_CODE
      WHERE
          IM_CCB_RD_DEAL_TYPE.LONG_DESC IS NULL
      UNION ALL
      SELECT
          IM_CCB_RD_DEAL_DETL.DEAL_NUMB      AS DEAL_NUMB      ,
          IM_CCB_RD_DEAL_DETL.DEAL_MAST      AS DEAL_MAST      ,
          IM_CCB_RD_DEAL.DEAL_NAME           AS DEAL_NAME      ,
          IM_CCB_RD_DEAL_DETL.PRET_DEAL_NUMB AS PRET_DEAL_NUMB ,
          IM_CCB_RD_DEAL_DETL.BLPD_CODE      AS BLPD_CODE      ,
          IM_CCB_RD_BILL_PRDT.LONG_DESC      AS BLPD_DESC      ,
          IM_CCB_RD_DEAL_DETL.DEAL_TYPE      AS DEAL_TYPE      ,
          IM_CCB_RD_DEAL_TYPE.LONG_DESC      AS DEAL_TYPE_DESC ,
          IM_CCB_RD_DEAL_DETL.BRNC_CODE      AS BRNC_CODE      ,
          IM_CCB_RD_TAC_BRNC.LONG_DESC       AS BRNC_DESC      ,
          IM_CCB_RD_DEAL_DETL.PRNT_CONX      AS PRNT_CONX      ,
          IM_CCB_RD_DEAL_DETL.PRNT_DPST      AS PRNT_DPST      ,
          IM_CCB_RD_DEAL_DETL.AE_CODE        AS AE_CODE        ,
          IM_CCB_RD_DEAL_DETL.EFFC_DATE      AS EFFC_DATE      ,
          IM_CCB_RD_DEAL_DETL.EXPR_DATE      AS EXPR_DATE      ,
          IM_CCB_RD_DEAL_DETL.REMK           AS REMK           ,
          IM_CCB_RD_DEAL_DETL.BLPD_CODE      AS SECR_BLPD_CODE ,
          IM_CCB_RD_DEAL_DETL.DEAL_NUMB      AS SECR_DEAL_NUMB ,
          IM_CCB_RD_DEAL_DETL.BRNC_CODE      AS SECR_BRNC_CODE
      FROM
          CCB_RD_DEAL_DETL IM_CCB_RD_DEAL_DETL
          LEFT JOIN
                IM_CCB_RD_DEAL
              ON
                  IM_CCB_RD_DEAL_DETL.DEAL_MAST = IM_CCB_RD_DEAL.DEAL_MAST
          LEFT JOIN
                IM_CCB_RD_BILL_PRDT
              ON
                  IM_CCB_RD_DEAL_DETL.BLPD_CODE = IM_CCB_RD_BILL_PRDT.BLPD_CODE
          LEFT JOIN 
                IM_CCB_RD_DEAL_TYPE
              ON
                  IM_CCB_RD_DEAL_DETL.DEAL_TYPE = IM_CCB_RD_DEAL_TYPE.DEAL_TYPE
          LEFT JOIN
                IM_CCB_RD_TAC_BRNC
              ON
                  IM_CCB_RD_DEAL_DETL.BRNC_CODE = IM_CCB_RD_TAC_BRNC.BRNC_CODE
      WHERE
          IM_CCB_RD_TAC_BRNC.LONG_DESC IS NULL;  -- 17,815


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
    ( DEAL_NUMB          ,
        DEAL_MAST        ,
        DEAL_NAME        ,
        PRET_DEAL_NUMB   ,
        BLPD_CODE        ,
        BLPD_DESC        ,
        DEAL_TYPE        ,
        DEAL_TYPE_DESC   ,
        BRNC_CODE        ,
        BRNC_DESC        ,
        PRNT_CONX        ,
        PRNT_DPST        ,
        AE_CODE          ,
        EFFC_DATE        ,
        EXPR_DATE        ,
        REMK             ,
        SECR_BLPD_CODE   ,
        SECR_DEAL_NUMB   ,
        SECR_BRNC_CODE   ,
        REC_START_DT     ,
        REC_END_DT       ,
        REC_DELETED_FLAG ,
        BUSINESS_DATE
    )
SELECT
    DEAL_NUMB                                   ,
    DEAL_MAST                                   ,
    DEAL_NAME					,
    PRET_DEAL_NUMB                              ,
    BLPD_CODE                                   ,
    BLPD_DESC                                   ,
    DEAL_TYPE                                   ,
    DEAL_TYPE_DESC                              ,
    BRNC_CODE                                   ,
    BRNC_DESC                                   ,
    PRNT_CONX                                   ,
    PRNT_DPST                                   ,
    AE_CODE                                     ,
    EFFC_DATE                                   ,
    EXPR_DATE                                   ,
    REMK                                        ,
    SECR_BLPD_CODE                              ,
    SECR_DEAL_NUMB                              ,
    SECR_BRNC_CODE                              ,
    '${DATE_DATE} 00:00:00' AS REC_START_DT     ,
    '9999-12-31 23:59:59'   AS REC_END_DT       ,
    '0'                     AS REC_DELETED_FLAG ,
    '${DATE_DATE}'          AS BUSINESS_DATE
FROM
    VOL_DEAL_DETL   -- 17,815
;
