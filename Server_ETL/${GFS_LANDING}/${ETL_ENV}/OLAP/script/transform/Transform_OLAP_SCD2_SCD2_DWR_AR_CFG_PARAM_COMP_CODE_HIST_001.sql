/***********************************************************************
###################################################################################
#
# Project         :  DTAC - AEP
# Process name    :  SCD2_DWR_AR_CFG_PARAM_COMP_CODE_HIST
# Team            :  BI
# --------------------------------------------------------------------
# Purpose         :  SQL Script to load T3 To maintain daily master Sale Profile
# 
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  SOURCE TABLE : DTPVTO.DIM_CBS_AR_CFG_PARAM_COMP_CODE
# --------------------------------------------------------------------
#  TARGET TABLE : DTPVTB.DWR_AR_CFG_PARAM_COMP_CODE_HIST
# ---------------------------------------------------------------------
# DATABASE VARIABLES AND SUBSTITUTE VALUES
#     ${DB_ODS}   =  DTDVTO    ** TO READ FROM T2 TABLE      **
#     ${DB_STAGE} =  DTDVTT    ** STAGING WORK DB            **
#     ${DB_TMP}   =  DTDVTT    ** TO CREATE TEMP TABLE       **
#     ${DB_LOG}   =  DTDVTL    ** TO INSERT LOG TABLE        **
#     ${DB_AGG}   =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3 **
#     ${DB_OPR}   =  DTDVTA_OPR** TO DELETE/INSERT/UPDATE T3 **
#  ---------------------------------------------------------------------
# Change History  :
# Version   Changed By            Date            Descriptions
# ---------------------------------------------------------------------
# 1.0       Krailas s.            28-08-2020      Initial Version
# 1.1       Suebsakul A.          24-09-2020      Revise to Framework AEP 3.0
# 2.0       Watcharin KO.         02-03-2023      Modify TRUE address choose from comp_cd 10
###################################################################################
***********************************************************************/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};
-- INSERT INTO READY to TARGET
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
    (   COMP_CD           ,
        CMNY_CODE      ,
        COMP_NAME_THA  ,
        ADDR_1_THA     ,
        CORP_TAX_ID    ,
        FILE_ID        ,
        FILE_NAME      ,
        FILE_DATE      ,
        RCRD_STRT_DT -- This Field Require SDC2
    )
WITH WITH_AR_CFG_PARAM_COMP_CODE AS
    (
        SELECT
            AR_CFG_PARM_COMP_CD.COMP_CD   COMP_CD      ,
            AR_CFG_PARM_COMP_CD.CFG_KEY   CFG_KEY      ,
            AR_CFG_PARM_COMP_CD.CFG_DESC  CFG_DESC     ,
            AR_CFG_PARM_COMP_CD.CFG_VALUE CFG_VALUE    ,
            AR_CFG_PARM_COMP_CD.CFG_VALUE COMP_NAME_THA,
            AR_CFG_PARM_COMP_CD.FILE_ID   FILE_ID      ,
            AR_CFG_PARM_COMP_CD.FILE_NAME FILE_NAME    ,
            AR_CFG_PARM_COMP_CD.FILE_DATE FILE_DATE
        FROM
             ${DB_ODS}.DIM_CBS_AR_CFG_PARAM_COMP_CODE AS AR_CFG_PARM_COMP_CD
        WHERE 1=1
        AND CAST(FILE_DATE AS DATE) = DATE'${NEXT_DATE_DATE}'

        AND((REGEXP_LIKE(CFG_KEY, 'dtn|paysbuy|clearinghouse') AND COMP_CD = 20)
        OR (REGEXP_LIKE(CFG_KEY, 'dtac') AND COMP_CD = 10))
   )
SELECT
    COMP_CD                             ,
    CMNY_CODE                           ,
    COMP_NAME_THA                       ,
    ADDR_1_THA                          ,
    CORP_TAX_ID                         ,
    FILE_ID                             ,
    FILE_NAME                           ,
    FILE_DATE                           ,
    FILE_DATE-1 AS RCRD_STRT_DT
FROM
    (
        SELECT
            CASE WHEN  A.CMNY_CODE = '01' THEN '10' ELSE '20' END AS COMP_CD ,
            A.CMNY_CODE    ,
            A.COMP_NAME_THA,
            B.ADDR_1_THA   ,
            C.CORP_TAX_ID  ,
            A.FILE_ID      ,
            A.FILE_NAME    ,
            A.FILE_DATE    ,
            ROW_NUMBER() OVER (PARTITION BY A.CMNY_CODE ORDER BY
                               A.CMNY_CODE ASC,A.COMP_NAME_THA ASC,B.ADDR_1_THA DESC,C.CORP_TAX_ID ASC ) AS ROW_COM_INFO
        FROM
            (
                SELECT
                    COMP_CD,
                    CASE
                        WHEN TRIM(AR_CFG_PARM_COMP_CD.CFG_KEY) LIKE '%dtac%'
                            THEN '01'
                        WHEN TRIM(AR_CFG_PARM_COMP_CD.CFG_KEY) LIKE '%dtn%'
                            THEN '02'
                        WHEN TRIM(AR_CFG_PARM_COMP_CD.CFG_KEY) LIKE '%paysbuy%'
                            THEN '12'
                        WHEN TRIM(AR_CFG_PARM_COMP_CD.CFG_KEY) LIKE '%clearinghouse%'
                            THEN '99'
                    END       AS CMNY_CODE    ,
                    CFG_VALUE    COMP_NAME_THA,
                    FILE_ID                   ,
                    FILE_NAME                 ,
                    FILE_DATE
                FROM
                    WITH_AR_CFG_PARAM_COMP_CODE AR_CFG_PARM_COMP_CD
                WHERE
                    CFG_KEY LIKE 'ar.system.company.info.%.th'
            )
            A
            INNER JOIN
                (
                    SELECT
                        CASE
                            WHEN TRIM(AR_CFG_PARM_COMP_CD.CFG_KEY) LIKE '%dtac%'
                                THEN '01'
                            WHEN TRIM(AR_CFG_PARM_COMP_CD.CFG_KEY) LIKE '%dtn%'
                                THEN '02'
                            WHEN TRIM(AR_CFG_PARM_COMP_CD.CFG_KEY) LIKE '%paysbuy%'
                                THEN '12'
                            WHEN TRIM(AR_CFG_PARM_COMP_CD.CFG_KEY) LIKE '%clearinghouse%'
                                THEN '99'
                        END       AS CMNY_CODE,
                        CFG_VALUE    ADDR_1_THA
                    FROM
                        WITH_AR_CFG_PARAM_COMP_CODE AR_CFG_PARM_COMP_CD
                    WHERE
                        CFG_KEY LIKE 'ar.system.company.addr.%.th'
                )
                B
                ON
                    A.CMNY_CODE = B.CMNY_CODE
            INNER JOIN
                (
                    SELECT
                        CASE
                            WHEN TRIM(AR_CFG_PARM_COMP_CD.CFG_KEY) LIKE '%dtac%'
                                THEN '01'
                            WHEN TRIM(AR_CFG_PARM_COMP_CD.CFG_KEY) LIKE '%dtn%'
                                THEN '02'
                            WHEN TRIM(AR_CFG_PARM_COMP_CD.CFG_KEY) LIKE '%paysbuy%'
                                THEN '12'
                            WHEN TRIM(AR_CFG_PARM_COMP_CD.CFG_KEY) LIKE '%clearinghouse%'
                                THEN '99'
                        END       AS CMNY_CODE,
                        CFG_VALUE    CORP_TAX_ID
                    FROM
                        WITH_AR_CFG_PARAM_COMP_CODE AR_CFG_PARM_COMP_CD
                    WHERE
                        CFG_KEY LIKE 'ar.system.company.tax.id.%'
                )
                C
                ON
                    A.CMNY_CODE = C.CMNY_CODE
    )
    AS COMP_INFO
WHERE
    ROW_COM_INFO = 1;

