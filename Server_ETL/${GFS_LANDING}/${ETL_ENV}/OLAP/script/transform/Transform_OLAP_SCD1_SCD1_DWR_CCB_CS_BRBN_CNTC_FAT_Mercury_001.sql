
/* #######################################################################
#  Script        :  Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_BRBN_CNTC_FAT_Mercury_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  SCD1_DWR_CCB_CS_BRBN_CNTC_FAT_Mercury
#  Team          :  BI
#  Developer     :  Krailas S.
#  SA            :  Ugrit H.
#  Description   :	SQL Script for Mercury Project
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script for Mercury Project
#  Target Table  :  DTPVTB.DWR_CCB_CS_BRBN_CNTC_FAT_Mercury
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sasipin S.     2021-08-17         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */


/* -------------------------------------------------------------
 --TRUNCATE => DTPVTT.DWR_CCB_CS_BRBN_CNTC_FAT_Mercury_SCD1
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_BRBN_CNTC
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	REFN_ID
	,TITL
	,FRST_NAME
	,LAST_NAME
	,CoNTaCt_NUMB
	,SMS_LANG
	,HOME_NUMB
	,MOO_BAAN
	,BuiLDinG_NAME
	,ROOM_NAME
	,LANE_NAME
	,STReeT_NAME
	,TuMBoL_NAME
	,AMPhuR_NAME
	,ProViNCe_NAME
	,POST_CODE
	,LATITUDE
	,LONGiTUDE
	,CReaTeD_DTTM
	,CReaTeD_BY
	,LAST_CHNG_DTTM
	,LAST_CHNG_BY
	,FILE_NAME
	,FILE_DATE
	,BUSINESS_DATE
)
SELECT
	CNTC.REFN_ID
	,CNTC.TITL
	,CNTC.FRST_NAME
	,CNTC.LAST_NAME
	,CNTC.CNTC_NUMB
	,CNTC.SMS_LANG
	,CNTC.HOME_NUMB
	,CNTC.MOO_BAAN
	,CNTC.BLDG_NAME
	,CNTC.ROOM_NAME
	,CNTC.LANE_NAME
	,CNTC.STRT_NAME
	,CNTC.TMBL_NAME
	,CNTC.AMPR_NAME
	,CNTC.PVNC_NAME
	,CNTC.POST_CODE
	,CNTC.LATI_TUDE
	,CNTC.LONG_TUDE
	,CNTC.CRTD_DTTM
	,CNTC.CRTD_BY
	,CNTC.LAST_CHNG_DTTM
	,CNTC.LAST_CHNG_BY
	,CNTC.FILE_NAME
	,CNTC.FILE_DATE
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_STAGE}.DWO_CCB_CS_BRBN_CNTC_FAT_Mercury AS CNTC 
INNER JOIN ${DB_STAGE}.DWR_CCB_CS_BRBN_REGS_FAT_Mercury AS REGS
	ON CNTC.REFN_ID = REGS.REFN_ID
WHERE CNTC.FILE_DATE = '${DATE_DATE}'::DATE;

