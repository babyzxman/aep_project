/*******************************************************************************
  Script     : Transform_OLAP_PRM_PRM_D_CCB_CS_CORP_MAST_001.sql
  Developer  : Nut
  Create date: 09-JUL-2020
  Description:
*******************************************************************************/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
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
 FILE_DATE,
 FILE_ID,
 ${EXECUTION_ID} AS EXECUTION_ID
 FROM  ${DB_ODS}.DWO_CCB_CS_CORP_MAST
 WHERE FILE_DATE = '${DATE_DATE}'::DATE;
