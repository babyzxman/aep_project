
/* #######################################################################
#  Script        :  Transform_OLAP_SCD2_SCD2_DWR_CCB_CS_BRBN_SBSP_HIST_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  SCD2_DWR_CCB_CS_BRBN_SBSP_HIST
#  Team          :  BI
#  Developer     :  Sasipin S.
#  SA            :  Ugrit H.
#  Description   :  SQL Script for Mercury Project
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script for Mercury Project
#  Target Table  :  DTPVTB.DWR_CCB_CS_BRBN_SBSP_HIST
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

CREATE LOCAL TEMPORARY TABLE DWO_CCB_CS_BRBN_SBSP ON COMMIT PRESERVE ROWS AS
SELECT * , ROW_NUMBER() OVER (PARTITION BY REFN_ID, SBSP_CODE ORDER BY LAST_CHNG_DTTM DESC) AS ROW_N 
FROM ${DB_ODS}.DWO_CCB_CS_BRBN_SBSP ODS
WHERE ODS.FILE_DATE = '${DATE_DATE}'::DATE;

/*------------------------------------------------------------
CRETAE TEMP TABLE > DWR_CCB_CS_BRBN_SBSP_HIST_TEMP
------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE DWR_CCB_CS_BRBN_SBSP_HIST_TEMP ON COMMIT PRESERVE ROWS AS
SELECT
        ODS.SEQN
        ,ODS.REFN_ID
        ,ODS.SBSP_TYPE
        ,ODS.SBSP_CODE
        ,ODS.STRT_DTTM
        ,ODS.END_DTTM
        ,ODS.CRTD_DTTM
        ,ODS.CRTD_BY
        ,ODS.LAST_CHNG_DTTM
        ,ODS.LAST_CHNG_BY
        ,ODS.FILE_NAME
        ,ODS.FILE_DATE
        ,ODS.LAST_CHNG_DTTM AS RCRD_STRT_DT
FROM DWO_CCB_CS_BRBN_SBSP AS ODS
LEFT JOIN ${DB_BASE}.DWR_CCB_CS_BRBN_SBSP_HIST AS HIST
        ON ODS.REFN_ID = HIST.REFN_ID
	AND ODS.SBSP_CODE = HIST.SBSP_CODE
LEFT JOIN ${DB_BASE}.DWR_CCB_CS_BRBN_SBSP_HIST AS PREV
        ON ODS.REFN_ID = PREV.REFN_ID
	AND ODS.SBSP_CODE = PREV.SBSP_CODE
        AND PREV.RCRD_END_DT = CAST('9999-12-31 23:59:59' AS TIMESTAMP)
WHERE ODS.FILE_DATE = '${DATE_DATE}'::DATE
AND ROW_N = 1 
AND (( HIST.REFN_ID IS NULL AND HIST.SBSP_CODE IS NULL)
        OR
        PREV.LAST_CHNG_DTTM <> ODS.LAST_CHNG_DTTM );


/* -------------------------------------------------------------
--Insert/Update => DWR_CCB_CS_BRBN_SBSP_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
        SEQN
        ,REFN_ID
        ,SBSP_TYPE
        ,SBSP_CODE
        ,SBSP_STRT_DTTM
        ,SBSP_END_DTTM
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
        ,SBSP_TYPE
        ,SBSP_CODE
        ,STRT_DTTM AS SBSP_STRT_DTTM
        ,END_DTTM AS SBSP_END_DTTM
        ,CRTD_DTTM AS CREATED_DTTM
        ,CRTD_BY AS CREATED_BY
        ,LAST_CHNG_DTTM
        ,LAST_CHNG_BY
        ,FILE_NAME
        ,FILE_DATE
        ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
        ,RCRD_STRT_DT
FROM DWR_CCB_CS_BRBN_SBSP_HIST_TEMP;

