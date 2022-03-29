/*#######################################################################
#  Script               :  Transform_OLAP_VUSAGE_VUSAGE_USG_A_DATA_USAGE_DAILY_001.sql
#  Project              :  DTAC - AEP
#  Process name    	:  VUSAGE_USG_A_DATA_USAGE_DAILY.sql 
#  Team                 :  BI
#  Developer        	:  Thanyalak S.
#  SA                   :  Ugrite Hita
#  Description       	:  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose             	:  SQL Script to load T3 
#  Target Table     	:  DTPHTC.USG_A_DATA_USAGE_DAILY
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
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Thanyalak S.            2020-09-22         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/*step 4. Insert data about country information into temp table.*/
DROP TABLE IF EXISTS DTPVTT.TMP_DIM_CBS_TB_COUNTRYDEF_TMP1_DTA;

CREATE TABLE IF NOT EXISTS DTPVTT.TMP_DIM_CBS_TB_COUNTRYDEF_TMP1_DTA(
	COUNTRYCODE INTEGER,
	NAME_LANG1 VARCHAR(100),
	NAME_LANG2 VARCHAR(100),
	NAME_LANG3 VARCHAR(100),
	COUNTRYCODE_var VARCHAR(100));

INSERT INTO DTPVTT.TMP_DIM_CBS_TB_COUNTRYDEF_TMP1_DTA (
	COUNTRYCODE,
	NAME_LANG1,
	NAME_LANG2,
	NAME_LANG3,
	COUNTRYCODE_var)
Select
	COUNTRYCODE,
	NAME_LANG1,
	NAME_LANG2,
	NAME_LANG3,
	cast(COUNTRYCODE AS varchar(100)) AS COUNTRYCODE_var
From DTPVTO.DIM_CBS_TB_COUNTRYDEF
Where file_date = CURRENT_DATE() - 2 ;

/*step 5. Insert data about country information into temp table.*/
DROP TABLE IF EXISTS DTPVTT.DWR_DIM_USG_SVC_TYPE_TMP1_DTA;

CREATE TABLE DTPVTT.DWR_DIM_USG_SVC_TYPE_TMP1_DTA(
	USG_SRVC_PROD_ID VARCHAR(50),
	CALL_NATION VARCHAR(50),
	USG_SRVC_PROD_NM VARCHAR(200),
	CALL_TYPE_CAT VARCHAR(200),
	CALL_TYPE_GRP VARCHAR(200),
	CALL_TYPE_SUB_GRP VARCHAR(200),
	DATA_CHRG_METH VARCHAR(200),
	ACTIVE_FLAG VARCHAR(2)
);

INSERT INTO DTPVTT.DWR_DIM_USG_SVC_TYPE_TMP1_DTA (
	USG_SRVC_PROD_ID,
	CALL_NATION,
	USG_SRVC_PROD_NM,
	CALL_TYPE_CAT,
	CALL_TYPE_GRP,
	CALL_TYPE_SUB_GRP,
	DATA_CHRG_METH,
	ACTIVE_FLAG
	)
Select
	USG_SRVC_PROD_ID,
	CALL_NATION,
	USG_SRVC_PROD_NM,
	CALL_TYPE_CAT,
	CALL_TYPE_GRP,
	CALL_TYPE_SUB_GRP,
	DATA_CHRG_METH,
	ACTIVE_FLAG
From DTPVTB.DWR_DIM_USG_SVC_TYPE
Where ACTIVE_FLAG = 'Y' ;
