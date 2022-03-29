/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_DWR_CCB_STATUS_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CCB_STATUS_HIST.sql
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  Piyawan Chanchotiyan
#  Description     :  
#  ---------------------------------------------------------------------
#  Purpose         :  SQL Script 
#  Target Table    :  DTPVTB.DWR_CCB_STATUS_HIST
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
#  1.0        Sasipin S.        2020-08-24       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_DWR_CCB_STATUS_HIST
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_DWR_CCB_STATUS_HIST ON COMMIT PRESERVE ROWS AS 
SELECT SPCN.SBSCRPN_ID      
      ,SPCN.SUBR_STTS AS SBSCRPN_STAT_CD
      ,CASE WHEN SPCN.SUBR_STTS ='A' THEN 'Active'
            WHEN SPCN.SUBR_STTS ='S' THEN 'Suspend'
            WHEN SPCN.SUBR_STTS ='O' THEN 'Switch Off'     
            WHEN SPCN.SUBR_STTS ='C' THEN 'Close'  
       END AS SBSCRPN_STAT_NM
      ,SPCN.file_name AS file_name
      ,SPCN.file_date AS file_date
      ,CASE WHEN  CAST(SWON_DTTM AS DATE) = FILE_DATE THEN SWON_DTTM
            WHEN  SPCN.SUBR_STTS ='O' THEN SWOF_DTTM
       ELSE SPCN.LAST_CHNG_DTTM END AS RCRD_STRT_DT

FROM ${DB_ODS}.DWO_CCB_CS_SUBR_PCN SPCN
WHERE SPCN.FILE_DATE = '${DATE_DATE}'::DATE ;

/* -------------------------------------------------------------
 --Insert => DWR_CCB_STATUS_HIST
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
( 
SBSCRPN_ID
,SBSCRPN_STAT_CD
,SBSCRPN_STAT_NM
,file_name
,file_date
,rcrd_strt_dt
)
SELECT 
SBSCRPN_ID
,SBSCRPN_STAT_CD
,SBSCRPN_STAT_NM
,file_name
,file_date
,rcrd_strt_dt

FROM TEMP_DWR_CCB_STATUS_HIST ;
