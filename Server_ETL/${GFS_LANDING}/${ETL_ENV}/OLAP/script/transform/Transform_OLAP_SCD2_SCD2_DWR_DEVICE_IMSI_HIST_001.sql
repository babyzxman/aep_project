/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_SCD2_DWR_DEVICE_IMSI_HIST_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTB.DWR_DEVICE_IMSI_HIST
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
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0  	 Krailas s.            28-08-2020    Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --DTPVTT.TEMP_DWO_DNA_DEVICE_PROFILE
----------------------------------------------------------------*/
DROP TABLE IF EXISTS DTPVTT.TEMP_DWO_DNA_DEVICE_PROFILE;
CREATE TABLE DTPVTT.TEMP_DWO_DNA_DEVICE_PROFILE AS
SELECT 
	IMSI
	,IMEI
	,DTPVTB.secureaccess('AlphaNumeric',IMEI) AS IMEI_NUMBER
	,FILE_NAME 
	,FILE_DATE
FROM ${DB_ODS}.DWO_DNA_DEVICE_PROFILE
WHERE FILE_DATE = '${DATE_DATE}'::DATE;

/* -------------------------------------------------------------
 --Clear Space 
----------------------------------------------------------------*/
SELECT RELEASE_JVM_MEMORY(); 


/* -------------------------------------------------------------
 --DTPVTT.TEMP_DWR_DEVICE_IMSI_HIST
----------------------------------------------------------------*/
DROP TABLE IF EXISTS DTPVTT.TEMP_DWR_DEVICE_IMSI_HIST ;
CREATE TABLE DTPVTT.TEMP_DWR_DEVICE_IMSI_HIST AS
SELECT 
	SRC.IMSI AS IMSI_NUM,
    	SRC.IMEI AS IMEI_NUM,
	substr(SRC.IMEI_NUMBER,1,8) AS IMEI_RNG,
    	SRC.FILE_NAME AS FILE_NAME,
    	SRC.FILE_DATE,
    	'${DATE_DATE} 00:00:00'::TIMESTAMP AS RCRD_STRT_DT ,
	ROW_NUMBER() OVER (PARTITION BY SRC.IMSI ORDER BY SRC.FILE_DATE DESC) as ROW_N

FROM  DTPVTT.TEMP_DWO_DNA_DEVICE_PROFILE AS SRC
INNER JOIN ${DB_BASE}.DWR_CCB_CS_SUBR_IMSI AS CSSRII
ON   SRC.IMSI = CSSRII.IMSI_NUMB

LEFT OUTER JOIN ${DB_BASE}.DWR_DEVICE_IMSI_HIST AS IIIIHT
ON   SRC.IMSI = IIIIHT.IMSI_NUM
AND  IIIIHT.RCRD_END_DT::date = '9999-12-31'

WHERE SRC.FILE_DATE = '${DATE_DATE}'::DATE
AND  SUBSTR(SRC.IMEI_NUMBER,1,14) <> SUBSTR(COALESCE(DTPVTB.secureaccess('AlphaNumeric',IIIIHT.IMEI_NUM),''),1,14)
;

/* -------------------------------------------------------------
 --Insert/Update => DWR_DEVICE_IMSI_HIST
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}  (
        IMSI_NUM
        ,IMEI_NUM
        ,IMEI_RNG
        ,FILE_NAME
        ,FILE_DATE
        ,RCRD_STRT_DT
)
SELECT 
	IMSI_NUM,
	IMEI_NUM,
	IMEI_RNG,
	FILE_NAME,
	FILE_DATE,
	RCRD_STRT_DT
FROM DTPVTT.TEMP_DWR_DEVICE_IMSI_HIST
WHERE ROW_N = 1;


/* -------------------------------------------------------------
 --Clear Space
----------------------------------------------------------------*/
SELECT RELEASE_JVM_MEMORY();
DROP TABLE IF EXISTS DTPVTT.TEMP_DWO_DNA_DEVICE_PROFILE;
DROP TABLE IF EXISTS DTPVTT.TEMP_DWR_DEVICE_IMSI_HIST;






