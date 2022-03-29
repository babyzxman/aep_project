
/* #######################################################################
#  Script        :  Transform_OLAP_SCD2_SCD2_DWR_CCB_CS_BRBN_HRDW_HIST_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  SCD2_DWR_CCB_CS_BRBN_HRDW_HIST
#  Team          :  BI
#  Developer     :  Sasipin S.
#  SA            :  Ugrit H.
#  Description   :  SQL Script for Mercury Project
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script for Mercury Project
#  Target Table  :  DTPVTB.DWR_CCB_CS_BRBN_HRDW_HIST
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sasipin S.     2021-08-17         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */

/*------------------------------------------------------------
CRETAE TEMP TABLE > DWR_CCB_CS_BRBN_HRDW_HIST_TEMP
------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE DWR_CCB_CS_BRBN_HRDW_HIST_TEMP ON COMMIT PRESERVE ROWS AS
SELECT
        ODS.SEQN
        ,ODS.REFN_ID
        ,ODS.HRDW_TYPE
        ,ODS.HRDW_BRND
        ,ODS.HRDW_MODL
        ,ODS.HRDW_SERL
        ,ODS.LIVE_FLAG
        ,ODS.RETN_FLAG
        ,ODS.CRTD_DTTM
        ,ODS.CRTD_BY
        ,ODS.LAST_CHNG_DTTM
        ,ODS.LAST_CHNG_BY
        ,ODS.FILE_NAME
        ,ODS.FILE_DATE
        ,ODS.LAST_CHNG_DTTM AS RCRD_STRT_DT
FROM ${DB_ODS}.DWO_CCB_CS_BRBN_HRDW AS ODS
LEFT JOIN ${DB_BASE}.DWR_CCB_CS_BRBN_HRDW_HIST AS HIST
        ON ODS.REFN_ID = HIST.REFN_ID
LEFT JOIN ${DB_BASE}.DWR_CCB_CS_BRBN_HRDW_HIST AS PREV
        ON ODS.REFN_ID = PREV.REFN_ID
        AND PREV.RCRD_END_DT = CAST('9999-12-31 23:59:59' AS TIMESTAMP)
WHERE ODS.FILE_DATE = '${DATE_DATE}'::DATE
AND ( HIST.REFN_ID IS NULL
        OR
        PREV.LAST_CHNG_DTTM <> ODS.LAST_CHNG_DTTM );


/* -------------------------------------------------------------
--Insert/Update => DWR_CCB_CS_BRBN_HRDW_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
        SEQN
        ,REFN_ID
        ,HRDW_TYPE
        ,HRDW_BRND
        ,HRDW_MODL
        ,HRDW_SERL
        ,CUST_LIVE_FLAG
        ,CUST_RETURN_FLAG
        ,CREATED_DTTM
        ,CREATED_BY
        ,LAST_CHNG_DTTM
        ,LAST_CHNG_BY
        ,FILE_NAME
        ,FILE_DATE
        ,BUSINESS_DATE
        ,RCRD_STRT_DT
)
SELECT DISTINCT
        SEQN
        ,REFN_ID
        ,HRDW_TYPE
        ,HRDW_BRND
        ,HRDW_MODL
        ,HRDW_SERL
        ,LIVE_FLAG AS CUST_LIVE_FLAG
        ,RETN_FLAG AS CUST_RETURN_FLAG
        ,CRTD_DTTM AS CREATED_DTTM
        ,CRTD_BY AS CREATED_BY
        ,LAST_CHNG_DTTM
        ,LAST_CHNG_BY
        ,FILE_NAME
        ,FILE_DATE
        ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
        ,RCRD_STRT_DT
FROM DWR_CCB_CS_BRBN_HRDW_HIST_TEMP;

