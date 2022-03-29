/*#######################################################################
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_SCD2_DWR_CBS_BILLCYCLEID_HIST_001.sql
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
#  1.0       Sasipin S.            29-09-2020      Initial Version
########################################################################*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    BILL_CYCLE_MONTH,
    BILL_CYCLE_TYPE,
    BILL_CYCLE_ID,
    OPEN_DATE,
    END_DT,
    NEXT_BILL_CYCLE_ID,
    DUE_DATE,
    EFFECTIVE,
    BILL_RUN_DATE,
    STATUS,
    COMP_CD,
    FILE_DATE,
    FILE_NAME,
    RCRD_STRT_DT
)
SELECT
    BILL_CYCLE_MONTH,
    BILL_CYCLE_TYPE,
    BILL_CYCLE_ID,
    OPEN_DATE,
    END_DT,
    NEXT_BILL_CYCLE_ID,
    DUE_DATE,
    EFFECTIVE,
    BILL_RUN_DATE,
    STATUS,
    COMP_CD,
    FILE_DATE,
    FILE_NAME,
   '${DATE_DATE} 00:00:00' AS RCRD_STRT_DT
FROM  ${DB_ODS}.DIM_CBS_BILLCYCLEID AS BLL_BILLCYCLEID_DTN
WHERE FILE_DATE = DATE'${NEXT_DATE_DATE}';


