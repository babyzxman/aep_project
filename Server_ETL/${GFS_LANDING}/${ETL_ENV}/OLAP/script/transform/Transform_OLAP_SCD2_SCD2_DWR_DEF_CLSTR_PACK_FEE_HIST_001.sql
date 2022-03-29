/* #######################################################################
#  Script        :  Transform_OLAP_SCD2_SCD2_DWR_DEF_CLSTR_PACK_FEE_HIST_001.sql
#  Project       :  DTAC - AEP
#  Process name  :   
#  Team          :  BI
#  Developer     :  Puvadee I.
#  SA            :  Kosin Yodped
#  Description   :  SQL Script to load SCD2 supporting Finance
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load SCD2 table DWR_DEF_CLSTR_PACK_FEE_HIST
#  Target Table  :  DTPVTB.DWR_DEF_CLSTR_PACK_FEE_HIST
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
#  1.0       Puvade I.        2020-11-05         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */ 

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
( 
	PKGP_CD
    	,PACK_NM
    	,PACK_FEE
    	,XFREEY_FLAG	  
	,FILE_NAME
	,FILE_DATE
	,RCRD_STRT_DT
)
SELECT 
 	PKGP_CD
        ,PACK_NM
        ,PACK_FEE
        ,XFREEY_FLAG
        ,FILE_NAME
        ,FILE_DATE     
	,'${DATE_DATE} 00:00:00'  AS RCRD_STRT_DT
FROM  ${DB_ODS}.DIM_DEF_CLSTR_PACK_FEE
WHERE FILE_DATE = DATE'${DATE_DATE}' ;
