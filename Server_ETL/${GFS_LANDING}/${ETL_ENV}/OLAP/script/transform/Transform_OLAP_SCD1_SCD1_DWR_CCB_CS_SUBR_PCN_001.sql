/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_SUBR_PCN_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain daily master Sale Profile
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTDVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTDVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTDVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTDVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0  Sasipin  s.           	 21-08-2020    Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_CCB_CS_SUBR_PCN
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_SUBR_PCN 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	SBSCRPN_ID
	, CUST_NUMB
	, SUBR_NUMB
	, BLPD_CODE
	, SUBR_TYPE
	, TELP_TYPE
	, TITL
	, FRST_NAME
	, LAST_NAME
	, SUBR_STTS
	, FRST_PKGP_CODE
	, PKGP_STRT_DATE
	, NEW_PPTY_CODE
	, DPST_TXTP_CODE
	, CONX_TXTP_CODE
	, TELP_ALLC_TYPE
	, HRDW_NUMB
	, CARD_NUMB
	, SMS_LANG
	, DEAL_NUMB
	, SLMN_CODE
	, AGMT_CHCK_FLAG
	, AGMT_CHCK_DATE
	, SWON_DTTM
	, SWON_BY
	, SWON_RESN_CODE
	, SWON_AREA_CODE
	, SWOF_DTTM
	, SWOF_BY
	, SWOF_RESN_CODE
	, RCNX_RESN_CODE
	, LEAS_CODE
	, LEAS_STRT_DATE
	, LEAS_EXPR_DATE
	, LEAS_ACEX_DATE
	, PSWD_FLAG
	, PSWD
	, MEMB_ID
	, REMK
	, RCNX_PAID_FLAG
	, STOP_BILL_FLAG
	, RFND_DTTM
	, OLD_CUST_NUMB
	, OLD_SUBR_NUMB
	, NEW_CUST_NUMB
	, NEW_SUBR_NUMB
	, LAST_CHNG_DTTM
	, LAST_CHNG_BY
	, ID_TYPE
	, ID_NUMB
	, GNDR
	, OCCP_CODE
	, MARL_STTS
	, SALR_LEVL
	, EDUC_LEVL
	, EMAL_ADDR
	, IVR_LANG
	, USSD_LANG
	, FROM_OPTR_CODE
	, MNPI_STTS
	, MNPO_STTS
	, CHWR_CONT_AOU
	, CC_LANG
	, ORGN_SWON_DTTM
	, LOAD_DATE
	, FILE_NAME
	, FILE_DATE
	, BUSINESS_DATE
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT 	
	ODS.SBSCRPN_ID
	, ODS.CUST_NUMB
	, ODS.SUBR_NUMB
	, ODS.BLPD_CODE
	, ODS.SUBR_TYPE
	, ODS.TELP_TYPE
	, ODS.TITL
	, ODS.FRST_NAME
	, ODS.LAST_NAME
	, ODS.SUBR_STTS
	, ODS.FRST_PKGP_CODE
	, ODS.PKGP_STRT_DATE
	, ODS.NEW_PPTY_CODE
	, ODS.DPST_TXTP_CODE
	, ODS.CONX_TXTP_CODE
	, ODS.TELP_ALLC_TYPE
	, ODS.HRDW_NUMB
	, ODS.CARD_NUMB
	, ODS.SMS_LANG
	, ODS.DEAL_NUMB
	, ODS.SLMN_CODE
	, ODS.AGMT_CHCK_FLAG
	, ODS.AGMT_CHCK_DATE
	, ODS.SWON_DTTM
	, ODS.SWON_BY
	, ODS.SWON_RESN_CODE
	, ODS.SWON_AREA_CODE
	, ODS.SWOF_DTTM
	, ODS.SWOF_BY
	, ODS.SWOF_RESN_CODE
	, ODS.RCNX_RESN_CODE
	, ODS.LEAS_CODE
	, ODS.LEAS_STRT_DATE
	, ODS.LEAS_EXPR_DATE
	, ODS.LEAS_ACEX_DATE
	, ODS.PSWD_FLAG
	, ODS.PSWD
	, ODS.MEMB_ID
	, ODS.REMK
	, ODS.RCNX_PAID_FLAG
	, ODS.STOP_BILL_FLAG
	, ODS.RFND_DTTM
	, ODS.OLD_CUST_NUMB
	, ODS.OLD_SUBR_NUMB
	, ODS.NEW_CUST_NUMB
	, ODS.NEW_SUBR_NUMB
	, ODS.LAST_CHNG_DTTM
	, ODS.LAST_CHNG_BY
	, ODS.ID_TYPE
	, ODS.ID_NUMB
	, ODS.GNDR
	, ODS.OCCP_CODE
	, ODS.MARL_STTS
	, ODS.SALR_LEVL
	, ODS.EDUC_LEVL
	, ODS.EMAL_ADDR
	, ODS.IVR_LANG
	, ODS.USSD_LANG
	, ODS.FROM_OPTR_CODE
	, ODS.MNPI_STTS
	, ODS.MNPO_STTS
	, ODS.CHWR_CONT_AOU
	, ODS.CC_LANG
	, CASE 	WHEN TRG.ORGN_SWON_DTTM IS NULL THEN ODS.SWON_DTTM
		ELSE TRG.ORGN_SWON_DTTM END AS ORGN_SWON_DTTM
	, ODS.LOAD_DATE
	, ODS.FILE_NAME
	, ODS.FILE_DATE
	, '${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DWO_CCB_CS_SUBR_PCN		as ODS
LEFT JOIN DTPVTB.DWR_CCB_CS_SUBR_PCN	 	as TRG
	ON ODS.CUST_NUMB = TRG.CUST_NUMB 
	AND ODS.SUBR_NUMB = TRG.SUBR_NUMB
WHERE ODS.FILE_DATE = '${DATE_DATE}'::DATE;





































