/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_ACCT_DUNNING_GROUP_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SCD2_DWR_ACCT_DUNNING_GROUP_HIST.sql
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  Piyawan Chanchotiyan
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTB.DWR_ACCT_DUNNING_GROUP_HIST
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
#  1.0        Kanokwan R.        2020-11-03      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 CREATE TABLE TEMP > TEMP_DWR_ACCT_DUNNING_GROUP_HIST_T1
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_DWR_ACCT_DUNNING_GROUP_HIST_T1 ON COMMIT PRESERVE ROWS AS 
SELECT * FROM (
SELECT cast(CA.ACCOUNTCODE as integer)  AS ACCT_ID
      ,GR.DUNNING_GROUP_CODE AS DUNNING_GROUP_CODE
      ,CAST(GR.CREATE_DATE AS DATE) AS ACCT_DUNNING_GROUP_START_DT
      ,GR.CREATE_OPER_ID AS CREATE_BY
      ,'${DATE_DATE} 00:00:00'::TIMESTAMP AS RCRD_STRT_DT
      ,GR.FILE_NAME AS FILE_NAME
      ,GR.FILE_DATE AS FILE_DATE
      ,ROW_NUMBER() over (partition by cast(CA.ACCOUNTCODE as integer) order by GR.ACCT_GRP_ID, GR.COMP_CD ) as CNT
FROM ${DB_ODS}.DIM_CBS_DC_ACCT_GRP_RELATION GR
		
LEFT JOIN ${DB_BASE}.DWR_CBS_ACCOUNT  CA
ON   GR.ACCT_ID     =  CA.ACCOUNTKEY
AND  CA.APPLYTIME   <= GR.CREATE_DATE 
AND  GR.CREATE_DATE <  CA.EXPIRETIME
AND  GR.COMP_CD     =  CA.COMP_CD

WHERE  GR.FILE_DATE ='${NEXT_DATE_DATE}'::DATE
AND (CAST(CA.ACCOUNTCODE AS INTEGER) > 0 and CA.ACCOUNTCODE IS NOT NULL)

GROUP by 1,2,3,4,5,6,7,GR.ACCT_GRP_ID, GR.COMP_CD ) AS MAIN
WHERE CNT = 1  ;


/* -------------------------------------------------------------
 --Insert/Update => DWR_ACCT_DUNNING_GROUP_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
ACCT_ID
,DUNNING_GROUP_CODE
,ACCT_DUNNING_GROUP_START_DT
,CREATE_BY
,FILE_NAME
,FILE_DATE
,RCRD_STRT_DT
)
SELECT ACCT_ID
      ,DUNNING_GROUP_CODE
      ,ACCT_DUNNING_GROUP_START_DT
      ,CREATE_BY
      ,FILE_NAME
      ,FILE_DATE
      ,RCRD_STRT_DT
	  
FROM TEMP_DWR_ACCT_DUNNING_GROUP_HIST_T1 ;
