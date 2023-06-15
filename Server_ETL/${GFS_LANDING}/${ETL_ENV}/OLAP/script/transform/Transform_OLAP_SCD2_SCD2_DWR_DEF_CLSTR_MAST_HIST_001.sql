/*#######################################################################
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_SCD2_DWR_ACCT_CREDIT_LIMIT_HIST_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load SCD2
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
#  1.0       Naruebej H.            2020-08-31      Initial Version
#  2.0       Kanokwan R.            2023-06-01      Add column : T_ZONE_CD,T_CLSTR_CD,T_HOP_CD,T_HOP_NM
########################################################################*/
truncate table ${DB_STAGE}.${RTG_TABLE_NAME};


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	PROVINCE_CD,
	AMPHUR_CD,
	TUMBON_CD,
	PP_CLSTR_CD,
	PP_CLSTR_NM,
	PP_ZONE_CD,
	PP_ZONE_EN,
	PP_REGION_EN,
	PP_REGION_SRC_EN,
	PO_CLSTR_CD,
	PO_CLSTR_NM,
	PO_ZONE_CD,
	PO_ZONE_EN,
	PO_REGION_EN,
	PO_REGION_SRC_EN,
	PROVINCE_EN,
	PROVINCE_TH,
	AMPHUR_EN,
	AMPHUR_TH,
	TUMBON_EN,
	TUMBON_TH,
    T_ZONE_CD,
    T_CLSTR_CD,
    T_HOP_CD,
    T_HOP_NM,		
	FILE_NAME,
	FILE_DATE,
	RCRD_STRT_DT

)
SELECT PROVINCE_CD,
       AMPHUR_CD,
       TUMBON_CD,
       PP_CLSTR_CD,
       PP_CLSTR_NM,
       PP_ZONE_CD,
       PP_ZONE_EN,
       PP_REGION_EN,
       PP_REGION_SRC_EN,
       PO_CLSTR_CD,
       PO_CLSTR_NM,
       PO_ZONE_CD,
       PO_ZONE_EN,
       PO_REGION_EN,
       PO_REGION_SRC_EN,
       PROVINCE_EN,
       PROVINCE_TH,
       AMPHUR_EN,
       AMPHUR_TH,
       TUMBON_EN,
       TUMBON_TH,
       T_ZONE_CD,
       T_CLSTR_CD,
       T_HOP_CD,
       T_HOP_NM,		
       FILE_NAME,
       FILE_DATE,
	   '${DATE_DATE} 00:00:00' AS RCRD_STRT_DT
FROM  ${DB_ODS}.DIM_DEF_CLSTR_MAST
WHERE FILE_DATE = '${DATE_DATE}'::DATE ;

