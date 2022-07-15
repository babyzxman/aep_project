/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_BLACKLIST_AISTRUE_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_BLACKLIST_AISTRUE
#  Team            :  BI
#  Developer       :  Apipa K.
#  SA              :  Apipa K.
#  Description     :  Blacklist sharing
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTDVTA.BLACKLIST_AISTRUE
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
#  1.0       Apipa K.        2022-05-25         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */ 


/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_BLACKLIST
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_BLACKLIST ON COMMIT PRESERVE ROWS AS 
SELECT 
 ID_NUMBER
,TRUE_BLACKLIST_FLG
,TRUE_LASTEST_INQUIRY
,AIS_BLACKLIST_FLG
,AIS_LASTEST_INQUIRY
,LAST_UPDATE_DTTM
FROM (
SELECT   THAIID AS ID_NUMBER
       , MAX(CASE   WHEN    UPPER(ENDPOINT) LIKE '%TRUE%'  AND RESULT =  1 THEN 'Y' ELSE 'N' END) AS TRUE_BLACKLIST_FLG
	   , MAX(CASE   WHEN    UPPER(ENDPOINT) LIKE '%TRUE%'  THEN TO_TIMESTAMP(RESPDTTM,'YYYY-MM-DD HH:MI:SS.MS') END) AS TRUE_LASTEST_INQUIRY
       , MAX(CASE   WHEN    UPPER(ENDPOINT) LIKE '%AIS%'   AND RESULT =  1 THEN 'Y' ELSE 'N' END) AS AIS_BLACKLIST_FLG
	   , MAX(CASE   WHEN    UPPER(ENDPOINT) LIKE '%AIS%'   THEN TO_TIMESTAMP(RESPDTTM,'YYYY-MM-DD HH:MI:SS.MS') END) AS AIS_LASTEST_INQUIRY
       , MAX(TO_TIMESTAMP(RESPDTTM,'YYYY-MM-DD HH:MI:SS.MS')) AS    LAST_UPDATE_DTTM
FROM 
(		SELECT *,
		 ROW_NUMBER() OVER (PARTITION BY THAIID ,
									CASE WHEN UPPER(ENDPOINT) LIKE '%TRUE%' THEN 'TRUE' 
										 WHEN UPPER(ENDPOINT) LIKE '%AIS%'  THEN 'AIS' 
									END
							   ORDER BY FILE_DATE DESC ,TO_TIMESTAMP(RESPDTTM,'YYYY-MM-DD HH:MI:SS.MS') DESC,RESULT DESC
							  ) ROW_NUM
		FROM ${DB_ODS}.DWO_BLACKLIST_LOG
		WHERE  UPPER(FILE_NAME)  LIKE '%INTERNAL%' 
		AND  FILE_DATE = DATE '${DATE_DATE}'
		AND  STATUS <> -1	
)TMP WHERE  ROW_NUM=1
GROUP BY THAIID
)BL;


/* -------------------------------------------------------------
 --Insert/Update => BLACKLIST_AISTRUE
----------------------------------------------------------------*/
DELETE FROM ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 ID_NUMBER
,TRUE_BLACKLIST_FLG
,TRUE_LASTEST_INQUIRY
,AIS_BLACKLIST_FLG
,AIS_LASTEST_INQUIRY
,LAST_UPDATE_DTTM
,BUSINESS_DATE
,PROCESS_NAME
,EXECUTION_ID
,DW_LAST_UPDATE_TIME
)
SELECT 
 ID_NUMBER
,TRUE_BLACKLIST_FLG
,TRUE_LASTEST_INQUIRY
,AIS_BLACKLIST_FLG
,AIS_LASTEST_INQUIRY
,LAST_UPDATE_DTTM
,DATE '${DATE_DATE}' AS BUSINESS_DATE
,'${PROCESS_NAME}' 	 AS PROCESS_NAME
,${EXECUTION_ID}  	 AS EXECUTION_ID
,CURRENT_TIMESTAMP   AS DW_LAST_UPDATE_TIME
FROM TEMP_BLACKLIST TMP;