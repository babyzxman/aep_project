/*******************************************************************************
  Script     : Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_CORP_MAST_001.sql
  Developer  : SASIPIN S.
  Create date: 25-AUG-2020
  Description:
*******************************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_CCB_CS_CORP_MAST 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_CORP_MAST 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
       GRUP_CODE,
	GRUP_NAME,
	BLDY,
	CATG_CODE,
	DVRT_CODE,
	AMPS_ARRR_PLAN,
	PCN_ARRR_PLAN,
	SNGL_ARRR_PLAN,
	IEC_ARRR_PLAN,
	SUBR_DETL_FLAG,
	SLMN_CODE,
	CCSV_CODE,
	SGMT_CODE,
	CSTP_CODE,
	BNTP_CODE,
	CNCT_PERS,
	OFFC_TELP_NUMB,
	REMK,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	SBBN_CODE,
	VPN_FLAG,
	CDR_GRUP_FLAG,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
       GRUP_CODE,
	GRUP_NAME,
	BLDY,
	CATG_CODE,
	DVRT_CODE,
	AMPS_ARRR_PLAN,
	PCN_ARRR_PLAN,
	SNGL_ARRR_PLAN,
	IEC_ARRR_PLAN,
	SUBR_DETL_FLAG,
	SLMN_CODE,
	CCSV_CODE,
	SGMT_CODE,
	CSTP_CODE,
	BNTP_CODE,
	CNCT_PERS,
	OFFC_TELP_NUMB,
	REMK,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	SBBN_CODE,
	VPN_FLAG,
	CDR_GRUP_FLAG,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CCB_CS_CORP_MAST 
WHERE FILE_DATE = '${DATE_DATE}'::date ;




