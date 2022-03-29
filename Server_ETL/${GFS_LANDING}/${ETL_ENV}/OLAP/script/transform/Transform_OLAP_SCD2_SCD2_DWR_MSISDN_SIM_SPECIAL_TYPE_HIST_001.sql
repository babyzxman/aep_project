/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_MSISDN_SIM_SPECIAL_TYPE_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_MSISDN_SIM_SPECIAL_TYPE_HIST.sql
#  Team            :  BI
#  Developer       :  SASIPIN S.
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script 
#  Target Table    :  DTPVTB.DWR_MSISDN_SIM_SPECIAL_TYPE_HIST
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
#  1.0       sasipin s.         2020-11-16       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
 /*---------------------------------------------------------------
---------------------PROCESS MAIN OF USER_HIST-------------------
---------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_ODS ON COMMIT PRESERVE ROWS AS
SELECT	TRIM(TELP_NUMB) as TELP_NUMB
	,coalesce(SPCL_TYPE,'') as SPCL_TYPE
	,CRTD_DTTM
	,LAST_CHNG_DTTM
	,BLPD_CODE
	,LIVE_FLAG
	,FILE_NAME
	,FILE_DATE
FROM	${DB_ODS}.DWO_CCB_RD_TELP
WHERE	FILE_DATE = '${DATE_DATE}'::DATE
AND	BLPD_CODE = '02' AND LIVE_FLAG <> 'X';
/*-------------------------------------------------------------*/
 
CREATE LOCAL TEMPORARY TABLE TEMP_PREV ON COMMIT PRESERVE ROWS AS
SELECT  MSISDN
       ,coalesce(SPCL_TYPE_CD,'') as SPCL_TYPE_CD
FROM   ${DB_BASE}.DWR_MSISDN_SIM_SPECIAL_TYPE_HIST
WHERE  RCRD_END_DT = '9999-12-31 23:59:59';
/*-------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_MAIN ON COMMIT PRESERVE ROWS AS
SELECT ODS.TELP_NUMB as MSISDN
      ,ODS.SPCL_TYPE as SPCL_TYPE_CD
      ,CASE WHEN PREV.MSISDN IS NULL  THEN ODS.CRTD_DTTM
            ELSE ODS.LAST_CHNG_DTTM
            END AS RCRD_STRT_DT
      ,ODS.FILE_NAME
      ,ODS.FILE_DATE
FROM TEMP_ODS  AS ODS

LEFT JOIN TEMP_PREV AS PREV
ON    ODS.TELP_NUMB = PREV.MSISDN

WHERE ( PREV.MSISDN IS NULL  OR (PREV.SPCL_TYPE_CD <> ODS.SPCL_TYPE) );
/*---------------------------------------------------------------
------insert/ update --> DTPVTT.DWR_MSISDN_SIM_SPECIAL_TYPE_HIST_SCD2 -------
---------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
	MSISDN
	,SPCL_TYPE_CD
	,FILE_NAME 
	,FILE_DATE
	,RCRD_STRT_DT
) 
SELECT 
        MSISDN
        ,SPCL_TYPE_CD
        ,FILE_NAME
        ,FILE_DATE
        ,RCRD_STRT_DT
FROM TEMP_MAIN
group by 1,2,3,4,5;
	
