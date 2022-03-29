/*#######################################################################
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_DWR_DEF_CBS_PRODUCT_RANGE_HIST_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load SCD2
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTDVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTDVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTDVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTDVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sasipin S.            2020-08-31      Initial Version
########################################################################*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    PROD_RNG_ID,
    PROD_RNG_DES,
    PROD_ID_RNG_STRT,
    PROD_ID_RNG_END,
    COMP_CD,
    FILE_NAME,
    FILE_DATE,
    RCRD_STRT_DT
)
SELECT 
    PROD_RNG_ID,
    PROD_RNG_DES,
    PROD_ID_RNG_STRT,
    PROD_ID_RNG_END,
    COMP_CD,
    FILE_NAME,
    FILE_DATE,
    '${DATE_DATE} 00:00:00' AS RCRD_STRT_DT
FROM  ${DB_ODS}.DIM_DEF_CBS_PRODUCT_RANGE
WHERE FILE_DATE = '${DATE_DATE}'::DATE ;

