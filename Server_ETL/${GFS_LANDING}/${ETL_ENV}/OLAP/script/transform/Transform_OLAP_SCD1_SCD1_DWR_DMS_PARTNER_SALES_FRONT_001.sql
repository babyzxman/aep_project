/*#######################################################################
#
#  PROJECT         :  DTAC - AEP
#  PROCESS NAME    :  DWR_DMS_PARTNER_SALES_FRONT.SQL
#  TEAM            :  BI
#  --------------------------------------------------------------------
#  PURPOSE         :  SQL SCRIPT TO LOAD T3 TO MAINTAIN DAILY MASTER PRODUCT (DMS)
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTDVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTDVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTDVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTDVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  CHANGE HISTORY:
#  VERSION   CHANGED BY            DATE            DESCRIPTIONS
#  ---------------------------------------------------------------------
#  1.0		NATTAWUT K.	           20-08-2020	   INITIAL VERSION

########################################################################*/


/* -------------------------------------------------------------
 --TRUNCATE => DWR_DMS_PARTNER_SALES_FRONT_DMS
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_DMS_PARTNER_SALES_FRONT_DMS
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
SALES_FRONT_ID
,SALES_FRONT_CODE
,SALES_FRONT_FNAME
,SALES_FRONT_LNAME
,SIM_R
,PARENT_PARTNR_ID
,PHONE_NUM
,STATUS
,START_DT
,CLOSE_DATE
,USER_LAN
,SALES_ID
,DEBRDNG_TYPE
,DEBRDNG_DATE
,DEBRDNG_REASON
,CREATED_BY
,CREATED_DATE
,MODIFIED_BY
,MODIFIED_DATE
,FILE_NAME
,FILE_DATE
,BUSINESS_DATE
--,EXECUTION_ID
--,PROCESS_NAME
--,DW_LAST_UPDATE_TIME
)
select SF.SALES_FRONT_ID
,SF.SALES_FRONT_CODE
,SF.SALES_FRONT_FNAME
,SF.SALES_FRONT_LNAME
,SF.SIM_R
,SF.PARENT_PARTNR_ID
,SF.PHONE_NUM
,SF.STATUS
,SF.START_DT
,SF.CLOSE_DATE
,SF.USER_LAN
,SF.SALES_ID
,SF.DEBRDNG_TYPE
,SF.DEBRDNG_DATE
,SF.DEBRDNG_REASON
,SF.CREATED_BY
,SF.CREATED_DATE
,SF.MODIFIED_BY
,SF.MODIFIED_DATE
,SF.FILE_NAME
,SF.FILE_DATE
,'${DATE_DATE}'::DATE AS BUSINESS_DATE
--,${EXECUTION_ID} AS EXECUTION_ID
--,'TEST' AS PROCESS_NAME
--,NULL AS DW_LAST_UPDATE_TIME

FROM ${DB_ODS}.DIM_DMS_PARTNER_SALES_FRONT AS SF
WHERE FILE_DATE = '${DATE_ID}'::date;

