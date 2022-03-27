/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_PMPT_RWRD_001.sql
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
 --TRUNCATE => DWR_CCB_CS_PTRG_TRNS
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_PTRG_TRNS 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	REFN_SEQN,
	TRNS_TYPE,
	TRNS_STTS,
	MSSG_CODE,
	CHNL,
	RETL_CODE,
	SALE_NUMB,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	BRNC_ID,
	BRNC_PVNC_DESC,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT 	
	ODS.REFN_SEQN, 
	ODS.TRNS_TYPE, 
	ODS.TRNS_STTS,
	ODS.MSSG_CODE,
	ODS.CHNL, 
	ODS.RETL_CODE,
	ODS.SALE_NUMB,
	ODS.CRTD_DTTM, 
	ODS.CRTD_BY,
	ODS.LAST_CHNG_DTTM,
	ODS.LAST_CHNG_BY,
	ODS.BRNC_ID,
	ODS.BRNC_PVNC_DESC,
	ODS.FILE_NAME,
	ODS.FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DWO_CCB_CS_PTRG_TRNS as ODS
LEFT JOIN DTPVTB.DWR_CCB_CS_PTRG_TRNS as DWR 
	ON DWR.REFN_SEQN = ODS.REFN_SEQN
	AND DWR.TRNS_TYPE = ODS.TRNS_TYPE
	AND DWR.CHNL = ODS.CHNL
	AND DWR.CRTD_DTTM = ODS.CRTD_DTTM
WHERE ODS.FILE_DATE = '${DATE_DATE}'::date 
AND ((	ODS.TRNS_STTS <> DWR.TRNS_STTS OR 
	ODS.MSSG_CODE <> DWR.MSSG_CODE OR 
	ODS.RETL_CODE <> DWR.RETL_CODE OR 
	ODS.SALE_NUMB <> DWR.SALE_NUMB OR 
	ODS.CRTD_BY <> DWR.CRTD_BY  OR 
	ODS.LAST_CHNG_DTTM <> DWR.LAST_CHNG_DTTM OR 
	ODS.LAST_CHNG_BY <> DWR.LAST_CHNG_BY OR 
	ODS.BRNC_ID <> DWR.BRNC_ID OR 
	ODS.BRNC_PVNC_DESC <> DWR.BRNC_PVNC_DESC )
	or 
	(DWR.REFN_SEQN is null 
	or DWR.CHNL is null 
	or DWR.CRTD_DTTM is null) 
)
group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16;
















































