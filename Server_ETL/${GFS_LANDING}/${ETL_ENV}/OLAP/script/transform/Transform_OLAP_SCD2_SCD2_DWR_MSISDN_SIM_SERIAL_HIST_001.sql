/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_MSISDN_SIM_SERIAL_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_MSISDN_SIM_SERIAL_HIST.sql
#  Team            :  BI
#  Developer       :  SASIPIN S.
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script 
#  Target Table    :  DTPVTB.DWR_MSISDN_SIM_SERIAL_HIST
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
#  1.0       sasipin s.         2021-05-17       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

---------FIND NEW AND CHANGED RECORDS 
CREATE LOCAL TEMPORARY TABLE RD_TELP ON COMMIT PRESERVE ROWS AS
SELECT ODS.TELP_NUMB AS MSISDN
      ,ODS.CARD_NUMB AS SIM_SERIAL_NUM
      ,CASE WHEN HIST.MSISDN IS NULL THEN ODS.CRTD_DTTM
            ELSE ODS.LAST_CHNG_DTTM END AS RCRD_STRT_DT
      ,ODS.FILE_NAME 
      ,ODS.FILE_DATE 
FROM  ${DB_ODS}.DWO_CCB_RD_TELP AS ODS
LEFT  JOIN (SELECT MSISDN FROM ${DB_BASE}.DWR_MSISDN_SIM_SERIAL_HIST WHERE RCRD_END_DT::DATE = '9999-12-31') AS HIST    -------find new
ON    ODS.TELP_NUMB = HIST.MSISDN

LEFT  JOIN (SELECT MSISDN, SIM_SERIAL_NUM FROM ${DB_BASE}.DWR_MSISDN_SIM_SERIAL_HIST WHERE RCRD_END_DT::DATE = '9999-12-31') AS PREV   -------find change
ON    ODS.TELP_NUMB = PREV.MSISDN

WHERE ODS.FILE_DATE = '${DATE_DATE}'::DATE
AND   (HIST.MSISDN IS NULL 
       OR COALESCE(ODS.CARD_NUMB,'x') <> COALESCE(PREV.SIM_SERIAL_NUM,'x'))
GROUP BY 1,2,3,4,5; 

------insert/ update --> DTPVTT.DWR_MSISDN_SIM_SERIAL_HIST_SCD2 -------
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
	 MSISDN
	,SIM_SERIAL_NUM
	,FILE_NAME 
	,FILE_DATE
	,RCRD_STRT_DT
) 
SELECT DISTINCT
         MSISDN
        ,SIM_SERIAL_NUM
        ,FILE_NAME
        ,FILE_DATE
        ,RCRD_STRT_DT
FROM RD_TELP;
	
