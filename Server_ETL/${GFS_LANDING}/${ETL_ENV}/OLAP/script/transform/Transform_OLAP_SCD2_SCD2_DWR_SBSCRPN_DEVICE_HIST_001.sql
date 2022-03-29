/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_SCD2_DWR_SBSCRPN_DEVICE_HIST_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  ${DB_BASE}.DWR_SBSCRPN_DEVICE_HIST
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
 CREATE TABLE TEMP > DWR_SBSCRPN_DEVICE_HIST_TEMP
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE DWR_SBSCRPN_DEVICE_HIST_TEMP  ON COMMIT PRESERVE ROWS AS
SELECT IISNHT.SBSCRPN_ID 
      	,SRC.IMEI AS IMEI_NUM
	--,substr(SRC.IMEI,1,8) AS IMEI_RNG
	,SRC.FILE_NAME AS FILE_NAME
	,'${DATE_DATE}'::DATE AS FILE_DATE
	,SRC.FILE_DATE::TIMESTAMP AS RCRD_STRT_DT
      	,ROW_NUMBER() OVER (PARTITION BY IISNHT.SBSCRPN_ID ORDER BY IISNHT.STRT_DTTM DESC) ROW_NUM
FROM ${DB_ODS}.DWO_DNA_DEVICE_PROFILE SRC
INNER JOIN ${DB_BASE}.DWR_CCB_CS_SUBR_IMSI IISNHT
        ON SRC.IMSI = IISNHT.IMSI_NUMB
        AND CAST(SRC.FILE_DATE||' '||'23:59:59' AS TIMESTAMP(6)) 
                BETWEEN IISNHT.STRT_DTTM  AND COALESCE(IISNHT.END_DTTM, '9999-12-31 23:59:59')
        AND IISNHT.SCND_SUBR_NUMB IS NULL
LEFT OUTER JOIN   ${DB_BASE}.DWR_SBSCRPN_DEVICE_HIST AS SNIIHT
ON     IISNHT.SBSCRPN_ID = SNIIHT.SBSCRPN_ID
AND    SNIIHT.RCRD_END_DT= '9999-12-31 23:59:59'

WHERE SRC.FILE_DATE = '${DATE_DATE}'::DATE 
and   SUBSTR(SRC.IMEI,1,14) <> SUBSTR(COALESCE(SNIIHT.IMEI_NUM,''),1,14) ;


/* -------------------------------------------------------------
 --Clear memory
----------------------------------------------------------------*/
SELECT RELEASE_JVM_MEMORY();

/* -------------------------------------------------------------
 CREATE TABLE TEMP > DWR_SBSCRPN_DEVICE_HIST_TEMP
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE DWR_SBSCRPN_DEVICE_HIST_TEMP_1  ON COMMIT PRESERVE ROWS AS
SELECT 
	SBSCRPN_ID
	,IMEI_NUM
	,${DB_BASE}.secureaccess('AlphaNumeric',IMEI_NUM) as IMEI_RNG
	,FILE_NAME
	,FILE_DATE
	,RCRD_STRT_DT
FROM DWR_SBSCRPN_DEVICE_HIST_TEMP
WHERE ROW_NUM = 1;

/* -------------------------------------------------------------
 --Insert/Update => DWR_SBSCRPN_DEVICE_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}  (
SBSCRPN_ID 
,IMEI_NUM
,IMEI_RNG
,FILE_NAME
,FILE_DATE
,RCRD_STRT_DT
)

SELECT
SBSCRPN_ID
,IMEI_NUM
,substr(IMEI_RNG,1,8) AS IMEI_RNG
,FILE_NAME
,FILE_DATE
,RCRD_STRT_DT

FROM DWR_SBSCRPN_DEVICE_HIST_TEMP_1
;



/* -------------------------------------------------------------
 --Clear memory
----------------------------------------------------------------*/
SELECT RELEASE_JVM_MEMORY();  




