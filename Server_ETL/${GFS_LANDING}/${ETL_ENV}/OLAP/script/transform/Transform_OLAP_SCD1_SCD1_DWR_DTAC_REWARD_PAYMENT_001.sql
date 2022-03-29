/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_DTAC_REWARD_PAYMENT.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To To maintain transaction partner person.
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
#  1.0          Puvadee I.                21-00-2020      Initial Version

########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_DTAC_REWARD_PAYMENT_SCD1
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;
/* -------------------------------------------------------------
 --Insert/Update => DWR_DTAC_REWARD_PAYMENT_SCD1
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	CUST_NUMB,
	SUBR_NUMB,
	ACCT_TYPE,
	CUST_TYPE,
	SEGMENT,
	AOU_DAY,
	ARPU,
	ARPU_STRT_DT,
	ARPU_END_DT,
	SEG_START_DT,
	SEG_END_DT,
	VIP_FLAG,
	MNUL_ADD_FLAG,
	REMARK,
	COMP_SHRT_NM,
	PACK_CODE,
	SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)
SELECT 
	CUST_NUMB,
	SUBR_NUMB,
	ACCT_TYPE,
	CUST_TYPE,
	SEGMENT,
	AOU_DAY,
	ARPU,
	ARPU_STRT_DT,
	ARPU_END_DT,
	SEG_START_DT,
	SEG_END_DT,
	VIP_FLAG,
	MNUL_ADD_FLAG,
	REMARK,
	COMP_SHRT_NM,
	PACK_CODE,
	SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
 FROM ${DB_ODS}.DWO_DTAC_REWARD_PAYMENT 
wHERE FILE_DATE = '${DATE_DATE}'::date ;
