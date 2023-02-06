
/* #######################################################################
#  Script Name   :  Transform_OLAP_SCD2_SCD2_DWR_DEF_DIGITAL_PRODUCT_KPI.sql
#  Project       :  DTAC - AEP
#  Area          :  SCD2
#  Process Name  :  SCD2_DWR_DEF_DIGITAL_PRODUCT_KPI
#  Team          :  N/A
#  Developer     : Nathawoot K  
#  SA            :  
#  Description   :
#  ---------------------------------------------------------------------
#  Purpose       :  N/A
#  Target Table  :  DTDVTB.DWR_BRM_SERVICE_HIST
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
#  1.0      Nathawoot K.      2022-06-30         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */

SELECT CASE WHEN COUNT(*) > 0  THEN THROW_ERROR('=> Please check data on DTPVTO.DIM_DEF_DIGITAL_PRODUCT_KPI table as of ['||'${DATE_DATE}'||'],It is duplicate.') END
FROM
(
select  PERIOD||PRODUCT||KPI_TARGET_NAME,count(*)
from ${DB_ODS}.DIM_DEF_DIGITAL_PRODUCT_KPI 
where FILE_DATE = date'${DATE_DATE}'
group by 1
HAVING count(PERIOD||PRODUCT||KPI_TARGET_NAME) > 1
) a ;


DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_DWR_DEF_DIGITAL_PRODUCT_KPI_HIST;

CREATE TABLE ${DB_STAGE}.TEMP_DWR_DEF_DIGITAL_PRODUCT_KPI_HIST AS 
SELECT PERIOD,PRODUCT,KPI_TARGET_NAME
FROM ${DB_BASE}.DWR_DEF_DIGITAL_PRODUCT_KPI_HIST
WHERE FILE_DATE BETWEEN RCRD_STRT_DT::date and RCRD_END_DT::date;

DROP TABLE IF EXISTS  ${DB_STAGE}.DWR_DEF_DIGITAL_PRODUCT_KPI_HIST_1;

CREATE TABLE ${DB_STAGE}.DWR_DEF_DIGITAL_PRODUCT_KPI_HIST_1 AS
SELECT A.PERIOD,A.PRODUCT,A.KPI_TARGET_NAME
FROM ${DB_BASE}.DWR_DEF_DIGITAL_PRODUCT_KPI_HIST A
INNER JOIN ${DB_ODS}.DIM_DEF_DIGITAL_PRODUCT_KPI B
ON A.PERIOD =B.PERIOD
AND A.PRODUCT =B.PRODUCT
AND A.KPI_TARGET_NAME =B.KPI_TARGET_NAME
AND B.FILE_DATE =DATE'${DATE_DATE}'
WHERE A.RCRD_END_DT = '9999-12-31 23:59:59';

DELETE FROM ${DB_STAGE}.TEMP_DWR_DEF_DIGITAL_PRODUCT_KPI_HIST 
WHERE EXISTS (SELECT * FROM ${DB_STAGE}.DWR_DEF_DIGITAL_PRODUCT_KPI_HIST_1 B 
              WHERE ${DB_STAGE}.TEMP_DWR_DEF_DIGITAL_PRODUCT_KPI_HIST.PERIOD =B.PERIOD
              AND ${DB_STAGE}.TEMP_DWR_DEF_DIGITAL_PRODUCT_KPI_HIST.PRODUCT =B.PRODUCT
               AND ${DB_STAGE}.TEMP_DWR_DEF_DIGITAL_PRODUCT_KPI_HIST.KPI_TARGET_NAME =B.KPI_TARGET_NAME
               );
              
UPDATE ${DB_BASE}.DWR_DEF_DIGITAL_PRODUCT_KPI_HIST A
SET RCRD_END_DT = CAST('${DATE_DATE}' AS TIMESTAMP)- (INTERVAL '1 SECOND')
FROM ${DB_STAGE}.TEMP_DWR_DEF_DIGITAL_PRODUCT_KPI_HIST B
WHERE A.PERIOD =B.PERIOD
AND A.PRODUCT =B.PRODUCT
AND A.KPI_TARGET_NAME =B.KPI_TARGET_NAME ;

/* -------------------------------------------------------------
--Insert/Update => DWR_BRM_SERVICE_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    PERIOD
	,PRODUCT
	,KPI_TARGET_NAME
	,KPI_TARGET_VALUE
	,FILE_NAME
	,FILE_DATE
    ,RCRD_STRT_DT
)
SELECT
     PERIOD
	,PRODUCT
	,KPI_TARGET_NAME
	,KPI_TARGET_VALUE   
	,FILE_NAME
	,FILE_DATE
    ,'${DATE_DATE}'::DATE AS RCRD_STRT_DT
FROM ${DB_ODS}.DIM_DEF_DIGITAL_PRODUCT_KPI
WHERE FILE_DATE = DATE'${DATE_DATE}';