/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_SCD2_DWR_PREPAID_EXPIRE_HIST_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTB.DWR_PREPAID_EXPIRE_HIST
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  ${DB_ODS}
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
CREATE TABLE TEMP > DWR_PREPAID_EXPIRE_HIST_TEMP
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE DWR_PREPAID_EXPIRE_DT_HIST_TEMP ON COMMIT PRESERVE ROWS AS
SELECT 
	ACC_DYN.ACCOUNTKEY
	,ACC_DYN.APPLYTIME
	,ACC_DYN.DISABLEENDDATE 	AS SBSCRPN_IN_SE_DT
	,ACC_DYN.ACTIVESTOP 		AS SBSCRPN_IN_CE_DT
	,ACC_DYN.EXPIRETIME
	,ACC_DYN.FILE_NAME		 AS FILE_NAME
FROM ${DB_ODS}.DIM_CBS_CBE_ACCOUNT_DYN ACC_DYN
INNER JOIN ${DB_ODS}.DWO_CBS_ACCOUNT ACC
        ON ACC_DYN.ACCOUNTKEY = ACC.ACCOUNTKEY
        AND ('${DATE_DATE}||23:59:59' >= ACC.APPLYTIME  AND '${DATE_DATE}||00:00:00' < ACC.EXPIRETIME)
        AND ACC.expiretime = '2037-01-01||00:00:00'
        AND ACC.FILE_DATE = '${NEXT_DATE_DATE}'::DATE 
WHERE  '${DATE_DATE}||23:59:59' >= ACC_DYN.APPLYTIME AND '${DATE_DATE}||00:00:00' < ACC_DYN.EXPIRETIME
AND ACC_DYN.FILE_DATE = '${NEXT_DATE_DATE}'::DATE ;


/* -------------------------------------------------------------
 --CREATE TABLE TEMP > DWR_PREPAID_EXPIRE_HIST_TEMP_2
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE DWR_PREPAID_EXPIRE_DT_HIST_TEMP_2 ON COMMIT PRESERVE ROWS AS
SELECT
	NUMS.SERVICENUMBER	 	AS SUBR_NUMB
	,T1.APPLYTIME
	,T1.SBSCRPN_IN_SE_DT
	,T1.SBSCRPN_IN_CE_DT
	,T1.EXPIRETIME
	,T1.FILE_NAME
	,'${NEXT_DATE_DATE}'::DATE 	AS file_date
   	,'${DATE_DATE}'::DATE 		AS rcrd_strt_dt
FROM DWR_PREPAID_EXPIRE_DT_HIST_TEMP T1 
INNER JOIN ${DB_ODS}.DWO_CBS_BMP_CBE_SUBSCR SUB
	ON T1.ACCOUNTKEY = SUB.USERMAINACCT
	AND ('${DATE_DATE}||23:59:59' >= SUB.APPLYTIME AND '${DATE_DATE}||00:00:00' < SUB.EXPIRETIME)
	AND SUB.USERTYPE = 0
	AND SUB.FILE_DATE = '${NEXT_DATE_DATE}'::DATE
INNER JOIN ${DB_ODS}.DIM_CBS_NUMSERVICE NUMS
    	ON SUB.SUBSCRIBERKEY = NUMS.SUBSCRIBERKEY
    	AND ('${DATE_DATE}||23:59:59' >= NUMS.APPLYTIME  AND '${DATE_DATE}||00:00:00' < NUMS.EXPIRETIME)
    	AND NUMS.FILE_DATE = '${NEXT_DATE_DATE}'::DATE ;

/* -------------------------------------------------------------
 --CREATE TABLE TEMP > DWR_PREPAID_EXPIRE_HIST_TEMP_3
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE DWR_PREPAID_EXPIRE_DT_HIST_TEMP_3 ON COMMIT PRESERVE ROWS AS
SELECT
	T2.*
	,ROW_NUMBER () OVER(PARTITION BY T2.SUBR_NUMB ORDER BY T2.APPLYTIME desc, T2.SBSCRPN_IN_SE_DT DESC, T2.SBSCRPN_IN_CE_DT desc , EXPIRETIME DESC ) AS R_NUM
FROM DWR_PREPAID_EXPIRE_DT_HIST_TEMP_2 T2;


/* -------------------------------------------------------------
 --Insert/Update => DWR_PREPAID_EXPIRE_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
	SUBR_NUMB
	,ACCS_METH_EXP_START_DTTM
	,SBSCRPN_IN_SE_DT
	,SBSCRPN_IN_CE_DT
	,ACCS_METH_EXP_END_DTTM
	,file_name
	,file_date
	,rcrd_strt_dt
)
SELECT
	SUBR_NUMB
	,APPLYTIME
	,SBSCRPN_IN_SE_DT
	,SBSCRPN_IN_CE_DT
	,EXPIRETIME
	,file_name
	,file_date
	,rcrd_strt_dt
FROM DWR_PREPAID_EXPIRE_DT_HIST_TEMP_3
WHERE R_NUM = 1 ;


